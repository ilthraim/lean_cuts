#!/usr/bin/env python3
"""Check that this machine can run the harness, without calling the model.

    python3 harness/doctor.py

Checks: Python, git, elan/lake/lean at the version in lean-toolchain, `lake build` of the
repository, uvx and the pinned lean-lsp-mcp, the claude CLI, which authentication-related
environment variables are set (names only; values are never printed or saved), and the proof
checker itself on a known-good and a known-bad solution (harness/selftest).
"""
from __future__ import annotations

import os
import shutil
import tempfile
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
from agent_run import LEAN_LSP_MCP, claude_cmd, tool_env  # noqa: E402
from check_proof import check
from helpers import variant as helpers_variant  # noqa: E402
from scrub import claude_version, leak_check  # noqa: E402

AUTH_VARS = ["ANTHROPIC_API_KEY", "ANTHROPIC_AUTH_TOKEN", "ANTHROPIC_BASE_URL", "CLAUDE_CODE_USE_BEDROCK",
             "CLAUDE_CODE_USE_VERTEX", "CLAUDE_CODE_USE_FOUNDRY"]


def run(cmd: list[str], env: dict, cwd: str = ROOT, timeout: int = 900) -> tuple[int, str]:
    try:
        r = subprocess.run(cmd, cwd=cwd, env=env, capture_output=True, text=True, timeout=timeout)
        return r.returncode, (r.stdout + r.stderr).strip()
    except (OSError, subprocess.TimeoutExpired) as e:
        return 1, str(e)


#: the flags the harness passes. Probed without any API call: a flag that takes a value, given none,
#: fails at once with "argument missing" if the CLI knows it and "unknown option" if not; a flag with
#: no value, given with -p and an empty prompt, fails with "Input must be provided" or "unknown option".
#: (--help may describe a wrapper rather than the CLI, and --version ignores unknown flags.)
VALUE_FLAGS = ["--effort", "--model", "--output-format", "--mcp-config", "--allowedTools", "--disallowedTools",
               "--permission-mode", "--max-budget-usd"]
BOOL_FLAGS = ["--strict-mcp-config", "--no-session-persistence", "--verbose"]


def probe_flag(flag: str, env: dict) -> str:
    args = [flag] if flag in VALUE_FLAGS else ["-p", flag]
    try:
        r = subprocess.run(claude_cmd() + args, cwd=ROOT, env=env, capture_output=True, text=True, timeout=60,
                           stdin=subprocess.DEVNULL)
    except (OSError, subprocess.TimeoutExpired) as e:
        return f"could not run the CLI ({e})"
    out = r.stdout + r.stderr
    if "unknown option" in out:
        return "unknown option"
    if "argument missing" in out or "Input must be provided" in out:
        return "accepted"
    lines = [l for l in out.splitlines() if l.strip()]
    return "unexpected reply: " + (lines[-1][:120] if lines else f"no output, exit {r.returncode}")


def main() -> int:
    env = tool_env()
    ok = True

    def report(cond: bool, what: str, detail: str = "") -> None:
        nonlocal ok
        ok &= cond
        print(("ok    " if cond else "FAIL  ") + what + (f": {detail}" if detail else ""))

    report(sys.version_info >= (3, 9), "python >= 3.9", sys.version.split()[0])
    report(shutil.which("git") is not None, "git on PATH")
    want = open(os.path.join(ROOT, "lean-toolchain")).read().strip()
    rc, out = run(["lean", "--version"], env)
    report(rc == 0 and want.split(":v")[-1] in out, f"lean matches {want}", out.splitlines()[0] if out else "")
    rc, out = run(["lake", "build"], env)
    report(rc == 0, "lake build", out.splitlines()[-1] if out else "")
    report(shutil.which("uvx", path=env["PATH"]) is not None, "uvx on PATH")
    rc, out = run(["uvx", LEAN_LSP_MCP, "--version"], env, timeout=300)
    report(rc == 0, LEAN_LSP_MCP, out.splitlines()[-1] if out else "")
    rc, out = run(claude_cmd() + ["--version"], env)
    report(rc == 0 and claude_version(out) != "unrecognized", "claude CLI (" + " ".join(claude_cmd()) + ")",
           claude_version(out))
    for flag in VALUE_FLAGS + BOOL_FLAGS:
        verdict = probe_flag(flag, env)
        if flag == "--effort" and verdict != "accepted":
            print(f"warn  claude CLI {flag}: {verdict}; update the CLI, or run the harness with --effort default")
        else:
            report(verdict == "accepted", f"claude CLI accepts {flag}", "" if verdict == "accepted" else verdict)
    set_vars = [v for v in AUTH_VARS if os.environ.get(v)]
    print(f"info  auth-related variables set (names only): {set_vars or 'none'}")
    if not set_vars:
        print("      With config isolation (the default) Claude Code sees no stored login; set the")
        print("      variables your account needs, or pass --no-isolate-config to the harness.")
    gen = os.path.join(ROOT, "PapercutsLean", "Gen", "Fht.lean")
    good = check(gen, os.path.join(HERE, "selftest", "Fht.good.lean"))
    report(good["ok"] and good.get("objective") == {"card": 4}, "checker accepts the known-good Fht proof",
           str(good.get("reason") or good.get("witness")))
    bad = check(gen, os.path.join(HERE, "selftest", "Fht.bad.lean"))
    report(not bad["ok"], "checker rejects the known-bad Fht proof", str(bad.get("reason")))
    rgood = check(os.path.join(ROOT, "PapercutsLean", "Gen", "Diffeq2Rst.lean"),
                  os.path.join(HERE, "selftest", "Diffeq2Rst.good.lean"))
    report(rgood["ok"] and rgood.get("objective") == {"card": 1} and rgood.get("witness") == {"pc_sel4": 1},
           "checker accepts the known-good from-reset Diffeq2Rst proof",
           str(rgood.get("reason") or rgood.get("witness")))
    with tempfile.TemporaryDirectory() as td:
        hprob = os.path.join(td, "problem.lean")
        with open(hprob, "w") as f:
            f.write(helpers_variant(open(os.path.join(ROOT, "PapercutsLean", "Gen", "Diffeq2Rst.lean")).read()))
        hgood = check(hprob, os.path.join(HERE, "selftest", "Diffeq2Rst.helpers.good.lean"))
    report(hgood["ok"] and hgood.get("witness") == {"pc_sel4": 1},
           "checker accepts the known-good Diffeq2Rst proof in the helpers condition",
           str(hgood.get("reason") or hgood.get("witness")))
    rc, out = run(["lake", "build", "PapercutsLean.Gen.Diffeq2Rst"], env)
    if rc == 0:
        rc, out = run(["lake", "env", "lean", os.path.join(HERE, "selftest", "ResetSemantics.lean")], env)
    report(rc == 0 and "error" not in out, "from-reset semantics self-test (Diffeq2 bit-shrink: valid after reset, "
           "not from power-up)", out.strip().splitlines()[-1] if out.strip() else "")
    leaks = leak_check(os.path.join(ROOT, "results"))
    report(not leaks, "results/ has no machine or account details (harness/scrub.py)",
           "; ".join(f"{f}: {', '.join(h)}" for f, h in sorted(leaks.items())[:5]))
    print("DOCTOR PASSED" if ok else "DOCTOR FAILED")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
