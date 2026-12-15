#!/usr/bin/env python3
"""Differential test of btor2lean: run random concrete traces through the generated Lean model
(`#eval`) and through btorsim, the reference BTOR2 simulator of Btor2Tools, and compare the check
and every register's value on every cycle.

    python3 build/difftest.py design.btor design.info Name --traces 20 --cycles 12

btorsim runs in checking mode on a witness this script writes: the start state on frame #0 (equal
in both copies for a register pair, as the Lean `init` relation requires), the selects held for the
whole trace, random data inputs on every frame. It prints every register on every frame, and the
first frame on which the miter's `bad` property holds; for the frames after that, it is run again
from the state it printed there. btorsim cannot be given a start value for a register that has an
`init`, so the copy of the BTOR2 it runs has its `init` lines removed, and those registers start
at their init constant in the witness instead (an init that is not a constant is an error).

Amount fields (btor2lean --amount-fields; pass --amount-fields and --meta): a select that is on sets
its amount to the most the BTOR2 removes (k), so the Lean model at amount k is compared with the
BTOR2's mux. With --ref-btor/--ref-info/--ref-meta btorsim runs a DIFFERENT build of the same
design (muxed with other amounts, e.g. build/amount_build.py --mode fv or rand): a select that is on
then sets the Lean amount to that build's amount, so amounts between 0 and k are checked too.
"""
from __future__ import annotations

import argparse
import json
import os
import random
import re
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import btor2lean  # noqa: E402  (its parser only, for names, widths and declaration order)

BTORSIM = shutil.which("btorsim")


class Ref:
    """One BTOR2 file, simulated by btorsim."""

    def __init__(self, btor: str, info: str | None):
        if BTORSIM is None:
            raise SystemExit("btorsim not found on PATH (Btor2Tools; it ships with oss-cad-suite)")
        text = open(btor).read()
        self.m = m = btor2lean.parse(text)
        # btorsim numbers states and inputs by their order in the file
        self.states = list(m.raw_states.values())
        self.inputs = list(m.inputs.values())
        self.width = {name: m.nodes[nid].width for nid, name in {**m.inputs, **m.raw_states}.items()}
        self.init = {}
        for st, nid in m.init.items():
            n = m.nodes[btor2lean.resolve(m, nid)]
            if n.op != "const":
                raise SystemExit(f"{btor}: init of {m.raw_states[st]} is {n.op}, not a constant")
            self.init[m.raw_states[st]] = n.value
        if len(m.bad) != 1:
            raise SystemExit(f"{btor}: {len(m.bad)} bad properties, expected 1")
        keep = [ln for ln in text.splitlines() if not re.match(r"\s*\d+\s+init\b", ln)]
        self.dir = tempfile.mkdtemp()
        self.path = os.path.join(self.dir, "noinit.btor")
        open(self.path, "w").write("\n".join(keep) + "\n")

    def _bits(self, name: str, v: int) -> str:
        return format(v, f"0{self.width[name]}b")

    def run(self, st0: dict[str, int], frames: list[dict[str, int]]) -> tuple[list[dict[str, int]], int | None]:
        """States at the start of every frame, and the first frame on which `bad` holds (or None).
        Inputs missing from a frame (clocks, selects held off) are 0."""
        w = ["sat", "b0", "#0"]
        w += [f"{i} {self._bits(s, st0[s])}" for i, s in enumerate(self.states)]
        for k, fr in enumerate(frames):
            w.append(f"@{k}")
            w += [f"{i} {self._bits(n, fr.get(n, 0))}" for i, n in enumerate(self.inputs)]
        w.append(".")
        wp = os.path.join(self.dir, "w.txt")
        open(wp, "w").write("\n".join(w) + "\n")
        r = subprocess.run([BTORSIM, "-v", "--states", self.path, wp], capture_output=True, text=True)
        # its messages go to stdout as `[btorsim] ...`; errors to stderr. Claiming b0 in the witness
        # header makes it exit 1 when b0 is never reached, which is not an error here.
        first = None
        m = re.search(r"reached bad state properties \{ b0@(\d+) \}", r.stdout)
        if m:
            first = int(m.group(1))
        elif "no bad state property reached" not in r.stdout or \
                (r.returncode and "claimed bad state property 'b0'" not in r.stderr):
            raise SystemExit(f"btorsim failed (rc {r.returncode}):\n{r.stderr[-2000:]}\n{r.stdout[-2000:]}")
        out: list[dict[str, int]] = []
        cur = None
        for ln in r.stdout.splitlines():
            if ln.startswith("[btorsim]"):
                continue
            if ln.startswith("#"):
                out.append({})
                cur = "state"
            elif ln.startswith("@") or ln == ".":
                cur = None
            elif cur == "state":
                idx, val = ln.split()[:2]
                out[-1][self.states[int(idx)]] = int(val, 2)
        if len(out) != len(frames) or any(len(s) != len(self.states) for s in out):
            raise SystemExit(f"btorsim printed {len(out)} frames, expected {len(frames)} with every state")
        return out, first

    def oks(self, st0: dict[str, int], frames: list[dict[str, int]]) -> list[tuple[bool, dict[str, int]]]:
        """(check passes, states) for every frame: after a failing frame, run again from the next."""
        states, first = self.run(st0, frames)
        ok = [True] * len(frames)
        while first is not None:
            ok[first] = False
            if first + 1 >= len(frames):
                break
            _, nxt = self.run(states[first + 1], frames[first + 1:])
            first = None if nxt is None else first + 1 + nxt
        return list(zip(ok, states))


def lean_bv(v: int, w: int) -> str:
    return f"{v}#{w}"


def rec(fields: dict[str, str]) -> str:
    return "{ " + ", ".join(f"{k} := {v}" for k, v in fields.items()) + " }" if fields else "⟨()⟩"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("btor")
    ap.add_argument("info")
    ap.add_argument("name")
    ap.add_argument("--traces", type=int, default=20)
    ap.add_argument("--cycles", type=int, default=12)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--meta", help="as for btor2lean.py")
    ap.add_argument("--amount-fields", action="store_true", help="as for btor2lean.py")
    ap.add_argument("--ref-btor", help="run btorsim on this build instead (same design, other amounts)")
    ap.add_argument("--ref-info")
    ap.add_argument("--ref-meta", help="that build's meta.json (its shrink amounts)")
    a = ap.parse_args()
    rng = random.Random(a.seed)

    gen = os.path.join(ROOT, "PapercutsLean", "Gen", f"{a.name}.lean")
    mp_path = os.path.join(tempfile.mkdtemp(), "map.json")
    subprocess.run([sys.executable, os.path.join(HERE, "btor2lean.py"), a.btor, "--info", a.info,
                    "--name", a.name, "-o", gen, "--map", mp_path] + (["--meta", a.meta] if a.meta else [])
                   + (["--amount-fields"] if a.amount_fields else []), check=True)
    mp = json.load(open(mp_path))
    amounts = mp.get("amounts", {})   # raw select name -> {field, k, bits}
    if a.ref_btor:
        if not (a.ref_info and a.ref_meta):
            raise SystemExit("--ref-btor needs --ref-info and --ref-meta")
        other = json.load(open(a.ref_meta)).get("shrink", {})
        on_amount = {n: other[n]["amount"] for n in amounts if n in other}
        missing = sorted(set(amounts) - set(on_amount))
        if missing:
            raise SystemExit(f"the reference build has no amount for {missing}")
        ref = Ref(a.ref_btor, a.ref_info)
        # Unnamed registers are named by node id, and node ids differ between builds; the emitter
        # names them from their `$driver$` symbol, which does not. So match the two builds'
        # registers and inputs through the emitter's field names (every field must be in both).
        mp2_path = os.path.join(tempfile.mkdtemp(), "map.json")
        subprocess.run([sys.executable, os.path.join(HERE, "btor2lean.py"), a.ref_btor, "--info", a.ref_info,
                        "--name", a.name + "Ref", "-o", os.path.join(os.path.dirname(mp2_path), "x.lean"),
                        "--map", mp2_path, "--meta", a.ref_meta], check=True)
        mp2 = json.load(open(mp2_path))
        for key in ("inputs", "orig", "mod"):
            by_field = {f: raw for raw, f in mp2[key].items()}
            extra = set(by_field) - set(mp[key].values())
            if key == "inputs" and extra:
                # inputs only the reference build has (an unread X source, say) are held at 0 there
                print(f"reference build only, held at 0: {sorted(extra)}")
                by_field = {f: r for f, r in by_field.items() if f not in extra}
            if set(by_field) != set(mp[key].values()):
                raise SystemExit(f"the two builds' {key} differ: "
                                 f"{sorted(set(by_field) ^ set(mp[key].values()))[:10]}")
            ren = {raw: by_field[f] for raw, f in mp[key].items()}
            mp[key] = {ren[raw]: f for raw, f in mp[key].items()}
            if key == "orig":
                ren_o = ren
            if key == "mod":
                ren_m = ren
        mp["pairs"] = {ren_o[g]: ren_m[k] for g, k in mp["pairs"].items()}
    else:
        on_amount = {n: v["k"] for n, v in amounts.items()}
        ref = Ref(a.btor, a.info)
    width = ref.width
    missing = (set(mp["orig"]) | set(mp["mod"])) - set(ref.states)
    if missing:
        raise SystemExit(f"Lean registers btorsim does not have: {sorted(missing)[:10]}")

    cases = []
    for _ in range(a.traces):
        sels = {n: rng.getrandbits(1) for n in mp["sels"]}
        ins = [{n: (rng.getrandbits(width[n]) if rng.random() < 0.7 else rng.choice([0, (1 << width[n]) - 1]))
                for n in mp["inputs"]} for _ in range(a.cycles)]
        # keep reset mostly inactive so state builds up; its polarity is not known here, so half the
        # traces hold it mostly low (active-high reset) and half mostly high (active-low reset)
        idle = rng.getrandbits(1)
        for frame in ins:
            for n in frame:
                if n.endswith("rst") or n.endswith("reset"):
                    frame[n] = (1 - idle) if rng.random() < 0.1 else idle
        st0 = {}
        for side in ("orig", "mod"):
            for st in mp[side]:
                iv = ref.init.get(st)
                if iv is None:
                    # free power-up value; shared with the other copy's register of the same name
                    # if that one is free too (the emitter's init relation)
                    other = mp["pairs"].get(st) if side == "orig" else \
                        next((o for o, mm in mp["pairs"].items() if mm == st), None)
                    if other is not None and other not in ref.init and other in st0:
                        iv = st0[other]
                    else:
                        iv = rng.getrandbits(width[st])
                st0[st] = iv
        for st in ref.states:   # registers the Lean model drops: any start value, not compared
            st0.setdefault(st, ref.init.get(st, rng.getrandbits(width[st])))
        cases.append((sels, ins, st0))

    # reference side: the selects ride along as inputs on every frame
    ref_out = [ref.oks(st0, [{**fr, **sels} for fr in ins]) for sels, ins, st0 in cases]

    # From-reset problems: the reset level must really reset. From two random start states, on the
    # same random inputs, one cycle with reset at a level (as AfterReset allows); count the golden registers that end
    # equal. Holding the asserted level must settle more of them than holding the released one,
    # or the expression's polarity is wrong (and the from-reset query would be run in reset).
    rs = mp.get("reset")
    if rs is not None:
        def settled(level: int) -> int:
            n_eq = 0
            for _ in range(16):
                frames = [{n: rng.getrandbits(width[n]) for n in mp["inputs"]} for _ in range(2)]
                for fr_in in frames:
                    fr_in[rs["input"]] = level
                ends = []
                for _ in range(2):
                    start = {st: rng.getrandbits(width[st]) for st in ref.states}
                    states, _ = ref.run(start, frames)
                    ends.append({st: states[1][st] for st in mp["orig"]})   # after one cycle
                n_eq += sum(ends[0][st] == ends[1][st] for st in mp["orig"])
            return n_eq
        on, off = settled(rs["active"]), settled(1 - rs["active"])
        print(f"reset {rs['input']} active {rs['active']}: {on} register values settled while held, {off} while released")
        if on <= off:
            raise SystemExit(f"reset {rs['input']}: holding it at {rs['active']} settles no more registers than "
                             f"releasing it ({on} vs {off}); is the polarity right?")

    # Lean side
    lines = [f"import PapercutsLean.Gen.{a.name}", f"open Papercuts Papercuts.Gen.{a.name}", ""]
    lines.append("def trace (S : Sel) (g : orig.St) (m : mod.St) : List In → List String\n"
                 "  | [] => []\n"
                 "  | i :: is => s!\"{check S g m i} {(repr g).pretty 1000000} {(repr m).pretty 1000000}\" :: trace S (orig.step g i) (mod.step S m i) is")
    for k, (sels, ins, st0) in enumerate(cases):
        S = rec({f: (lean_bv(on_amount[n] if sels[n] else 0, amounts[n]["bits"]) if n in amounts
                     else lean_bv(sels[n], 1)) for n, f in mp["sels"].items()})
        g = rec({f: lean_bv(st0[n], width[n]) for n, f in mp["orig"].items()})
        m = rec({f: lean_bv(st0[n], width[n]) for n, f in mp["mod"].items()})
        il = "[" + ", ".join(rec({f: lean_bv(fr[n], width[n]) for n, f in mp["inputs"].items()}) for fr in ins) + "]"
        lines.append(f"#eval (trace {S} {g} {m} {il}).forM IO.println")
        lines.append("#eval IO.println \"--\"")
    tf = os.path.join(tempfile.mkdtemp(), "Diff.lean")
    open(tf, "w").write("\n".join(lines) + "\n")
    subprocess.run(["lake", "build", f"PapercutsLean.Gen.{a.name}"], cwd=ROOT, check=True, capture_output=True)
    r = subprocess.run(["lake", "env", "lean", tf], cwd=ROOT, capture_output=True, text=True)
    if r.returncode:
        print(r.stdout, r.stderr)
        return 2
    blocks = [b.strip().splitlines() for b in r.stdout.split("--") if b.strip()]
    if len(blocks) != len(ref_out):
        print(f"lean printed {len(blocks)} traces, expected {len(ref_out)}")
        return 1
    fld = re.compile(r"(\w+) := (0x[0-9a-f]+|\d+)#\d+")
    bad = 0
    for k, (rows, block) in enumerate(zip(ref_out, blocks)):
        if len(block) != len(rows):
            print(f"trace {k}: lean printed {len(block)} cycles, expected {len(rows)}")
            bad += len(rows)
            continue
        for c, ((ok, regs), line) in enumerate(zip(rows, block)):
            lok = line.split(" ", 1)[0] == "true"
            parts = line.split("} {")
            lg = dict((f, int(v, 0)) for f, v in fld.findall(parts[0]))
            lm = dict((f, int(v, 0)) for f, v in fld.findall(parts[1])) if len(parts) > 1 else {}
            exp_g = {mp["orig"][s]: v for s, v in regs.items() if s in mp["orig"]}
            exp_m = {mp["mod"][s]: v for s, v in regs.items() if s in mp["mod"]}
            if lok != ok or lg != exp_g or lm != exp_m:
                bad += 1
                if bad <= 5:
                    print(f"trace {k} cycle {c}: btorsim ok={ok} g={exp_g} m={exp_m}\n  lean {line}")
    total = sum(len(r) for r in ref_out)
    print(f"{a.name}: {total - bad}/{total} cycles agree with btorsim "
          f"({sum(not ok for rows in ref_out for ok, _ in rows)} failing checks seen)")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
