#!/usr/bin/env python3
"""Build the from-reset version <Name>Rst of dataset problems, next to the power-up problem <Name>.

    PAPERCUTS_WORKSPACE=... python3 build/reset_problems.py Xtea Sasc ...

The miter is the problem's own (problems/<Name>/miter.btor); only the query changes. Its meta.json
gains `reset`: the reset expression the paper freeze gave Jasper for the design (`--reset` in
runs/freeze/manifest.jsonl; `name` active high, `!name` active low). btor2lean then emits
`def rst` and states `IsMaxR rst` / `IsMaxLexR rst` (Core.lean): validity after reset, as the FV
check has it. difftest.py writes PapercutsLean/Gen/<Name>Rst.lean, checks the model as for any
problem, and checks that the reset level really resets (polarity). Adds the set "reset".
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

EC_PY = os.path.join(WORKSPACE, "smt_ec", ".venv", "bin", "python")
MANIFEST = os.path.join(WORKSPACE, "runs", "freeze", "manifest.jsonl")


def freeze_reset(design: str) -> str:
    found = None
    for line in open(MANIFEST):
        r = json.loads(line)
        if r.get("design") == design:
            args = r["args"]
            found = args[args.index("--reset") + 1] if "--reset" in args else ""
    if found is None:
        raise SystemExit(f"{design}: not in the freeze manifest")
    if not found:
        raise SystemExit(f"{design}: the freeze gave Jasper no reset")
    return found


def build(name: str, index: dict) -> str:
    src = index[name]
    if src.get("kind") != "dataset" or src.get("reset"):
        raise SystemExit(f"{name}: not a power-up dataset problem")
    new = name + "Rst"
    reset = freeze_reset(src["design"])
    out = os.path.join(ROOT, "problems", new)
    os.makedirs(out, exist_ok=True)
    for f in ("miter.btor", "miter.info"):
        shutil.copy(os.path.join(ROOT, "problems", name, f), os.path.join(out, f))
    meta = json.load(open(os.path.join(ROOT, "problems", name, "meta.json")))
    meta["reset"] = reset
    with open(os.path.join(out, "meta.json"), "w") as f:
        json.dump(meta, f, indent=1)
    index[new] = {**src, "reset": meta["reset"], "power_up": name}
    d = os.path.join("problems", new)
    cmd = [EC_PY, "build/difftest.py", f"{d}/miter.btor", f"{d}/miter.info", new, "--traces", "10",
           "--cycles", "12", "--meta", f"{d}/meta.json"]
    if src.get("build") == "rebuild_max":
        cmd.append("--amount-fields")
    p = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True)
    if p.returncode != 0:
        shutil.rmtree(out)
        gen = os.path.join(ROOT, "PapercutsLean", "Gen", new + ".lean")
        if os.path.exists(gen):
            os.remove(gen)
        index.pop(new)
        raise SystemExit(f"{new}: difftest failed\n{p.stdout[-2000:]}\n{p.stderr[-2000:]}")
    lines = p.stdout.strip().splitlines()
    return f"{new} (reset `{meta['reset']}`): " + "; ".join(l for l in lines if l.startswith(("reset ", new)))


def main() -> int:
    ipath = os.path.join(ROOT, "problems", "index.json")
    spath = os.path.join(ROOT, "problems", "sets.json")
    index, sets = json.load(open(ipath)), json.load(open(spath))
    for name in sys.argv[1:]:
        print(build(name, index), flush=True)
        if name + "Rst" not in sets.setdefault("reset", []):
            sets["reset"].append(name + "Rst")
        with open(ipath, "w") as f:
            json.dump(index, f, indent=1)
        with open(spath, "w") as f:
            f.write("{\n" + ",\n".join(f" {json.dumps(k)}: {json.dumps(v)}" for k, v in sets.items()) + "\n}\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
