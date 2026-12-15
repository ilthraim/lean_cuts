#!/usr/bin/env python
"""Bit-shrink widths for a papercuts enumeration run: {module: {cut index: dim width}}.

    $PAPERCUTS_WORKSPACE/papercuts/.venv/bin/python build/shrink_widths.py work/_rebuild/<design>/outputs

Rebuilds each module's Papercutter from outputs/concrete_sources (the elaborated text the run cut)
and requires its cut list to equal the manifest's (type, line) per index; a mismatch is an error.
"""
import json
import os
import sys

from pyslang.syntax import SyntaxTree

from papercuts import chipper
from papercuts.__main__ import build_compilation_from, child_port_directions
from papercuts.pypercuts import Papercutter


def widths(outputs: str) -> dict:
    raw = json.load(open(os.path.join(outputs, "mux_manifest.json")))
    trees = {n: SyntaxTree.fromText(open(os.path.join(outputs, "concrete_sources", f"{n}.sv")).read())
             for n in raw["modules"]}
    # the same port-direction map papercuts gives the cutter (a hard error if it cannot be read)
    dirs = chipper.definition_port_directions(build_compilation_from(list(trees.values())))
    out = {}
    for n, m in raw["modules"].items():
        pc = Papercutter(trees[n], shrink_with_intermediate=True, port_directions=child_port_directions(trees[n], dirs))
        infos = list(pc.cut_info())
        want = [(c["type"], c["line"]) for c in sorted(m["cuts"], key=lambda c: c["index"])]
        got = [(t, l) for t, l in infos]
        if got != want:
            raise SystemExit(f"{n}: cutter enumerates {len(got)} cuts, manifest {len(want)}; first difference "
                             f"{next(((i, a, b) for i, (a, b) in enumerate(zip(got, want)) if a != b), None)}")
        ws = list(pc.cut_shrink_widths())
        out[n] = {i: w for i, w in enumerate(ws) if w}
    return out


if __name__ == "__main__":
    print(json.dumps(widths(sys.argv[1]), indent=1))
