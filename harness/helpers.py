#!/usr/bin/env python3
"""The `helpers` condition: a generated problem with per-design helpers (PapercutsLean/Helpers.lean).

    python3 harness/helpers.py PapercutsLean/Gen/Xtea.lean > /tmp/Problem.lean

The problem's text is kept; it imports PapercutsLean.Helpers instead of Core, and right before
`theorem max_cut_set` gains a generated block (part of the fixed prefix the checker compares):
  - `attribute [miter_unfold]` on the model's definitions (`miter`, `init`, `check`, `rst`, the steps
    and every register's next-value function) and `attribute [miter_count]` on `card` / `cuts` /
    `bits` and `admissible`;
  - for each select the model never reads (it occurs in no definition but the objective and
    `admissible`), a lemma that switching it changes nothing: `unread_<select>`, stated for the
    problem's validity (`Valid`, or `ValidR rst` for a from-reset problem).
"""
from __future__ import annotations

import re
import sys

DEF_RE = re.compile(r"^def (\S+)", re.M)
SEL_BLOCK = re.compile(r"^structure Sel where\n(.*?)\n(?:deriving|\n)", re.M | re.S)
FIELD_RE = re.compile(r"^  (\w+) : BitVec (\d+)$", re.M)
COUNT_DEFS = ("card", "cuts", "bits", "admissible")
STMT = "theorem max_cut_set"


def variant(gen: str) -> str:
    if "import PapercutsLean.Core\n" not in gen or gen.count(STMT) != 1:
        raise SystemExit("not a generated problem")
    defs = DEF_RE.findall(gen)
    unfold = [d for d in defs if d not in COUNT_DEFS]
    count = [d for d in defs if d in COUNT_DEFS]
    block = SEL_BLOCK.search(gen)
    if not block:
        raise SystemExit("no `structure Sel` block")
    fields = FIELD_RE.findall(block.group(1))
    # the model's text without the objective and admissible (single-line definitions)
    model = "\n".join(l for l in gen.splitlines() if not l.startswith(tuple(f"def {d} " for d in COUNT_DEFS)))
    unread = [(f, w) for f, w in fields if not re.search(rf"\bS\.{f}\b", model)]
    from_reset = re.search(r"^def rst ", gen, re.M) is not None
    valid = "miter.ValidR rst" if from_reset else "miter.Valid"
    congr = "Miter.validR_congr miter rst" if from_reset else "Miter.valid_congr miter"
    out = ["/-! Helpers (generated; harness/helpers.py). `simp only [miter_unfold]` unfolds the model,",
           "`simp only [miter_count]` the objective and `admissible`. -/",
           "attribute [miter_unfold] " + " ".join(unfold),
           "attribute [miter_count] " + " ".join(count), ""]
    for f, w in unread:
        out += [f"/-- `{f}` is read nowhere in the model: switching it changes nothing. -/",
                f"theorem unread_{f} (S : Sel) (v : BitVec {w}) :",
                f"    {valid} {{ S with {f} := v }} ↔ {valid} S :=",
                f"  {congr} rfl rfl", ""]
    text = gen.replace("import PapercutsLean.Core\n", "import PapercutsLean.Helpers\n", 1)
    i = text.index(STMT)
    return text[:i] + "\n".join(out) + "\n" + text[i:]


def unread_count(text: str) -> int:
    return len(re.findall(r"^theorem unread_", text, re.M))


if __name__ == "__main__":
    sys.stdout.write(variant(open(sys.argv[1]).read()))
