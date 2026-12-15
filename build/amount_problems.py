#!/usr/bin/env python3
"""Build the amount-field version <Name>Amt of dataset problems, next to the 1-bit <Name> problem.

    PAPERCUTS_WORKSPACE=... python3 build/amount_problems.py Fht Rtc ...

For each name (an existing dataset problem with at least one bitshrink):
  1. build/amount_build.py <design> --mode max   (every cut muxed, each bitshrink at its widest)
  2. build/real_miter.py <design> --rebuilt work/rebuild_max
  3. problems/<Name>Amt/{miter.btor, miter.info, meta.json}, an index entry (build rebuild_max,
     objective lex(cuts,bits)) and the set "amount"
  4. build/difftest.py --amount-fields (writes PapercutsLean/Gen/<Name>Amt.lean and checks it
     against smt_ec's btor2z3), at the widest amounts and against builds with random amounts
A cut held off in the 1-bit problem as inert can be live here: a wider shrink changes more.
"""
from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
from workspace import WORKSPACE  # noqa: E402

PC_PY = os.path.join(WORKSPACE, "papercuts", ".venv", "bin", "python")
EC_PY = os.path.join(WORKSPACE, "smt_ec", ".venv", "bin", "python")
RAND_SEEDS = (1, 2)


def run(cmd: list[str]) -> str:
    p = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True)
    if p.returncode != 0:
        raise SystemExit(f"failed: {' '.join(cmd)}\n{p.stdout[-2000:]}\n{p.stderr[-2000:]}")
    return p.stdout


def build(name: str, index: dict) -> str:
    src = index[name]
    if src.get("kind") != "dataset" or src.get("build"):
        raise SystemExit(f"{name}: not a 1-bit dataset problem")
    design = src["design"]
    old = json.load(open(os.path.join(ROOT, "problems", name, "meta.json")))
    if not any("bitshrink" in v for v in old["cuts"].values()):
        raise SystemExit(f"{name}: no bitshrink cuts")
    run([PC_PY, "build/amount_build.py", design, "--mode", "max"])
    run([PC_PY, "build/real_miter.py", design, "--rebuilt", "work/rebuild_max"])
    wd = os.path.join("work", design + "@rebuild_max")
    meta = json.load(open(os.path.join(ROOT, wd, "meta.json")))
    new = name + "Amt"
    out = os.path.join(ROOT, "problems", new)
    os.makedirs(out, exist_ok=True)
    shutil.copy(meta["btor"], os.path.join(out, "miter.btor"))
    shutil.copy(meta["info"], os.path.join(out, "miter.info"))
    source = os.path.join(wd, os.path.basename(meta["btor"]))
    meta["btor"], meta["info"] = "miter.btor", "miter.info"
    with open(os.path.join(out, "meta.json"), "w") as f:
        json.dump(meta, f, indent=1)
    index[new] = {"objective": "lex(cuts,bits)", "kind": "dataset", "design": design,
                  "build": "rebuild_max", "source": source}
    d = os.path.join("problems", new)
    res = run([EC_PY, "build/difftest.py", f"{d}/miter.btor", f"{d}/miter.info", new, "--traces", "10",
               "--cycles", "12", "--meta", f"{d}/meta.json", "--amount-fields"]).strip().splitlines()[-1]
    # amounts between 0 and the widest: the z3 side runs builds muxed with random amounts
    for seed in RAND_SEEDS:
        run([PC_PY, "build/amount_build.py", design, "--mode", "rand", "--seed", str(seed)])
        run([PC_PY, "build/real_miter.py", design, "--rebuilt", "work/rebuild_rand"])
        rd = os.path.join(ROOT, "work", design + "@rebuild_rand")
        rm = json.load(open(os.path.join(rd, "meta.json")))
        res += "; rand seed %d: " % seed + run(
            [EC_PY, "build/difftest.py", f"{d}/miter.btor", f"{d}/miter.info", new, "--traces", "10",
             "--cycles", "12", "--meta", f"{d}/meta.json", "--amount-fields", "--seed", str(seed),
             "--z3-btor", rm["btor"], "--z3-info", rm["info"], "--z3-meta", os.path.join(rd, "meta.json")]
        ).strip().splitlines()[-1].split(": ", 1)[1]
    held = [p for p in old["pin_zero"] if p not in meta["pin_zero"]]
    return (f"{new}: {len(meta['selects'])} selects ({len(meta['shrink'])} with amounts), "
            f"{len(old['selects'])} in {name}; live here, held off there: {held}; {res}")


def main() -> int:
    ipath = os.path.join(ROOT, "problems", "index.json")
    spath = os.path.join(ROOT, "problems", "sets.json")
    index, sets = json.load(open(ipath)), json.load(open(spath))
    for name in sys.argv[1:]:
        print(build(name, index), flush=True)
        if name + "Amt" not in sets.setdefault("amount", []):
            sets["amount"].append(name + "Amt")
        with open(ipath, "w") as f:
            json.dump(index, f, indent=1)
        with open(spath, "w") as f:
            f.write("{\n" + ",\n".join(f" {json.dumps(k)}: {json.dumps(v)}" for k, v in sets.items()) + "\n}\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
