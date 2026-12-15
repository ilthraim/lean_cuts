#!/usr/bin/env python3
"""One row per run: status, verdict, objective, cost, time, effort.

    python3 analysis/summarize.py results/eval1 [results/eval2 ...] [--csv out.csv]
"""
from __future__ import annotations

import argparse
import csv
import glob
import json
import os
import sys

COLS = ["tag", "name", "status", "accepted", "objective", "cost_usd", "wall_s", "turns", "effort",
        "models_used", "bv_decide_native", "proof_lines", "lean_calls", "api_retries", "outside", "reason"]


def rows(dirs: list[str]) -> list[dict]:
    out = []
    for d in dirs:
        for p in sorted(glob.glob(os.path.join(d, "*", "run.json"))):
            r = json.load(open(p))
            obj = r.get("objective") or {}
            out.append({
                "tag": r.get("tag"), "name": r.get("name"), "status": r.get("status"), "accepted": r.get("accepted"),
                "objective": "/".join(str(v) for v in obj.values()), "cost_usd": r.get("cost_usd"),
                "wall_s": r.get("wall_s"), "turns": r.get("turns"), "effort": r.get("effort"),
                "models_used": " ".join(r.get("models_used") or []),
                "bv_decide_native": r.get("bv_decide_native"), "proof_lines": r.get("proof_lines"),
                "lean_calls": sum(v for k, v in (r.get("tool_calls") or {}).items() if k.startswith("mcp__lean")),
                "api_retries": r.get("api_retries"), "outside": len(r.get("paths_outside_scratch") or []),
                "reason": r.get("reason") or ""})
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("dirs", nargs="+")
    ap.add_argument("--csv")
    a = ap.parse_args()
    rs = rows(a.dirs)
    if a.csv:
        with open(a.csv, "w", newline="") as f:
            w = csv.DictWriter(f, COLS)
            w.writeheader()
            w.writerows(rs)
    widths = {c: max(len(c), *(len(str(r[c])) for r in rs)) if rs else len(c) for c in COLS}
    print("  ".join(c.ljust(widths[c]) for c in COLS))
    for r in rs:
        print("  ".join(str(r[c]).ljust(widths[c]) for c in COLS))
    cost = sum(r["cost_usd"] or 0 for r in rs)
    print(f"\n{sum(bool(r['accepted']) for r in rs)}/{len(rs)} accepted, ${cost:.2f} total")
    return 0


if __name__ == "__main__":
    sys.exit(main())
