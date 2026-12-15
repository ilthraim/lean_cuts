#!/usr/bin/env python3
"""Search a problem for non-monotone cuts: a cut that fails on its own but holds when other cuts
are also on. Power-up semantics (Core.lean Valid): both copies start in one shared power-up state
(paired registers equal and free unless the BTOR2 gives an init), inputs free.

For every cut A that fails alone within --depth cycles, a synthesizer/verifier loop over select
assignments:
  synthesizer  an admissible assignment with A on that passes every counterexample trace found so
               far (the traces are concrete; the selects stay symbolic)
  verifier     bounded model check of that assignment to --depth cycles from a free power-up state;
               a failing trace joins the pool (shared by every A of the design)
Outcomes per cut:
  excluded     the synthesizer has no assignment: A is in no valid cut set at all. Sound for every
               depth: each trace in the pool is a real counterexample.
  rescued      an assignment with A on passed the bounded check; it is then shrunk to a smallest
               rescue set (dropping cuts while the check still passes). Bounded: a candidate, to be
               proved (e.g. in Lean) before it is claimed.
  undecided    --max-iters reached, or a solver call ran past --timeout-s.
With --witness (an accepted run.json), a cut of the Lean-proved witness that fails alone is reported
rescued by the rest of the witness, proved.

    PAPERCUTS_WORKSPACE=... $PAPERCUTS_WORKSPACE/smt_ec/.venv/bin/python analysis/nonmonotone.py Fht --depth 10
"""
from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, os.path.join(ROOT, "build"))
from workspace import WORKSPACE  # noqa: E402
sys.path.insert(0, os.path.join(WORKSPACE, "smt_ec", "src"))
import z3  # noqa: E402
from btor2z3 import Design  # noqa: E402


def lean_map(name: str) -> dict:
    prob = os.path.join(ROOT, "problems", name)
    tmp = tempfile.mkdtemp()
    mp = os.path.join(tmp, "map.json")
    subprocess.run([sys.executable, os.path.join(ROOT, "build", "btor2lean.py"), os.path.join(prob, "miter.btor"),
                    "--info", os.path.join(prob, "miter.info"), "--name", name + "Chk",
                    "-o", os.path.join(tmp, "x.lean"), "--map", mp, "--meta", os.path.join(prob, "meta.json")],
                   check=True)
    return json.load(open(mp))


class Undecided(Exception):
    pass


class Problem:
    def __init__(self, name: str, depth: int, timeout_s: int):
        prob = os.path.join(ROOT, "problems", name)
        self.meta = json.load(open(os.path.join(prob, "meta.json")))
        mp = lean_map(name)
        if mp.get("amounts"):
            raise SystemExit(f"{name} has amount fields; this search handles 1-bit selects only")
        if mp.get("reset") is not None:
            raise SystemExit(f"{name} is a from-reset problem; this search uses power-up semantics")
        d = Design.from_file(os.path.join(prob, "miter.btor"), os.path.join(prob, "miter.info"))
        self.sels = sorted(mp["sels"])
        for a, b in self.meta.get("exclusive", []):
            for x in (a, b):
                if x not in self.sels and x not in self.meta.get("pin_zero", []):
                    raise SystemExit(f"exclusive select {x} is neither a select nor pinned")
        self.excl = [(a, b) for a, b in self.meta.get("exclusive", []) if a in self.sels and b in self.sels]
        self.sv = {n: z3.BitVec("sel." + n, 1) for n in self.sels}
        clocks = {d.nodes[c].sym for c in d.clocks if c in d.nodes}
        # power-up state: BTOR2 init where given, else one free value per paired register
        init0 = d.frame("init0")
        states, self.start_vars = {}, []
        for st in d.states:
            if st in d.init:
                states[st] = init0.values[d.init[st]]
        for g, m in mp["pairs"].items():
            if g not in states and m not in states:
                v = z3.BitVec("pu." + g, d.states[g][1])
                states[g] = states[m] = v
                self.start_vars.append(v)
        for st, (_, w) in d.states.items():
            if st not in states:
                v = z3.BitVec("pu." + st, w)
                states[st] = v
                self.start_vars.append(v)
        self.in_vars, self.oks = [], []
        for k in range(depth):
            ins = {}
            for n, (_, w) in d.inputs.items():
                if n in self.sv:
                    ins[n] = self.sv[n]
                elif n in clocks or n.startswith("pc_sel"):
                    ins[n] = z3.BitVecVal(0, w)   # clocks; selects pinned or unread: off
                else:
                    ins[n] = z3.BitVec(f"in{k}.{n}", w)
                    self.in_vars.append(ins[n])
            fr = d.frame(f"f{k}", inputs=ins, states=states)
            self.oks.append(fr.ok)
            states = dict(fr.next)
        self.ver = z3.Solver()
        self.ver.set("timeout", timeout_s * 1000)
        self.timeout_s = timeout_s
        self.ver.add(z3.Or([z3.Not(o) for o in self.oks]))
        self.pool: list[z3.BoolRef] = []   # per trace: the constraint "passes this trace" on the selects

    def assign(self, on: set[str]) -> list:
        return [self.sv[n] == (1 if n in on else 0) for n in self.sels]

    def verify(self, on: set[str]) -> z3.BoolRef | None:
        """None if `on` passes the bounded check; else the failing trace as a constraint on the selects."""
        r = self.ver.check(*self.assign(on))
        if r == z3.unsat:
            return None
        if r != z3.sat:
            raise Undecided(f"verifier: {r} after {self.timeout_s} s")
        m = self.ver.model()
        sub = [(v, m.eval(v, model_completion=True)) for v in self.start_vars + self.in_vars]
        n = next(i for i, o in enumerate(self.oks) if z3.is_false(m.eval(o, model_completion=True)))
        c = z3.simplify(z3.substitute(z3.And(self.oks[:n + 1]), *sub)) if sub else z3.simplify(z3.And(self.oks[:n + 1]))
        return c

    def search(self, a: str, max_iters: int, proved: set[str]) -> dict:
        t0 = time.time()
        try:
            return self._search(a, max_iters, proved, t0)
        except Undecided as e:
            return {"cut": a, "outcome": "undecided", "why": str(e), "s": round(time.time() - t0, 1)}

    def _search(self, a: str, max_iters: int, proved: set[str], t0: float) -> dict:
        cex = self.verify({a})
        if cex is None:
            return {"cut": a, "outcome": "valid alone"}
        if a in proved:
            # a cut of a set Lean proved valid (the agent's accepted witness) that fails alone: the
            # witness itself rescues it, proved for all time
            return {"cut": a, "outcome": "rescued", "rescue": sorted(proved - {a}), "proved": True,
                    "s": round(time.time() - t0, 1)}
        self.pool.append(cex)
        syn = z3.Solver()
        syn.set("timeout", self.timeout_s * 1000)
        syn.add(self.sv[a] == 1)
        for x, y in self.excl:
            syn.add(z3.Not(z3.And(self.sv[x] == 1, self.sv[y] == 1)))
        added = 0
        for it in range(max_iters):
            for c in self.pool[added:]:
                syn.add(c)
            added = len(self.pool)
            r = syn.check()
            if r == z3.unsat:
                return {"cut": a, "outcome": "excluded", "iters": it, "s": round(time.time() - t0, 1)}
            if r != z3.sat:
                raise Undecided(f"synthesizer: {r} after {self.timeout_s} s")
            m = syn.model()
            on = {n for n in self.sels if m.eval(self.sv[n], model_completion=True).as_long() == 1}
            cex = self.verify(on)
            if cex is None:
                # shrink: drop other cuts while the bounded check still passes
                for n in sorted(on - {a}):
                    if self.verify(on - {n}) is None:
                        on = on - {n}
                return {"cut": a, "outcome": "rescued", "rescue": sorted(on - {a}), "iters": it,
                        "s": round(time.time() - t0, 1)}
            self.pool.append(cex)
        return {"cut": a, "outcome": "undecided", "iters": max_iters, "s": round(time.time() - t0, 1)}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("name")
    ap.add_argument("--depth", type=int, default=10)
    ap.add_argument("--max-iters", type=int, default=300)
    ap.add_argument("--out", help="JSON results")
    ap.add_argument("--timeout-s", type=int, default=600, help="per solver call; past it the cut is undecided")
    ap.add_argument("--witness", help="an accepted run.json: its witness is a set Lean proved valid")
    a = ap.parse_args()
    t0 = time.time()
    proved = set()
    if a.witness:
        r = json.load(open(a.witness))
        if not r.get("accepted") or r.get("name") != a.name:
            raise SystemExit(f"{a.witness} is not an accepted run of {a.name}")
        proved = {s for s, v in r["witness"].items() if v}
    p = Problem(a.name, a.depth, a.timeout_s)
    print(f"{a.name}: {len(p.sels)} selects, {len(p.excl)} exclusive pairs, depth {a.depth}, "
          f"built in {time.time() - t0:.0f} s", flush=True)
    res = []
    for s in p.sels:
        r = p.search(s, a.max_iters, proved)
        r["desc"] = p.meta["cuts"].get(s)
        res.append(r)
        print(f"  {s}: {r['outcome']}" + (f" with {r['rescue']}" if r.get("rescue") is not None else "")
              + (f" ({r['iters']} iters, {r['s']} s)" if "iters" in r else ""), flush=True)
    counts = {}
    for r in res:
        counts[r["outcome"]] = counts.get(r["outcome"], 0) + 1
    print(f"{a.name}: {counts}; {len(p.pool)} traces; {time.time() - t0:.0f} s", flush=True)
    if a.out:
        os.makedirs(os.path.dirname(os.path.abspath(a.out)), exist_ok=True)
        with open(a.out, "w") as f:
            json.dump({"name": a.name, "depth": a.depth, "counts": counts, "cuts": res}, f, indent=1)
    return 0


if __name__ == "__main__":
    sys.exit(main())
