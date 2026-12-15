#!/usr/bin/env python3
"""Source bundles for the `source` condition: the RTL a dataset problem was made from.

    PAPERCUTS_WORKSPACE=... python3 build/source_bundles.py Xtea Sasc ...

For each power-up dataset problem <Name> (from-reset <Name>Rst problems share it), writes
problems/<Name>/src/:
  golden/<module>.sv        papercuts' concrete (elaborated, per-instance) source of each module;
                            the line numbers in the Lean cut descriptions refer to these files
  muxed/<module>_muxed.sv   the same modules with every cut behind a select (`pc_sel<k>`)
  selects.json              Lean select -> {module, muxed select, type, line, golden, muxed}
from the CEGIS dataset attempt the problem's miter was built from (runs/cegis_comb_dataset,
as build/real_miter.py). Checks that every select's module files exist, that the muxed file
declares the select, and that the golden file has the line.
"""
from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
from workspace import WORKSPACE  # noqa: E402

sys.path.insert(0, os.path.join(WORKSPACE, "runs", "smt_class"))
import common  # noqa: E402

ARCHIVE = os.path.join(WORKSPACE, "runs", "cegis_comb_dataset", "designs.tar.zst")
CUT_RE = re.compile(r"^(\S+) cut (\d+): (.+), line (\d+)")


def bundle(name: str, index: dict, usable: dict) -> str:
    src = index[name]
    if src.get("kind") != "dataset" or src.get("build") or src.get("reset"):
        raise SystemExit(f"{name}: not a power-up 1-bit dataset problem")
    design = src["design"]
    att = usable[design]["attempt"]
    base = f"designs/{design}/attempt{att}/outputs"
    tmp = tempfile.mkdtemp()
    try:
        subprocess.run(["tar", "--zstd", "-xf", ARCHIVE, "-C", tmp, "--wildcards",
                        f"{base}/concrete_sources/*", f"{base}/muxed_sources/*"], check=True)
        out = os.path.join(ROOT, "problems", name, "src")
        if os.path.exists(out):
            shutil.rmtree(out)
        shutil.copytree(os.path.join(tmp, base, "concrete_sources"), os.path.join(out, "golden"))
        shutil.copytree(os.path.join(tmp, base, "muxed_sources"), os.path.join(out, "muxed"))
    finally:
        shutil.rmtree(tmp)
    meta = json.load(open(os.path.join(ROOT, "problems", name, "meta.json")))
    sels = {}
    for sel in meta["selects"]:
        mt = CUT_RE.match(meta["cuts"][sel])
        if not mt:
            raise SystemExit(f"{name}: cut description of {sel} not understood: {meta['cuts'][sel]!r}")
        mod, k, typ, line = mt.group(1), int(mt.group(2)), mt.group(3), int(mt.group(4))
        golden, muxed = f"golden/{mod}.sv", f"muxed/{mod}_muxed.sv"
        for f in (golden, muxed):
            if not os.path.exists(os.path.join(out, f)):
                raise SystemExit(f"{name}: {sel}: no {f}")
        if not re.search(rf"\bpc_sel{k}\b", open(os.path.join(out, muxed)).read()):
            raise SystemExit(f"{name}: {sel}: pc_sel{k} not in {muxed}")
        if len(open(os.path.join(out, golden)).read().splitlines()) < line:
            raise SystemExit(f"{name}: {sel}: {golden} has no line {line}")
        sels[sel] = {"module": mod, "muxed_select": f"pc_sel{k}", "type": typ, "line": line,
                     "golden": golden, "muxed": muxed}
    with open(os.path.join(out, "selects.json"), "w") as f:
        json.dump(sels, f, indent=1)
    size = sum(os.path.getsize(os.path.join(dp, fn)) for dp, _, fs in os.walk(out) for fn in fs)
    return f"{name}: {len(sels)} selects mapped, {size // 1024} KiB"


def main() -> int:
    index = json.load(open(os.path.join(ROOT, "problems", "index.json")))
    usable = {d["design"]: d for d in common.usable_designs()}
    for name in sys.argv[1:]:
        print(bundle(name, index, usable), flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
