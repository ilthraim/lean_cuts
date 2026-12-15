#!/usr/bin/env python3
"""How much of each accepted proof is validity and how much is maximality, by lines.

    python3 analysis/proof_split.py results/eval-small results/eval-large ...

For each accepted run, the agent's lines are the lines of solution.lean that are not in the generated
problem (PapercutsLean/Gen/<Name>.lean), matched with difflib. They are grouped into declarations,
each starting at a top-level `theorem`/`lemma`/`def`/... line. Two roots:
  validity    the declaration whose statement is `... Valid witness` / `... ValidR rst witness`
  maximality  the declaration whose statement is `... IsMax* ... witness`
(When the maximality proof proves validity inline, the validity root is its call to
`valid_of_inv` / `validR_of_inv`.) A declaration belongs to the validity side if the validity root reaches it through references by
name (so helpers shared by both sides count as validity), to the maximality side if only the
maximality root reaches it, and is unused otherwise. Lines are non-blank and not comments.
`max_cut_set`, which the problem already states, is left out.
"""
from __future__ import annotations

import difflib
import json
import os
import re
import statistics
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HEAD = re.compile(r"^(?:@\[[^\]]*\]\s*)*(?:private |protected |noncomputable |nonrec |partial |unsafe )*"
                  r"(theorem|lemma|def|abbrev|instance|structure|inductive|example)\s+([^\s:(\[{]*)")
VALID = re.compile(r"\.ValidR?\b[^:=]*\bwitness\b|\bValidR?\s+(?:\w+\s+)*witness\b")
ISMAX = re.compile(r"\bIsMax\w*\b")


def code_lines(lines: list[str]) -> int:
    n, block = 0, 0
    for ln in lines:
        s = ln.strip()
        if block:
            block += s.count("/-") - s.count("-/")
            continue
        if s.startswith("/-"):
            block = s.count("/-") - s.count("-/")
            continue
        if s and not s.startswith("--"):
            n += 1
    return n


def split(name: str, solution: str) -> dict:
    gen = open(os.path.join(ROOT, "PapercutsLean", "Gen", f"{name}.lean")).read().split("\n")
    sol = open(solution).read().split("\n")
    added = [False] * len(sol)
    for tag, _, _, j1, j2 in difflib.SequenceMatcher(None, gen, sol, autojunk=False).get_opcodes():
        if tag in ("replace", "insert"):
            for j in range(j1, j2):
                added[j] = True
    # declarations in the solution, by their header line
    decls, cur = [], None
    for j, ln in enumerate(sol):
        m = HEAD.match(ln)
        if m:
            cur = {"name": m.group(2).split(".")[-1], "start": j, "lines": []}
            decls.append(cur)
        if cur is not None:
            cur["lines"].append(j)
    mine = [d for d in decls if any(added[j] for j in d["lines"]) and d["name"] != "max_cut_set"]
    for d in mine:
        d["text"] = "\n".join(sol[j] for j in d["lines"])
        d["stmt"] = d["text"].split(":=", 1)[0]
        d["size"] = code_lines([sol[j] for j in d["lines"] if added[j]])
    by_name = {d["name"]: d for d in mine if d["name"]}

    def reach(root: dict) -> set[str]:
        seen, todo = set(), [root]
        while todo:
            d = todo.pop()
            if id(d) in seen:
                continue
            seen.add(id(d))
            for tok in set(re.findall(r"[A-Za-z_][\w']*", d["text"])):
                if tok in by_name and tok != d["name"]:
                    todo.append(by_name[tok])
        return seen

    vroot = next((d for d in mine if d["name"] == "witness_valid"), None) or \
        next((d for d in mine if VALID.search(d["stmt"]) and not ISMAX.search(d["stmt"])), None)
    mroot = next((d for d in mine if d["name"] == "witness_max"), None) or \
        next((d for d in mine if ISMAX.search(d["stmt"])), None)
    if vroot is None:
        # validity proven inline in the maximality proof: the root is the call to the invariant lemma
        calls = [ln for d in mine for ln in d["text"].split("\n") if re.search(r"\bvalidR?_of_inv\b", ln)]
        if calls:
            vroot = {"name": "", "text": "\n".join(calls), "size": 0}
    if vroot is None or mroot is None:
        raise SystemExit(f"{solution}: no {'validity' if vroot is None else 'maximality'} root")
    v, m = reach(vroot), reach(mroot)
    out = {"validity": 0, "maximality": 0, "unused": 0}
    for d in mine:
        side = "validity" if id(d) in v else "maximality" if id(d) in m else "unused"
        out[side] += d["size"]
    return out


def main() -> int:
    rows = []
    for tagdir in sys.argv[1:]:
        for name in sorted(os.listdir(tagdir)):
            rj = os.path.join(tagdir, name, "run.json")
            if not os.path.exists(rj) or not json.load(open(rj)).get("accepted"):
                continue
            r = split(name, os.path.join(tagdir, name, "solution.lean"))
            r.update(run=f"{os.path.basename(tagdir.rstrip('/'))}/{name}")
            rows.append(r)
            tot = r["validity"] + r["maximality"]
            print(f"{r['run']:42} validity {r['validity']:5}  maximality {r['maximality']:5}  "
                  f"unused {r['unused']:4}  maximality share {r['maximality'] / tot:6.1%}")
    V = sum(r["validity"] for r in rows)
    M = sum(r["maximality"] for r in rows)
    shares = [r["maximality"] / (r["validity"] + r["maximality"]) for r in rows]
    print(f"\n{len(rows)} accepted proofs: validity {V} lines, maximality {M} lines, "
          f"maximality {M / (V + M):.1%} of all; median share {statistics.median(shares):.1%}; "
          f"maximality larger in {sum(s > 0.5 for s in shares)} of {len(rows)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
