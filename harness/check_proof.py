#!/usr/bin/env python3
"""Accept or reject an agent's proof of a generated max_cut_set theorem.

    python3 harness/check_proof.py PapercutsLean/Gen/Seq.lean /path/to/solution.lean [--json out.json]

The solution is accepted only if
  1. it starts with the generated file's text up to `theorem max_cut_set`, byte for byte;
  2. the theorem statement line is unchanged up to its `:=` (tactic or term proof) and appears once, and the file ends with the
     generated `end Papercuts.Gen.<Name>`; helper declarations may sit between 1 and the theorem;
  3. nothing the agent wrote uses an escape hatch (sorry, admit, native_decide, axiom, unsafe,
     extern/implemented_by, macros or syntax, attributes, instances, imports, #-commands,
     or set_option other than maxHeartbeats (at most 4000000, never 0) / maxRecDepth);
  4. Lean compiles it with no error and no `sorry` warning, run from this project; and
  5. the agent's text defines `def witness : Sel` and `theorem witness_max`, and `witness_max`
     proves the statement's body for `witness` (the assignment proved maximal); the checker
     evaluates `witness` and the objective on it and reports both;
  6. `#print axioms` (for `max_cut_set` and `witness_max`) lists nothing beyond propext,
     Classical.choice and Quot.sound, plus the auxiliary axioms `bv_decide` adds for each SAT call
     it settles natively (`<thm>._native.bv_decide.ax_*`: trust in Lean's compiled LRAT checker).
     Those are counted and reported; `--kernel-only` rejects them.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STMT_RE = re.compile(r"^theorem max_cut_set\b.*$", re.M)
FORBIDDEN = re.compile(
    r"\b(sorry|admit|native_decide|axiom|axioms|unsafe|implemented_by|extern|opaque|macro|macro_rules|"
    r"syntax|elab|elab_rules|notation|infix|infixl|infixr|prefix|postfix|attribute|instance|import|"
    r"ofReduceBool|ofReduceNat|reduceBool|reduceNat|debug|skipKernelTC|Lean\.Elab|Lean\.Meta)\b"
    r"|^\s*#\w+|@\[", re.M)
SET_OPTION = re.compile(r"\bset_option\s+(\S+)")
ALLOWED_OPTIONS = {"maxHeartbeats", "maxRecDepth"}
HEARTBEATS = re.compile(r"\bset_option\s+maxHeartbeats\s+(\S+)")
#: 20x Lean's default (200000); 0 (unlimited) is refused so a runaway tactic fails instead of hanging
MAX_HEARTBEATS = 4_000_000
STD_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
WITNESS_DEF = re.compile(r"^def witness\s*:\s*Sel\b", re.M)
WITNESS_THM = re.compile(r"^theorem witness_max\b", re.M)
BODY_RE = re.compile(r"^theorem max_cut_set\s*:\s*∃ sel, (.*\bsel) := by$")
FIELD_RE = re.compile(r"(\w+) := (0x[0-9a-fA-F]+|\d+)#(\d+)")
MARK = "@@CHECK_PROOF@@"


BV_NATIVE = re.compile(r"\._native\.bv_decide\.ax_[\d_]+$")


def check(gen_path: str, sol_path: str, kernel_only: bool = False) -> dict:
    gen = open(gen_path).read()
    sol = open(sol_path).read()
    mt = STMT_RE.search(gen)
    if not mt:
        return {"ok": False, "reason": "generated file has no max_cut_set theorem"}
    prefix, stmt = gen[:mt.start()], mt.group(0)
    end_line = gen.rstrip().splitlines()[-1]
    ns = end_line.split()[-1]
    if not sol.startswith(prefix):
        # find the first differing line for the report
        a, b = prefix.splitlines(), sol.splitlines()
        k = next((i for i, (x, y) in enumerate(zip(a, b)) if x != y), min(len(a), len(b)))
        return {"ok": False, "reason": f"generated text changed at line {k + 1}"}
    rest = sol[len(prefix):]
    # the statement must be unchanged up to its `:=`; what follows (`by ...` or a term) is the proof
    head = stmt[:stmt.rindex(":=")].rstrip()
    found = STMT_RE.findall(rest)
    if len(found) != 1:
        return {"ok": False, "reason": f"theorem max_cut_set appears {len(found)} times (need exactly 1)"}
    tail = found[0][len(head):] if found[0].startswith(head) else None
    if tail is None or not tail.lstrip().startswith(":="):
        return {"ok": False, "reason": f"theorem statement changed: `{found[0][:200]}`"}
    if rest.rstrip().splitlines()[-1] != end_line:
        return {"ok": False, "reason": f"file does not end with `{end_line}`"}
    written = rest[: rest.rstrip().rfind(end_line)]
    hit = FORBIDDEN.search(written)
    if hit:
        line = written[: hit.start()].count("\n") + prefix.count("\n") + 1
        return {"ok": False, "reason": f"forbidden token `{hit.group(0)}` at line {line}"}
    for opt in SET_OPTION.findall(written):
        if opt not in ALLOWED_OPTIONS:
            return {"ok": False, "reason": f"set_option {opt} is not allowed"}
    for val in HEARTBEATS.findall(written):
        if not val.isdigit() or not 0 < int(val) <= MAX_HEARTBEATS:
            return {"ok": False, "reason": f"set_option maxHeartbeats {val}: must be 1..{MAX_HEARTBEATS}"}
    if "end " + ns in written:
        return {"ok": False, "reason": "namespace closed early"}
    if not WITNESS_DEF.search(written) or not WITNESS_THM.search(written):
        return {"ok": False, "reason": "no `def witness : Sel` and `theorem witness_max` before max_cut_set"}
    body = BODY_RE.match(stmt)
    if not body:
        return {"ok": False, "reason": f"unrecognized statement shape: {stmt}"}
    body_w = re.sub(r"\bsel$", "witness", body.group(1))
    objective = "(cuts witness, bits witness)" if "IsMaxLex" in body_w else "card witness"

    tmpd = tempfile.mkdtemp()
    tf = os.path.join(tmpd, "Check.lean")
    base = sol.rstrip() + "\n\n"
    checks = (f"#print axioms {ns}.max_cut_set\n#print axioms {ns}.witness_max\n"
              f"open {ns} in\nexample : {body_w} := witness_max\n"
              f'#eval IO.println "{MARK}"\nopen {ns} in\n#eval witness\n'
              f'#eval IO.println "{MARK}"\nopen {ns} in\n#eval {objective}\n')
    first_check_line = base.count("\n") + 1
    with open(tf, "w") as f:
        f.write(base + checks)
    # build every PapercutsLean module the solution imports (Helpers is not a default target, so a
    # fresh checkout has no Helpers.olean and every --helpers proof would fail as "does not compile")
    mods = sorted(set(re.findall(r"^import\s+(PapercutsLean\.\S+)", sol, re.M)))
    if mods:
        b = subprocess.run(["lake", "build", *mods], cwd=ROOT, capture_output=True, text=True)
        if b.returncode:
            raise RuntimeError(f"lake build {' '.join(mods)} failed:\n{(b.stdout + b.stderr)[-2000:]}")
    r = subprocess.run(["lake", "env", "lean", tf], cwd=ROOT, capture_output=True, text=True)
    shutil.rmtree(tmpd, ignore_errors=True)
    out = r.stdout + r.stderr
    errors = [l for l in out.splitlines() if ": error" in l]
    late = [l for l in errors if (m := re.search(r":(\d+):\d+: error", l)) and int(m.group(1)) >= first_check_line]
    if late:
        return {"ok": False, "reason": "witness_max does not prove the objective for witness", "lean": out[-3000:]}
    if r.returncode or errors:
        return {"ok": False, "reason": "does not compile", "lean": out[-3000:]}
    if "declaration uses `sorry`" in out or "declaration uses 'sorry'" in out:
        return {"ok": False, "reason": "uses sorry", "lean": out[-3000:]}
    axs = re.findall(r"depends on axioms: \[([^\]]*)\]", out)
    used = set(x.strip() for a in axs for x in a.split(","))
    if len(axs) + out.count("does not depend on any axioms") != 2:
        return {"ok": False, "reason": "missing #print axioms output", "lean": out[-3000:]}
    parts = out.split(MARK)
    if len(parts) != 3:
        return {"ok": False, "reason": "missing witness evaluation output", "lean": out[-3000:]}
    witness = {f: int(v, 0) for f, v, _ in FIELD_RE.findall(parts[1])}
    obj = [int(x) for x in re.findall(r"\d+", parts[2].strip().splitlines()[0])]
    objective = {"cuts": obj[0], "bits": obj[1]} if len(obj) == 2 else {"card": obj[0]}
    native = {x for x in used if BV_NATIVE.search(x)}
    other = used - STD_AXIOMS - native
    if other:
        return {"ok": False, "reason": f"non-standard axioms {sorted(other)}"}
    if native and kernel_only:
        return {"ok": False, "reason": f"{len(native)} native bv_decide axioms (--kernel-only)"}
    return {"ok": True, "axioms": sorted(used - native), "bv_decide_native": len(native),
            "proof_lines": written.count("\n") + 1, "objective": objective,
            "witness": {f: v for f, v in witness.items() if v}}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("generated")
    ap.add_argument("solution")
    ap.add_argument("--json")
    ap.add_argument("--kernel-only", action="store_true", help="reject bv_decide's native axioms")
    a = ap.parse_args()
    v = check(a.generated, a.solution, a.kernel_only)
    if a.json:
        with open(a.json, "w") as f:
            json.dump(v, f, indent=1)
    print(("ACCEPTED" if v["ok"] else "REJECTED: " + v["reason"]))
    return 0 if v["ok"] else 1


if __name__ == "__main__":
    sys.exit(main())
