#!/usr/bin/env python3
"""Translate a papercuts miter in BTOR2 (from smt_ec/src/gen_btor.sh) into a Lean file
for the Papercuts.Miter frame in PapercutsLean/Core.lean.

    python3 build/btor2lean.py design.btor --info design.info --name Seq -o PapercutsLean/Gen/Seq.lean

What the miter must look like:
  - golden registers are named `orig.*`, muxed registers `mod.*` (the wrapper's instance names);
  - selects are inputs named `pc_sel<k>`; they become a `Sel` record, fixed for the whole run;
  - exactly one `bad` (the wrapper's `assert(eq)`), no `constraint`, no arrays, one clock.
Anything else is a hard error.

The emitted model:
  - `orig.St` / `mod.St`: one field per register, prefix stripped;
  - one definition per register's next value (`orig.q.next`, `mod.q.next`) and one for the check;
  - nodes used once and unnamed are inlined; others are `let`-bound under their Yosys name;
  - every value is a `BitVec w` (1-bit values are `BitVec 1`; `ite` tests `c = 1#1`).
Bit-shrink amounts (--meta with a `shrink` map, from build/real_miter.py): the objective becomes
lexicographic, `IsMaxLex admissible cuts bits`: most cuts on, then most bits removed. A plain
bit-shrink select removes its fixed `amount`. With --amount-fields (the design muxed at the widest
amount, build/amount_build.py --mode max), each bit-shrink select becomes an amount 0..k, and its mux
node `ite(sel, 0#k, top k bits)` becomes `top k bits &&& (allOnes k >>> amt)`: the top `amt` bits
of the signal read as 0, which is what a narrowed declaration of `amt` fewer bits reads as. Any
other use of such a select is an error.
From reset (--meta with a `reset` expression, `name` or `!name`, as the paper freeze gave Jasper):
`def rst` reads that input as asserted, and the statement uses `IsMaxR rst` / `IsMaxLexR rst`
(validity after one or more reset cycles, with reset released afterwards; Core.lean).
Power-up: a register with an `init` starts there. A register without one starts free; if both
copies have it (same name), the two copies start equal (Jasper's name pairing), otherwise
it is free on its own.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from collections import Counter
from dataclasses import dataclass, field

SEL_RE = re.compile(r"^(?:.*\.)?(pc_sel\w+)$")
RESET_RE = re.compile(r"^\s*([!~])?\s*([A-Za-z_]\w*)\s*$")


def nat_key(s: str):
    """Natural order: pc_sel2 before pc_sel10; submodule selects (pc_sel_<mod>_<k>) by module then k."""
    return [int(t) if t.isdigit() else t for t in re.split(r"(\d+)", s)]

BIN = {"and", "or", "xor", "nand", "nor", "xnor", "implies", "iff", "add", "sub", "mul",
       "udiv", "sdiv", "urem", "srem", "smod", "sll", "srl", "sra", "rol", "ror", "concat",
       "eq", "neq", "ult", "ulte", "ugt", "ugte", "slt", "slte", "sgt", "sgte"}
UN = {"not", "neg", "inc", "dec", "redor", "redand", "redxor"}
LEAN_KEYWORDS = {"at", "by", "do", "else", "end", "fun", "have", "if", "in", "let", "match",
                 "then", "with", "where", "def", "theorem", "open", "namespace", "section",
                 "instance", "structure", "class", "from", "for", "return", "mut", "show",
                 "from", "import", "variable", "universe", "deriving", "Type", "Prop", "Sort",
                 "true", "false", "s", "g", "m", "i", "S"}


class BtorError(Exception):
    pass


@dataclass
class Node:
    id: int
    op: str
    width: int
    args: list[int]
    sym: str | None = None
    value: int | None = None  # consts; uext/sext extension amount; slice (upper, lower) kept in args


@dataclass
class Model:
    nodes: dict[int, Node] = field(default_factory=dict)
    sorts: dict[int, int] = field(default_factory=dict)
    states: dict[int, str] = field(default_factory=dict)
    inputs: dict[int, str] = field(default_factory=dict)
    init: dict[int, int] = field(default_factory=dict)
    next: dict[int, int] = field(default_factory=dict)
    bad: list[int] = field(default_factory=list)
    constraints: list[int] = field(default_factory=list)
    names: dict[int, str] = field(default_factory=dict)  # node -> Yosys symbol (via aliases)
    raw_states: dict[int, str] = field(default_factory=dict)  # state -> name as in the BTOR2 file


def parse(text: str) -> Model:
    m = Model()
    for raw in text.splitlines():
        line = raw.split(";", 1)[0].strip()
        sym_comment = raw.split(";", 1)[1].strip() if ";" in raw else ""
        if not line:
            continue
        t = line.split()
        nid, op = int(t[0]), t[1]
        if op == "sort":
            if t[2] != "bitvec":
                raise BtorError(f"node {nid}: sort {t[2]} (arrays) unsupported; run memory_map")
            m.sorts[nid] = int(t[3])
            continue
        if op in ("init", "next"):
            (m.init if op == "init" else m.next)[int(t[3])] = int(t[4])
            # async2sync renames registers with asynchronous resets; the `next` line keeps
            # the name of the register it drives ($driver$orig.x)
            if op == "next" and len(t) > 5 and t[5].startswith("$driver$"):
                st = int(t[3])
                if side_of_name(m.states[st]) is None:
                    m.states[st] = t[5][len("$driver$"):]
                    m.nodes[st].sym = m.states[st]
            continue
        if op in ("bad", "constraint"):
            (m.bad if op == "bad" else m.constraints).append(int(t[2]))
            continue
        if op in ("output", "fair", "justice"):
            continue
        w = m.sorts[int(t[2])]
        rest = t[3:]
        if op in ("input", "state"):
            name = rest[0] if rest else f"_anon{nid}"
            m.nodes[nid] = Node(nid, op, w, [], name)
            (m.inputs if op == "input" else m.states)[nid] = name
            if op == "state":
                m.raw_states[nid] = name
        elif op in ("const", "constd", "consth", "zero", "one", "ones"):
            v = {"const": lambda: int(rest[0], 2), "constd": lambda: int(rest[0], 10) % (1 << w),
                 "consth": lambda: int(rest[0], 16), "zero": lambda: 0, "one": lambda: 1,
                 "ones": lambda: (1 << w) - 1}[op]()
            m.nodes[nid] = Node(nid, "const", w, [], value=v)
        elif op == "slice":
            m.nodes[nid] = Node(nid, op, w, [int(rest[0]), int(rest[1]), int(rest[2])],
                                rest[3] if len(rest) > 3 else None)
        elif op in ("uext", "sext"):
            m.nodes[nid] = Node(nid, op, w, [int(rest[0])], rest[2] if len(rest) > 2 else None,
                                value=int(rest[1]))
        elif op == "ite":
            m.nodes[nid] = Node(nid, op, w, [int(x) for x in rest[:3]], rest[3] if len(rest) > 3 else None)
        elif op in BIN:
            m.nodes[nid] = Node(nid, op, w, [int(x) for x in rest[:2]], rest[2] if len(rest) > 2 else None)
        elif op in UN:
            m.nodes[nid] = Node(nid, op, w, [int(rest[0])], rest[1] if len(rest) > 1 else None)
        else:
            raise BtorError(f"node {nid}: op {op} unsupported")
    return m


def resolve(m: Model, nid: int) -> int:
    """Follow zero-width uext aliases (Yosys's way of naming a wire) to the real node."""
    n = m.nodes[nid]
    while n.op == "uext" and n.value == 0:
        n = m.nodes[n.args[0]]
    return n.id


def side_of_name(name: str) -> tuple[str, str] | None:
    for side in ("orig", "mod"):
        if name.startswith(side + "."):
            return side, name[len(side) + 1:]
    return None


def ident(name: str) -> str:
    s = re.sub(r"[^A-Za-z0-9_]", "_", name).strip("_") or "x"
    if s[0].isdigit():
        s = "n" + s
    if s in LEAN_KEYWORDS:
        s = s + "_"
    return s


class Emitter:
    def __init__(self, m: Model, clocks: set[int], name: str, source: str,
                 pin_zero: set[str] = frozenset(), exclusive: list[tuple[str, str]] = (),
                 cuts: dict[str, str] | None = None, shrink: dict[str, dict] | None = None,
                 amount_fields: bool = False, reset: str | None = None):
        self.m, self.name, self.source = m, name, source
        self.reset = reset
        self.pin_zero, self.exclusive, self.cuts = set(pin_zero), list(exclusive), cuts or {}
        self.shrink = shrink  # None: plain card objective; else port -> {"amount", "width"}
        self.amount_fields = amount_fields
        if amount_fields and shrink is None:
            raise BtorError("--amount-fields needs a meta file with a `shrink` map")
        if len(m.bad) != 1:
            raise BtorError(f"expected exactly one bad property, found {len(m.bad)}")
        if m.constraints:
            raise BtorError("constraints (assumptions) are not supported yet")
        self.clocks = {resolve(m, c) for c in clocks if c in m.nodes}
        # wire names: an alias's symbol names its source, unless the source is a state/input
        for n in m.nodes.values():
            if n.op == "uext" and n.value == 0 and n.sym:
                src = resolve(m, n.id)
                if m.nodes[src].op not in ("input", "state"):
                    m.names.setdefault(src, n.sym)
        for n in m.nodes.values():
            if n.sym and not n.sym.startswith("$") and n.op not in ("input", "state") \
                    and not (n.op == "uext" and n.value == 0):
                m.names.setdefault(n.id, n.sym)
        # selects and plain inputs
        self.sels: dict[int, str] = {}
        self.ins: dict[int, str] = {}
        self.pinned: set[int] = set()
        for nid, nm in m.inputs.items():
            if nid in self.clocks:
                continue
            mt = SEL_RE.match(nm)
            if mt and mt.group(1) in self.pin_zero:
                self.pinned.add(nid)
            elif mt:
                if m.nodes[nid].width != 1:
                    raise BtorError(f"select {nm} is {m.nodes[nid].width} bits wide")
                self.sels[nid] = mt.group(1)
            else:
                self.ins[nid] = ident(nm)
        # registers by side
        self.regs: dict[str, dict[int, str]] = {"orig": {}, "mod": {}}
        for nid, nm in m.states.items():
            sn = side_of_name(nm)
            if sn is None:
                raise BtorError(f"register {nm} belongs to neither orig. nor mod.")
            self.regs[sn[0]][nid] = ident(sn[1])
        self.side_of_state = {nid: sd for sd, rs in self.regs.items() for nid in rs}
        # from reset (--meta `reset`, the freeze's Jasper reset expression): `name` (active high) or
        # `!name` (active low), name a 1-bit top-level input
        self.rst: tuple[str, int] | None = None
        if reset is not None:
            mt = RESET_RE.match(reset)
            if not mt:
                raise BtorError(f"reset expression {reset!r} is not `name` or `!name`")
            hits = [nid for nid, nm in m.inputs.items() if nm == mt.group(2) and nid in self.ins]
            if len(hits) != 1:
                raise BtorError(f"reset {mt.group(2)!r}: {len(hits)} matching data inputs")
            if m.nodes[hits[0]].width != 1:
                raise BtorError(f"reset {mt.group(2)!r} is {m.nodes[hits[0]].width} bits wide")
            self.rst = (self.ins[hits[0]], 0 if mt.group(1) else 1)
        # amount fields: select node -> (field, k, bits of the field)
        self.amt: dict[int, tuple[str, int, int]] = {}
        if amount_fields:
            for nid, sl in self.sels.items():
                if sl in self.shrink:
                    k = self.shrink[sl]["amount"]
                    self.amt[nid] = (sl, k, k.bit_length())
            paired = {x for pr in self.exclusive for x in pr} & {f for f, _, _ in self.amt.values()}
            if paired:
                raise BtorError(f"bit-shrink selects in an exclusive pair: {sorted(paired)}")

    # -------------------------------------------------------------- expressions
    def var(self, nid: int) -> str:
        if nid in self.clocks:
            raise BtorError(f"clock input {self.m.nodes[nid].sym} is used as data")
        if nid in self.amt:
            raise BtorError(f"amount select {self.sels[nid]} is used outside its mux "
                            f"ite(sel, 0#{self.amt[nid][1]}, top bits)")
        if nid in self.sels:
            return f"S.{self.sels[nid]}"
        if nid in self.pinned:
            return "(0#1)"
        if nid in self.ins:
            return f"i.{self.ins[nid]}"
        sd = self.side_of_state[nid]
        return f"{'g' if sd == 'orig' else 'm'}.{self.regs[sd][nid]}"

    def expr(self, n: Node, a: list[str]) -> str:
        w = n.width
        op = n.op
        b = lambda s: f"BitVec.ofBool ({s})"
        if op == "const":
            return f"{n.value}#{w}"
        if op == "not": return f"~~~{a[0]}"
        if op == "neg": return f"-{a[0]}"
        if op == "inc": return f"{a[0]} + 1#{w}"
        if op == "dec": return f"{a[0]} - 1#{w}"
        if op in ("redor", "redand"):
            aw = self.m.nodes[self.arg_ids(n)[0]].width
            return b(f"{a[0]} != 0#{aw}") if op == "redor" else b(f"{a[0]} == BitVec.allOnes {aw}")
        if op == "redxor":
            aw = self.m.nodes[n.args[0]].width
            return b(" ^^ ".join(f"{a[0]}.getLsbD {k}" for k in range(aw)))
        if op == "slice":
            u, l = n.args[1], n.args[2]
            return f"{a[0]}.extractLsb' {l} {u - l + 1}"
        if op == "uext": return f"{a[0]}.setWidth {w}"
        if op == "sext": return f"{a[0]}.signExtend {w}"
        if op == "ite": return f"if {a[0]} = 1#1 then {a[1]} else {a[2]}"
        x, y = a
        table = {
            "and": f"{x} &&& {y}", "or": f"{x} ||| {y}", "xor": f"{x} ^^^ {y}",
            "nand": f"~~~({x} &&& {y})", "nor": f"~~~({x} ||| {y})", "xnor": f"~~~({x} ^^^ {y})",
            "implies": f"~~~{x} ||| {y}", "iff": f"~~~({x} ^^^ {y})",
            "add": f"{x} + {y}", "sub": f"{x} - {y}", "mul": f"{x} * {y}",
            "udiv": f"{x}.smtUDiv {y}", "urem": f"{x}.umod {y}",
            "sdiv": f"{x}.smtSDiv {y}", "srem": f"{x}.srem {y}", "smod": f"{x}.smod {y}",
            "sll": f"{x} <<< {y}", "srl": f"{x} >>> {y}", "sra": f"{x}.sshiftRight' {y}",
            "rol": f"{x}.rotateLeft {y}.toNat", "ror": f"{x}.rotateRight {y}.toNat",
            "concat": f"{x} ++ {y}",
            "eq": b(f"{x} == {y}"), "neq": b(f"{x} != {y}"),
            "ult": b(f"{x}.ult {y}"), "ulte": b(f"{x}.ule {y}"),
            "ugt": b(f"{y}.ult {x}"), "ugte": b(f"{y}.ule {x}"),
            "slt": b(f"{x}.slt {y}"), "slte": b(f"{x}.sle {y}"),
            "sgt": b(f"{y}.slt {x}"), "sgte": b(f"{y}.sle {x}"),
        }
        return table[op]

    def cone(self, root: int) -> list[int]:
        """Combinational nodes under root, in topological order (leaves: states, inputs)."""
        order, seen = [], set()
        stack = [(resolve(self.m, root), False)]
        while stack:
            nid, done = stack.pop()
            if done:
                order.append(nid)
                continue
            if nid in seen:
                continue
            seen.add(nid)
            n = self.m.nodes[nid]
            if n.op in ("input", "state"):
                continue
            stack.append((nid, True))
            for c in self.arg_ids(n):
                stack.append((c, False))
        return order

    def arg_ids(self, n: Node) -> list[int]:
        if n.op == "slice":
            return [resolve(self.m, n.args[0])]
        return [resolve(self.m, c) for c in n.args]

    def body(self, root: int, indent: str) -> str:
        """A `let` chain computing root: shared or named nodes get a `let`, the rest inline."""
        root = resolve(self.m, root)
        order = self.cone(root)
        uses = Counter(c for nid in order for c in self.arg_ids(self.m.nodes[nid]))
        text: dict[int, str] = {}
        lets: list[str] = []
        taken: set[str] = set()
        for nid in order:
            n = self.m.nodes[nid]
            ids = self.arg_ids(n)
            if n.op == "ite" and ids[0] in self.amt:
                f, k, _ = self.amt[ids[0]]
                z = self.m.nodes[ids[1]]
                c = ids[2]
                cn = self.m.nodes[c]
                if not (z.op == "const" and z.value == 0 and z.width == n.width):
                    raise BtorError(f"amount select {f}: mux node {nid} does not choose 0#{n.width}")
                if n.width == k:
                    # ite(sel, 0#k, top k bits): the top `amount` of those bits are cleared
                    x = self.var(c) if cn.op in ("input", "state") else text[c]
                    e = f"{x} &&& (BitVec.allOnes {k} >>> S.{f}.setWidth {k})"
                else:
                    # a read of some bits of the shrunk signal, muxed alone (papercuts muxes each
                    # bit-select of it): ite(sel, 0#j, base[hi:lo]) with base the whole w-bit signal
                    # and hi:lo inside its top k bits. Mask the top k bits as above, then select.
                    w = (self.shrink[f] or {}).get("width")
                    if cn.op != "slice" or w is None:
                        raise BtorError(f"amount select {f}: mux node {nid} is not ite(sel, 0#{k}, <{k} bits>) "
                                        f"nor ite(sel, 0#j, <bits of the {w}-bit signal>)")
                    b = resolve(self.m, cn.args[0])
                    hi, lo = cn.args[1], cn.args[2]
                    bn = self.m.nodes[b]
                    if bn.width != w or w - k > lo or hi - lo + 1 != n.width:
                        raise BtorError(f"amount select {f}: mux node {nid} reads bits {hi}:{lo} of a "
                                        f"{bn.width}-bit node; expected bits within the top {k} of {w}")
                    x = self.var(b) if bn.op in ("input", "state") else text[b]
                    e = (f"(({x}.extractLsb' {w - k} {k}) &&& (BitVec.allOnes {k} >>> S.{f}.setWidth {k}))"
                         f".extractLsb' {lo - (w - k)} {n.width}")
            else:
                args = []
                for c in ids:
                    cn = self.m.nodes[c]
                    args.append(self.var(c) if cn.op in ("input", "state") else text[c])
                e = self.expr(n, args)
            name = self.m.names.get(nid)
            if nid != root and (name or (uses[nid] > 1 and n.op != "const")):
                base = name or f"n{nid}"
                sn = side_of_name(base)
                v = ident(sn[1] if sn else base)
                if v in taken:
                    v = f"{v}_{nid}"
                taken.add(v)
                lets.append(f"{indent}let {v} : BitVec {n.width} := {e}")
                text[nid] = v
            else:
                atomic = n.op != "const" and re.fullmatch(r"[\w.#']+", e) is not None
                text[nid] = e if atomic else f"({e})"
        root_n = self.m.nodes[root]
        final = self.var(root) if root_n.op in ("input", "state") else text[root]
        if final.startswith("(") and final.endswith(")"):
            final = final[1:-1]
        return "\n".join(lets + [indent + final])

    def ok_root(self) -> tuple[int, bool]:
        """The check: bad = and(1, not e) is emitted as e; otherwise as bad = 0."""
        bad = resolve(self.m, self.m.bad[0])
        n = self.m.nodes[bad]
        if n.op == "and":
            for k in (0, 1):
                c = self.m.nodes[resolve(self.m, n.args[k])]
                other = self.m.nodes[resolve(self.m, n.args[1 - k])]
                if c.op == "const" and c.value == 1 and other.op == "not":
                    return resolve(self.m, other.args[0]), True
        if n.op == "not":
            return resolve(self.m, n.args[0]), True
        return bad, False

    def check_sides(self, root: int, allowed: set[str], what: str) -> None:
        for nid in self.cone(root) + [resolve(self.m, root)]:
            for c in self.arg_ids(self.m.nodes[nid]) if self.m.nodes[nid].op not in ("input", "state") else [nid]:
                if c in self.side_of_state and self.side_of_state[c] not in allowed:
                    raise BtorError(f"{what} reads register {self.m.states[c]}")
                if (c in self.sels or c in self.pinned) and "mod" not in allowed:
                    raise BtorError(f"{what} reads select {self.m.inputs[c]}")

    # -------------------------------------------------------------- file
    def emit(self) -> str:
        m = self.m
        out = [f"import PapercutsLean.Core", "", "set_option linter.unusedVariables false", "-- deriving DecidableEq on a record of 100+ fields needs it", "set_option maxRecDepth 8192", "", "/-!",
               f"Generated by build/btor2lean.py from {self.source}. Do not edit by hand.", "-/",
               "", f"namespace Papercuts.Gen.{self.name}", ""]
        sels = sorted(self.sels.values(), key=nat_key)
        out += ["/-- Cut selects; fixed for the whole run. -/", "structure Sel where"]
        amt_of = {f: (k, b) for f, k, b in self.amt.values()}
        for sl in sels:
            if sl in amt_of:
                k, b = amt_of[sl]
                desc = re.sub(r", removes \d+ bits?$", "", self.cuts.get(sl, sl))
                out.append(f"  /-- {desc}; bits removed, 0 to {k} -/")
                out.append(f"  {sl} : BitVec {b}")
                continue
            if sl in self.cuts:
                out.append(f"  /-- {self.cuts[sl]} -/")
            out.append(f"  {sl} : BitVec 1")
        if not sels:
            out.append("  dummy : Unit")
        if self.pin_zero:
            out[out.index("/-- Cut selects; fixed for the whole run. -/")] = (
                "/-- Cut selects; fixed for the whole run. Held off (no-op or clock/reset-control cuts, as in "
                "CEGIS): " + ", ".join(sorted(self.pin_zero, key=nat_key)) + ". -/")
        out += ["deriving DecidableEq, Repr", ""]
        out += ["structure In where"]
        out += [f"  {v} : BitVec {m.nodes[nid].width}" for nid, v in self.ins.items()] or ["  dummy : Unit"]
        out += ["deriving DecidableEq, Repr", ""]
        for sd in ("orig", "mod"):
            out += [f"structure {sd}.St where"]
            out += [f"  {v} : BitVec {m.nodes[nid].width}" for nid, v in self.regs[sd].items()] or ["  dummy : Unit"]
            out += ["deriving DecidableEq, Repr", ""]
        if self.shrink is None:
            card = " + ".join(f"S.{s}.toNat" for s in sels) or "0"
            out += ["def card (S : Sel) : Nat := " + card, ""]
        else:
            cut_terms, bit_terms = [], []
            for s in sels:
                if s in amt_of:
                    cut_terms.append(f"(if S.{s} = 0#{amt_of[s][1]} then 0 else 1)")
                    bit_terms.append(f"S.{s}.toNat")
                else:
                    cut_terms.append(f"S.{s}.toNat")
                    if s in self.shrink:
                        k = self.shrink[s]["amount"]
                        bit_terms.append(f"S.{s}.toNat * {k}" if k != 1 else f"S.{s}.toNat")
            out += ["/-- Cuts on (an amount above 0 counts as one cut). -/",
                    "def cuts (S : Sel) : Nat := " + (" + ".join(cut_terms) or "0"), "",
                    "/-- Bits removed by bit-shrink cuts. -/",
                    "def bits (S : Sel) : Nat := " + (" + ".join(bit_terms) or "0"), ""]
        names = set(sels)
        pairs = [(x, y) for x, y in self.exclusive if x in names and y in names]
        conj = [f"¬(S.{x} = 1#1 ∧ S.{y} = 1#1)" for x, y in pairs]
        conj += [f"S.{f} ≤ {k}#{b}" for f, (k, b) in sorted(amt_of.items(), key=lambda t: nat_key(t[0]))
                 if k < (1 << b) - 1]
        adm = " ∧ ".join(conj) or "True"
        doc = "Same-node cut pairs cannot both be on" + ("; amounts stay within each signal" if amt_of else "")
        out += [f"/-- {doc}. -/", "def admissible (S : Sel) : Prop := " + adm, ""]
        # next-state functions
        for sd in ("orig", "mod"):
            p = "g" if sd == "orig" else "m"
            sig = f"(g : orig.St) (i : In)" if sd == "orig" else f"(S : Sel) (m : mod.St) (i : In)"
            for nid, v in self.regs[sd].items():
                w = m.nodes[nid].width
                if nid not in m.next:
                    raise BtorError(f"register {m.states[nid]} has no next")
                self.check_sides(m.next[nid], {sd}, f"{m.states[nid]} next")
                out += [f"def {sd}.{v}.next {sig} : BitVec {w} :=", self.body(m.next[nid], "  "), ""]
            fields = ", ".join(
                f"{v} := {sd}.{v}.next {'' if sd == 'orig' else 'S '}{p} i" for v in self.regs[sd].values())
            sig2 = "(g : orig.St) (i : In) : orig.St" if sd == "orig" else "(S : Sel) (m : mod.St) (i : In) : mod.St"
            out += [f"def {sd}.step {sig2} :=", f"  {{ {fields} }}" if fields else "  ⟨()⟩", ""]
        # check
        root, positive = self.ok_root()
        text = self.body(root, "  ")
        lets, last = (text.rsplit("\n", 1) if "\n" in text else ("", text))
        last = last.strip()
        mt = re.fullmatch(r"BitVec\.ofBool \((.*)\)", last)
        if positive and mt:
            last = mt.group(1)          # a comparison: state it as a Bool
        else:
            last = f"({last}) == {'1#1' if positive else '0#1'}"
        out += ["/-- The miter's per-cycle check (the negation of BTOR2 `bad`). -/",
                "def check (S : Sel) (g : orig.St) (m : mod.St) (i : In) : Bool :="]
        out += ([lets] if lets else []) + [f"  {last}", ""]
        # power-up
        conj = []
        by_name = {sd: {v: nid for nid, v in self.regs[sd].items()} for sd in self.regs}
        for sd in ("orig", "mod"):
            p = "g" if sd == "orig" else "m"
            for nid, v in self.regs[sd].items():
                if nid in m.init:
                    iv = m.init[nid]
                    if any(c in self.side_of_state or c in self.m.inputs
                           for c in self.cone(iv) + [resolve(m, iv)]):
                        raise BtorError(f"init of {m.states[nid]} is not a constant")
                    conj.append(f"{p}.{v} = ({self.body(iv, '').strip()})")
                elif sd == "orig" and v in by_name["mod"] and by_name["mod"][v] not in m.init:
                    conj.append(f"g.{v} = m.{v}  -- no init in either copy: free, shared")
        out += ["/-- Allowed power-up states. -/", "def init (g : orig.St) (m : mod.St) : Prop :="]
        out += ["  " + ("\n  ∧ ".join(conj) if conj else "True"), ""]
        out += ["def miter : Miter Sel In orig.St mod.St where",
                "  init  := init", "  stepG := orig.step", "  stepM := mod.step",
                "  ok    := check", ""]
        r = ""
        if self.rst is not None:
            f, lvl = self.rst
            out += [f"/-- Reset asserted on this cycle (`{self.reset.strip()}`). -/",
                    f"def rst (i : In) : Bool := i.{f} == {lvl}#1", ""]
            r = "R rst"
        goal = (f"miter.IsMax{r} admissible card sel" if self.shrink is None
                else f"miter.IsMaxLex{r} admissible cuts bits sel")
        out += [f"theorem max_cut_set : ∃ sel, {goal} := by", "  sorry", ""]
        out += [f"end Papercuts.Gen.{self.name}", ""]
        return "\n".join(out)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("btor")
    ap.add_argument("--info", help="gen_btor.sh clock file (posedge <node>)")
    ap.add_argument("--name", required=True, help="Lean namespace suffix, e.g. Seq")
    ap.add_argument("-o", "--out", required=True)
    ap.add_argument("--meta", help="JSON with pin_zero (list), exclusive (pairs), cuts (port -> description)")
    ap.add_argument("--map", help="write a JSON map from BTOR2 names to Lean fields (for difftest.py)")
    ap.add_argument("--amount-fields", action="store_true",
                    help="bit-shrink selects become amounts 0..k (design muxed at the widest amounts)")
    a = ap.parse_args()
    clocks: set[int] = set()
    if a.info:
        for line in open(a.info):
            t = line.split()
            if t and t[0] in ("posedge", "negedge"):
                if t[0] == "negedge":
                    raise BtorError("negedge clocks are not supported")
                clocks.add(int(t[1]))
    m = parse(open(a.btor).read())
    try:
        meta = json.load(open(a.meta)) if a.meta else {}
        em = Emitter(m, clocks, a.name, a.btor, set(meta.get("pin_zero", [])),
                     [tuple(x) for x in meta.get("exclusive", [])], meta.get("cuts"),
                     meta.get("shrink"), a.amount_fields, meta.get("reset"))
        text = em.emit()
    except BtorError as e:
        print(f"btor2lean: {e}", file=sys.stderr)
        return 1
    with open(a.out, "w") as f:
        f.write(text)
    if a.map:
        mp = {"name": a.name,
              "sels": {m.inputs[n]: v for n, v in em.sels.items()},
              "amounts": {m.inputs[n]: {"field": f, "k": k, "bits": b} for n, (f, k, b) in em.amt.items()},
              "inputs": {m.inputs[n]: v for n, v in em.ins.items()},
              "reset": ({"input": next(m.inputs[n] for n, v in em.ins.items() if v == em.rst[0]),
                         "active": em.rst[1]} if em.rst else None),
              "orig": {m.raw_states[n]: v for n, v in em.regs["orig"].items()},
              "mod": {m.raw_states[n]: v for n, v in em.regs["mod"].items()},
              "pairs": {m.raw_states[n]: m.raw_states[k] for n, v in em.regs["orig"].items()
                        for k, w in em.regs["mod"].items() if v == w}}
        with open(a.map, "w") as f:
            json.dump(mp, f, indent=1)
    return 0


if __name__ == "__main__":
    sys.exit(main())
