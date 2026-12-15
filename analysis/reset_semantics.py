#!/usr/bin/env python3
"""Check single cuts of a from-reset problem by bounded model checking on the problem's BTOR2 with
z3 (smt_ec's btor2z3), independent of Lean, under two reset semantics:

  lean    the from-reset query (Core.lean ValidR): both copies start in one shared power-up state
          (paired registers equal, free unless the BTOR2 gives an init), reset is held for
          --reset-cycles cycles through each copy's own logic, then released; the check must hold
          on every cycle after release.
  mapped  as `lean`, but after the reset cycles every modified-copy register is set equal to the
          original's register it pairs with. This approximates Jasper's
          `check_sec -auto_map_reset_x_values on`, which makes each register still unknown after
          reset one free value shared by both copies, whatever logic computed it during reset.

For each cut: the select alone on, every other select off. Prints the first failing cycle, or
"no failure within K cycles" (bounded: a pass is not a proof).

Run with smt_ec's venv, from the repository root:
    PAPERCUTS_WORKSPACE=... $PAPERCUTS_WORKSPACE/smt_ec/.venv/bin/python analysis/reset_semantics.py \
        TestRst pc_sel_top_u_mul_u_FPMult_RoundModule_0 ... --depth 8
"""
from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, os.path.join(ROOT, "build"))
from workspace import WORKSPACE  # noqa: E402
sys.path.insert(0, os.path.join(WORKSPACE, "smt_ec", "src"))
import z3  # noqa: E402
from btor2z3 import Design  # noqa: E402


def lean_map(name: str) -> dict:
    """btor2lean's map (raw BTOR2 names -> fields, register pairs, reset), into a temporary directory."""
    prob = os.path.join(ROOT, "problems", name)
    tmp = tempfile.mkdtemp()
    mp = os.path.join(tmp, "map.json")
    subprocess.run([sys.executable, os.path.join(ROOT, "build", "btor2lean.py"), os.path.join(prob, "miter.btor"),
                    "--info", os.path.join(prob, "miter.info"), "--name", name + "Chk",
                    "-o", os.path.join(tmp, "x.lean"), "--map", mp, "--meta", os.path.join(prob, "meta.json")],
                   check=True)
    return json.load(open(mp))


def check(d: Design, mp: dict, on: str, semantics: str, reset_cycles: int, depth: int, timeout_s: int) -> str:
    clocks = {d.nodes[c].sym for c in d.clocks if c in d.nodes}
    rs = mp["reset"]
    sels = {n: z3.BitVecVal(1 if n == on else 0, d.inputs[n][1]) for n in mp["sels"]}
    # unread selects the emitter left out are still BTOR2 inputs: hold them off
    for n, (_, w) in d.inputs.items():
        if n.startswith("pc_sel") and n not in sels:
            sels[n] = z3.BitVecVal(0, w)
    init0 = d.frame("init0")
    states = {}
    for st in d.states:
        if st in d.init:
            states[st] = init0.values[d.init[st]]
    for g, m in mp["pairs"].items():
        if g not in states and m not in states:
            v = z3.BitVec("pu." + g, d.states[g][1])
            states[g] = states[m] = v
    s = z3.Solver()
    s.set("timeout", timeout_s * 1000)
    fails = []
    for k in range(reset_cycles + depth):
        ins = dict(sels)
        for c in clocks:
            ins[c] = z3.BitVecVal(0, 1)
        in_reset = k < reset_cycles
        ins[rs["input"]] = z3.BitVecVal(rs["active"] if in_reset else 1 - rs["active"], 1)
        fr = d.frame(f"f{k}", inputs=ins, states=states)
        if not in_reset:
            fails.append((k - reset_cycles, z3.Not(fr.ok)))
        states = dict(fr.next)
        if semantics == "mapped" and k == reset_cycles - 1:
            for g, m in mp["pairs"].items():
                states[m] = states[g]
    for n, f in fails:
        s.push()
        s.add(f)
        r = s.check()
        s.pop()
        if r == z3.sat:
            return f"fails {n} cycle(s) after release"
        if r != z3.unsat:
            return f"undecided at cycle {n} ({timeout_s} s)"
        s.add(z3.Not(f))   # first failure: later cycles may assume earlier ones passed
    return f"no failure within {depth} cycles"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("name")
    ap.add_argument("sels", nargs="+")
    ap.add_argument("--depth", type=int, default=8)
    ap.add_argument("--reset-cycles", type=int, default=1)
    ap.add_argument("--timeout-s", type=int, default=600, help="per solver call")
    a = ap.parse_args()
    prob = os.path.join(ROOT, "problems", a.name)
    meta = json.load(open(os.path.join(prob, "meta.json")))
    mp = lean_map(a.name)
    if mp.get("reset") is None:
        raise SystemExit(f"{a.name} is not a from-reset problem")
    d = Design.from_file(os.path.join(prob, "miter.btor"), os.path.join(prob, "miter.info"))
    for n in a.sels:
        if n not in mp["sels"]:
            raise SystemExit(f"{n} is not a select of {a.name}")
        res = {sem: check(d, mp, n, sem, a.reset_cycles, a.depth, a.timeout_s) for sem in ("lean", "mapped")}
        print(f"{n} ({meta['cuts'][n]}): lean: {res['lean']}; mapped: {res['mapped']}", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
