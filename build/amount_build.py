#!/usr/bin/env python
"""Re-mux a dataset design with multi-bit bit-shrink amounts (enumeration only, no Jasper).

    $PAPERCUTS_WORKSPACE/papercuts/.venv/bin/python build/amount_build.py opencores__video_systems_qnr --mode fv
    $PAPERCUTS_WORKSPACE/papercuts/.venv/bin/python build/amount_build.py opencores__video_systems_qnr --mode max

Runs current papercuts with `-m --mux-cuts`, choosing every cut, into real/rebuild_<mode>/<design>:
  fv   each bit-shrink removes the amount the paper-freeze FV run proved for the same
       (module, type, line) (runs/freeze/verify/<design>/replay/outputs/papercuts.results.jsonl);
       a cut FV did not prove keeps 1 bit;
  max  each bit-shrink removes width - 1 bits (every bit but one). btor2lean --amount-fields turns
       such a select into an amount 0..width-1, which needs the mux at its widest.
  rand each bit-shrink removes a random amount in 1..width-1 (--seed): a build for difftest.py's
       cross-check of the amount-field model at amounts between 0 and the widest.
The flags are the dataset run's (results/verification/cegis_comb_dataset), minus -e/--method, with
--no-const-priority as under cegis-comb. Cut numbering is checked against an unrestricted mux of the
same source (build/shrink_widths.py does the check).
"""
from __future__ import annotations

import argparse
import json
import random
import os
import shlex
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
from workspace import WORKSPACE as REPO  # noqa: E402
sys.path.insert(0, HERE)
from shrink_widths import widths  # noqa: E402

PY = os.path.join(REPO, "papercuts", ".venv", "bin", "python")
DATASET = os.path.join(REPO, "results", "verification", "cegis_comb_dataset", "results.jsonl")
FREEZE = os.path.join(REPO, "runs", "freeze", "verify")


def dataset_cmd(design: str) -> list[str]:
    cmd = None
    for line in open(DATASET):
        r = json.loads(line)
        if r.get("design") == design and r.get("cmd"):
            cmd = r["cmd"]
    if cmd is None:
        raise SystemExit(f"{design}: no dataset command in {DATASET}")
    args = shlex.split(cmd)
    args = args[args.index("papercuts") + 1:]
    out, skip = [], False
    for x in args:
        if skip:
            skip = False
            continue
        if x == "-e":
            continue
        if x == "--method":
            skip = True
            continue
        out.append(x)
    return out


def fv_amounts(design: str) -> dict[tuple[str, str, int], int]:
    path = os.path.join(FREEZE, design, "replay", "outputs", "papercuts.results.jsonl")
    amt = {}
    for line in open(path):
        r = json.loads(line)
        if r["phase"] == "cuts" and r["type"] == "bitshrink" and r["valid"]:
            amt[(r["module"], r["type"], r["line"])] = int(r.get("shrink_amount") or 1)
    return amt


def run_mux(design: str, wd: str, spec: dict | None) -> str:
    os.makedirs(wd, exist_ok=True)
    cmd = [PY, "-m", "papercuts"] + dataset_cmd(design) + ["-m", "--no-const-priority"]
    if spec is not None:
        with open(os.path.join(wd, "mux_cuts.json"), "w") as f:
            json.dump(spec, f, indent=1)
        cmd += ["--mux-cuts", "mux_cuts.json"]
    with open(os.path.join(wd, "run.log"), "w") as log:
        subprocess.run(cmd, cwd=wd, stdout=log, stderr=subprocess.STDOUT, check=True)
    return os.path.join(wd, "outputs")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("design")
    ap.add_argument("--mode", choices=["fv", "max", "rand"], required=True)
    ap.add_argument("--seed", type=int, default=1)
    a = ap.parse_args()
    rng = random.Random(a.seed)
    # the unrestricted mux: cut numbering and widths
    base = run_mux(a.design, os.path.join(ROOT, "work", "rebuild_all", a.design), None)
    w = widths(base)
    man = json.load(open(os.path.join(base, "mux_manifest.json")))
    fv = fv_amounts(a.design) if a.mode == "fv" else {}
    spec, used = {}, set()
    for mod, m in man["modules"].items():
        cuts = sorted(c["index"] for c in m["cuts"])
        amounts = {}
        for c in m["cuts"]:
            if c["type"] != "bitshrink" or not c["inserted"]:
                continue
            top = w[mod][c["index"]] - 1
            k = (fv.get((mod, c["type"], c["line"]), 1) if a.mode == "fv"
                 else top if a.mode == "max" else rng.randint(1, top))
            if a.mode == "fv" and (mod, c["type"], c["line"]) in fv:
                used.add((mod, c["type"], c["line"]))
            if k > 1:
                amounts[str(c["index"])] = k
        spec[mod] = {"cuts": cuts, "amounts": amounts}
    if a.mode == "fv":
        missing = sorted(set(fv) - used)
        if missing:
            print(f"FV-proven bit-shrinks with no muxed cut here (inert or renumbered): {missing}")
    out = run_mux(a.design, os.path.join(ROOT, "work", f"rebuild_{a.mode}", a.design), spec)
    widths_path = os.path.join(out, "shrink_widths.json")
    with open(widths_path, "w") as f:
        json.dump(w, f, indent=1)
    print(f"{a.design}: muxed with {a.mode} amounts -> {out}")
    print(json.dumps({m: s["amounts"] for m, s in spec.items()}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
