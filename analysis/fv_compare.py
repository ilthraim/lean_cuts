#!/usr/bin/env python3
"""Compare an accepted run's proved-maximal cut set with the paper's FV (Jasper) results.

    python3 analysis/fv_compare.py results/eval1/QnrAmt [more run dirs...] [--json out.json]

A cut is matched to FV by its site (module, source line) and type; a "site" is (module, line), so
the two cuts of a same-node pair (keep-true/keep-false, force-const 0/1) are one site. FV's per-cut
records come from data/fv/<design>.jsonl (the paper freeze's replay results: each cut checked on
its own against the original in Jasper); `valid` there means Jasper proved that cut alone.

For each run: the sites the agent's witness turns on, the sites FV proved, and the three-way split
(both / Lean only / FV only). An FV-only site is classified as held off in the Lean problem (its
selects are pinned to 0), absent from the Lean problem (papercuts made no mux for it), or present
but not chosen (the Lean proof shows it cannot join the maximal set). Bit-shrink amounts are
compared where both sides chose the site.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DESC = re.compile(r"^(\S+) cut (\d+): (.+?), line (\d+)(?:, removes (\d+) bits?)?$")


def cut_table(meta: dict) -> dict[str, dict]:
    t = {}
    for sel, desc in meta["cuts"].items():
        m = DESC.match(desc)
        if not m:
            raise SystemExit(f"unparsed cut description {desc!r}")
        t[sel] = {"module": m.group(1), "index": int(m.group(2)), "type": m.group(3), "line": int(m.group(4))}
    return t


def fv_cuts(design: str) -> list[dict]:
    path = os.path.join(ROOT, "data", "fv", design + ".jsonl")
    if not os.path.exists(path):
        return []
    return [r for r in map(json.loads, open(path)) if r.get("phase") == "cuts"]


def compare(run_dir: str) -> dict:
    r = json.load(open(os.path.join(run_dir, "run.json")))
    name = r["name"]
    if not r.get("accepted"):
        return {"name": name, "run": run_dir, "skipped": f"not accepted ({r.get('reason')})"}
    if r.get("witness") is None:
        return {"name": name, "run": run_dir, "skipped": "no witness recorded"}
    index = json.load(open(os.path.join(ROOT, "problems", "index.json")))[name]
    if index["kind"] != "dataset":
        return {"name": name, "run": run_dir, "skipped": "fixture (no FV results)"}
    meta = json.load(open(os.path.join(ROOT, "problems", name, "meta.json")))
    cuts = cut_table(meta)
    shrink = meta.get("shrink") or {}
    # amount-field problems are generated from the widest-amount build (build/amount_build.py --mode max)
    amount_fields = index.get("build") == "rebuild_max"
    pinned = set(meta.get("pin_zero") or [])
    lean = {}
    for sel, v in (r.get("witness") or {}).items():
        c = cuts[sel]
        site = (c["module"], c["line"])
        amt = None
        if c["type"] == "bitshrink":
            amt = v if amount_fields else (shrink.get(sel, {}).get("amount") or 1)
        lean[site] = {"select": sel, "type": c["type"], "amount": amt}
    fv = fv_cuts(index["design"])
    if not fv:
        return {"name": name, "run": run_dir, "skipped": f"no FV results for {index['design']}"}
    fv_sites: dict = {}
    for x in fv:
        if x.get("valid"):
            s = fv_sites.setdefault((x["module"], x["line"]), {"types": [], "amount": None})
            s["types"].append(x["type"])
            if x["type"] == "bitshrink":
                s["amount"] = int(x.get("shrink_amount") or 1)
    problem_sites: dict = {}
    for sel, c in cuts.items():
        problem_sites.setdefault((c["module"], c["line"]), []).append(sel)
    both = sorted(set(lean) & set(fv_sites))
    fv_only = []
    for site in sorted(set(fv_sites) - set(lean)):
        sels = problem_sites.get(site, [])
        why = ("not in the Lean problem" if not sels else
               "held off in the Lean problem" if all(s in pinned for s in sels) else "in the problem, not chosen")
        fv_only.append({"site": list(site), "fv_types": fv_sites[site]["types"], "why": why})
    amounts = [{"site": list(s), "lean": lean[s]["amount"], "fv": fv_sites[s]["amount"]}
               for s in both if lean[s]["amount"] is not None or fv_sites[s]["amount"] is not None]
    fv_verdicts = {}
    for x in fv:
        fv_verdicts.setdefault((x["module"], x["line"]), set()).add(x["verdict"])
    lean_only = [{"site": list(s), "type": lean[s]["type"], "amount": lean[s]["amount"],
                  "fv_verdicts": sorted(fv_verdicts.get(s, {"not checked"}))} for s in sorted(set(lean) - set(fv_sites))]
    return {"name": name, "run": run_dir, "design": index["design"], "objective": r.get("objective"),
            "lean_sites": len(lean), "fv_sites": len(fv_sites), "both": len(both),
            "lean_only": lean_only, "fv_only": fv_only, "amounts": amounts}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("runs", nargs="+")
    ap.add_argument("--json")
    a = ap.parse_args()
    out = [compare(d) for d in a.runs]
    for c in out:
        if "skipped" in c:
            print(f"{c['name']}: skipped, {c['skipped']}")
            continue
        print(f"{c['name']} ({c['design']}): objective {c['objective']}; sites Lean {c['lean_sites']}, "
              f"FV {c['fv_sites']}, both {c['both']}")
        for x in c["lean_only"]:
            print(f"  Lean only: {x['site']} {x['type']} amount={x['amount']} (FV: {', '.join(x['fv_verdicts'])})")
        for x in c["fv_only"]:
            print(f"  FV only:   {x['site']} {x['fv_types']} ({x['why']})")
        for x in c["amounts"]:
            if x["lean"] != x["fv"]:
                print(f"  amount differs at {x['site']}: Lean {x['lean']}, FV {x['fv']}")
    if a.json:
        with open(a.json, "w") as f:
            json.dump(out, f, indent=1)
    return 0


if __name__ == "__main__":
    sys.exit(main())
