#!/usr/bin/env python3
"""Differential test of btor2lean: run random concrete traces through the generated Lean model
(`#eval`) and through smt_ec's btor2z3 (an independent BTOR2 implementation), and compare
the check and every register's value on every cycle.

Run with smt_ec's venv (it has z3), from the Lean project root:
    $PAPERCUTS_WORKSPACE/smt_ec/.venv/bin/python build/difftest.py design.btor design.info Name --traces 20 --cycles 12

Amount fields (btor2lean --amount-fields; pass --amount-fields and --meta): a select that is on sets
its amount to the most the BTOR2 removes (k), so the Lean model at amount k is compared with the
BTOR2's mux. With --z3-btor/--z3-info/--z3-meta the z3 side runs a DIFFERENT build of the same
design (muxed with other amounts, e.g. build/amount_build.py --mode fv or rand): a select that is on
then sets the Lean amount to that build's amount, so amounts between 0 and k are checked too.
"""
from __future__ import annotations

import argparse
import json
import os
import random
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
from workspace import WORKSPACE  # noqa: E402
sys.path.insert(0, os.path.join(WORKSPACE, "smt_ec", "src"))
import z3  # noqa: E402
from btor2z3 import Design  # noqa: E402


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
    ap.add_argument("--z3-btor", help="run the z3 side on this build instead (same design, other amounts)")
    ap.add_argument("--z3-info")
    ap.add_argument("--z3-meta", help="that build's meta.json (its shrink amounts)")
    a = ap.parse_args()
    rng = random.Random(a.seed)

    gen = os.path.join(ROOT, "PapercutsLean", "Gen", f"{a.name}.lean")
    mp_path = os.path.join(tempfile.mkdtemp(), "map.json")
    subprocess.run([sys.executable, os.path.join(HERE, "btor2lean.py"), a.btor, "--info", a.info,
                    "--name", a.name, "-o", gen, "--map", mp_path] + (["--meta", a.meta] if a.meta else [])
                   + (["--amount-fields"] if a.amount_fields else []), check=True)
    mp = json.load(open(mp_path))
    amounts = mp.get("amounts", {})   # raw select name -> {field, k, bits}
    if a.z3_btor:
        if not (a.z3_info and a.z3_meta):
            raise SystemExit("--z3-btor needs --z3-info and --z3-meta")
        other = json.load(open(a.z3_meta)).get("shrink", {})
        on_amount = {n: other[n]["amount"] for n in amounts if n in other}
        missing = sorted(set(amounts) - set(on_amount))
        if missing:
            raise SystemExit(f"the z3 build has no amount for {missing}")
        d = Design.from_file(a.z3_btor, a.z3_info)
        # Unnamed registers are `_anon<node id>` in btor2z3, and node ids differ between builds; the
        # emitter names them from their `$driver$` symbol, which does not. So match the two builds'
        # registers and inputs through the emitter's field names (every field must be in both).
        mp2_path = os.path.join(tempfile.mkdtemp(), "map.json")
        subprocess.run([sys.executable, os.path.join(HERE, "btor2lean.py"), a.z3_btor, "--info", a.z3_info,
                        "--name", a.name + "Z3", "-o", os.path.join(os.path.dirname(mp2_path), "x.lean"),
                        "--map", mp2_path, "--meta", a.z3_meta], check=True)
        mp2 = json.load(open(mp2_path))
        for key in ("inputs", "orig", "mod"):
            by_field = {f: raw for raw, f in mp2[key].items()}
            extra = set(by_field) - set(mp[key].values())
            if key == "inputs" and extra:
                # inputs only the z3 build has (an unread X source, say) are held at 0 there
                print(f"z3 build only, held at 0: {sorted(extra)}")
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
        d = Design.from_file(a.btor, a.info)
    clocks = {d.nodes[c].sym for c in d.clocks if c in d.nodes}
    width = {n: w for n, (_, w) in {**d.inputs, **d.states}.items()}

    def init_value(st: str) -> int | None:
        if st not in d.init:
            return None
        fr = d.frame("init0")
        return z3.simplify(fr.values[d.init[st]]).as_long()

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
                iv = init_value(st)
                if iv is None:
                    # free power-up value; shared with the other copy's register of the same name
                    # if that one is free too (the emitter's init relation)
                    other = mp["pairs"].get(st) if side == "orig" else \
                        next((o for o, mm in mp["pairs"].items() if mm == st), None)
                    if other is not None and init_value(other) is None and other in st0:
                        iv = st0[other]
                    else:
                        iv = rng.getrandbits(width[st])
                st0[st] = iv
        cases.append((sels, ins, st0))

    # z3 side
    z3_out = []
    for sels, ins, st0 in cases:
        states = {s: z3.BitVecVal(v, width[s]) for s, v in st0.items()}
        rows = []
        for frame in ins:
            fin = {n: z3.BitVecVal(v, width[n]) for n, v in {**frame, **sels}.items()}
            for c in clocks:
                fin[c] = z3.BitVecVal(0, 1)
            for n, (_, w) in d.inputs.items():   # selects held off
                fin.setdefault(n, z3.BitVecVal(0, w))
            fr = d.frame("x", inputs=fin, states=states)
            ok = z3.is_true(z3.simplify(fr.ok))
            rows.append((ok, {s: z3.simplify(states[s]).as_long() for s in states}))
            states = {s: z3.simplify(e) for s, e in fr.next.items()}
        z3_out.append(rows)

    # From-reset problems: the reset level must really reset. From two random start states, on the
    # same random inputs, two cycles with reset at a level; count the golden registers that end
    # equal. Holding the asserted level must settle more of them than holding the released one,
    # or the expression's polarity is wrong (and the from-reset query would be run in reset).
    rs = mp.get("reset")
    if rs is not None:
        def settled(level: int) -> int:
            n_eq = 0
            for _ in range(4):
                frames = [{n: rng.getrandbits(width[n]) for n in mp["inputs"]} for _ in range(2)]
                for fr_in in frames:
                    fr_in[rs["input"]] = level
                ends = []
                for _ in range(2):
                    states = {st: z3.BitVecVal(rng.getrandbits(width[st]), width[st]) for st in width
                              if st in mp["orig"] or st in mp["mod"]}
                    for fr_in in frames:
                        fin = {n: z3.BitVecVal(v, width[n]) for n, v in fr_in.items()}
                        for c in clocks:
                            fin[c] = z3.BitVecVal(0, 1)
                        for n, (_, w) in d.inputs.items():
                            fin.setdefault(n, z3.BitVecVal(0, w))
                        states = {st: z3.simplify(e) for st, e in d.frame("r", inputs=fin, states=states).next.items()}
                    ends.append({st: states[st].as_long() for st in mp["orig"]})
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
    fld = re.compile(r"(\w+) := (0x[0-9a-f]+|\d+)#\d+")
    bad = 0
    for k, (rows, block) in enumerate(zip(z3_out, blocks)):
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
                    print(f"trace {k} cycle {c}: z3 ok={ok} g={exp_g} m={exp_m}\n  lean {line}")
    total = sum(len(r) for r in z3_out)
    if len(blocks) != len(z3_out):
        print(f"lean printed {len(blocks)} traces, expected {len(z3_out)}")
        return 1
    print(f"{a.name}: {total - bad}/{total} cycles agree "
          f"({sum(not ok for rows in z3_out for ok, _ in rows)} failing checks seen)")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
