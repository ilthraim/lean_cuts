#!/usr/bin/env python
"""Build the sequential BTOR2 miter for a dataset design and the metadata btor2lean needs.

Run with papercuts' venv (it has pyosys), from the Lean project root:
    $PAPERCUTS_WORKSPACE/papercuts/.venv/bin/python build/real_miter.py opencores__watchdog [more designs...]
    $PAPERCUTS_WORKSPACE/papercuts/.venv/bin/python build/real_miter.py opencores__video_systems_qnr --rebuilt work/_rebuild

With --rebuilt DIR the muxed design comes from DIR/<design>/outputs (an enumeration-only `papercuts -m`
run with current papercuts) instead of the dataset archive, and the miter goes to real/<design>@rebuilt.

For each design: pulls the golden and muxed sources and the mux manifest of the run the class
project used (runs/smt_class common.usable_designs) out of runs/cegis_comb_dataset/designs.tar.zst,
builds the miter with papercuts.cegis.selection.prepare_miter (same front end, X pairing and
held-off selects as the CEGIS runs), and writes real/<design>/{<top>_miter.btor,.info,meta.json}.
"""
from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
from workspace import WORKSPACE as REPO  # noqa: E402
sys.path.insert(0, os.path.join(REPO, "runs", "smt_class"))
import common  # noqa: E402
from papercuts.cegis.selection import prepare_miter  # noqa: E402
from papercuts.manifest import Manifest  # noqa: E402

ARCHIVE = os.path.join(REPO, "runs", "cegis_comb_dataset", "designs.tar.zst")


def extract(design: str, attempt: int, dest: str) -> str:
    base = f"designs/{design}/attempt{attempt}/outputs"
    out = os.path.join(dest, base)
    os.makedirs(dest, exist_ok=True)
    if not os.path.exists(os.path.join(out, "mux_manifest.json")):
        subprocess.run(["tar", "--zstd", "-xf", ARCHIVE, "-C", dest, "--wildcards",
                        f"{base}/mux_manifest.json", f"{base}/concrete_sources/*", f"{base}/muxed_sources/*"],
                       check=True)
    return os.path.join(out, "mux_manifest.json")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("designs", nargs="+")
    ap.add_argument("--rebuilt", help="directory of enumeration-only papercuts runs, one per design")
    a = ap.parse_args()
    by_name = {d["design"]: d for d in common.usable_designs()}
    for design in a.designs:
        d = by_name.get(design)
        if d is None:
            print(f"{design}: not a usable design", file=sys.stderr)
            return 1
        if a.rebuilt:
            wd = os.path.join(ROOT, "work", design + "@" + os.path.basename(os.path.normpath(a.rebuilt)).lstrip("_"))
            man_path = os.path.abspath(os.path.join(a.rebuilt, design, "outputs", "mux_manifest.json"))
        else:
            wd = os.path.join(ROOT, "work", design)
            man_path = extract(design, d["attempt"], os.path.join(ROOT, "work", "_src"))
        os.makedirs(wd, exist_ok=True)
        man = Manifest.load(man_path)
        prep, btor = prepare_miter(man, wd, d["noops"], slang_args=tuple(d["slang_args"]))
        raw = json.load(open(man_path))
        amount = {(mod, c["index"]): c["amount"] for mod, mm in raw["modules"].items() for c in mm["cuts"]
                  if "amount" in c}
        wpath = os.path.join(os.path.dirname(man_path), "shrink_widths.json")
        swidth = json.load(open(wpath)) if os.path.exists(wpath) else {}
        cuts, shrink = {}, {}
        for c in man.cuts:
            if c.port:
                cuts[c.port] = f"{c.module} cut {c.index}: {c.type}, line {c.line}"
                if (c.module, c.index) in amount:
                    k = amount[(c.module, c.index)]
                    cuts[c.port] += f", removes {k} bit{'s' if k > 1 else ''}"
                    shrink[c.port] = {"amount": k, "width": swidth.get(c.module, {}).get(str(c.index))}
        meta = {"design": design, "btor": prep.btor, "info": prep.info,
                "pin_zero": prep.inert, "exclusive": prep.exclusive,
                "selects": prep.loop_args["selects"], "cuts": cuts, "shrink": shrink,
                "control_net": [c.id for c in prep.control_net],
                "registers_dropped": prep.registers_dropped,
                "nodes": len(btor.order), "states": len(btor.states), "inputs": len(btor.inputs),
                "cegis_comb": {"searched": d["searched"], "in_set": d["prior_in_set"]}}
        with open(os.path.join(wd, "meta.json"), "w") as f:
            json.dump(meta, f, indent=1)
        print(f"{design}: {len(meta['selects'])} selects ({len(prep.inert)} held off), "
              f"{meta['states']} registers, {meta['nodes']} nodes")
    return 0


if __name__ == "__main__":
    sys.exit(main())
