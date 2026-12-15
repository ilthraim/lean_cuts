#!/usr/bin/env python3
"""Re-run the proof checker on saved runs and record the new verdict.

    python3 harness/rejudge.py results/<tag> [--reason "why"]

For a run whose checking step failed for a reason outside the agent's control (the checker's
environment, not the proof), this re-checks results/<tag>/<Name>/solution.lean against the same
problem file the run used (problem.lean when the run had --helpers, else PapercutsLean/Gen/<Name>.lean)
and checks its hash against run.json's problem_sha256. run.json and verdict.json are updated; the
original verdict is kept in run.json under "original_verdict" with the reason for re-judging.
A run already re-judged is refused, so the original verdict is never overwritten.
"""
import argparse
import datetime as dt
import hashlib
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
from check_proof import check  # noqa: E402
from scrub import Scrubber  # noqa: E402


def rejudge(run_dir: str, why: str) -> dict:
    rj = os.path.join(run_dir, "run.json")
    s = json.load(open(rj))
    if "original_verdict" in s:
        raise SystemExit(f"{run_dir}: already re-judged")
    gen = os.path.join(run_dir, "problem.lean")
    if not s["condition"].get("helpers"):
        gen = os.path.join(ROOT, "PapercutsLean", "Gen", s["name"] + ".lean")
    sha = hashlib.sha256(open(gen, "rb").read()).hexdigest()
    if sha != s["problem_sha256"]:
        raise SystemExit(f"{run_dir}: {gen} is not the problem this run was given (sha mismatch)")
    v = check(gen, os.path.join(run_dir, "solution.lean"))
    sc = Scrubber()
    keys = ("accepted", "reason", "axioms", "bv_decide_native", "proof_lines", "witness", "objective")
    s["original_verdict"] = {k: s.get(k) for k in keys}
    s["original_verdict"]["rejudged_utc"] = dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds")
    s["original_verdict"]["rejudge_reason"] = why
    s.update({"accepted": v["ok"], "reason": sc.obj(v.get("reason")), "axioms": v.get("axioms"),
              "bv_decide_native": v.get("bv_decide_native"), "proof_lines": v.get("proof_lines"),
              "witness": v.get("witness"), "objective": v.get("objective")})
    with open(rj, "w") as f:
        json.dump(s, f, indent=1)
    with open(os.path.join(run_dir, "verdict.json"), "w") as f:
        json.dump(sc.obj(v), f, indent=1)
    return s


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("tag_dir")
    ap.add_argument("--reason", required=True)
    a = ap.parse_args()
    for n in sorted(os.listdir(a.tag_dir)):
        d = os.path.join(a.tag_dir, n)
        if os.path.isfile(os.path.join(d, "run.json")):
            s = rejudge(d, a.reason)
            print(f"{n:32} {s['original_verdict']['accepted']!s:5} -> {s['accepted']!s:5} {s['reason'] or ''}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
