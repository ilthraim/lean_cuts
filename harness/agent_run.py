#!/usr/bin/env python3
"""Run one headless Claude Code agent on one problem, check its proof, and keep everything.

    python3 harness/agent_run.py Seq --tag smoke [--model opus] [--effort medium]
                                 [--timeout-s 5400] [--budget-usd 10]

The agent works in a scratch directory outside the repository ($LEAN_CUTS_SCRATCH, default
~/lean_cuts_scratch/<tag>/<Name>), so it cannot see other problems' results and no CLAUDE.md
from the repository reaches it. The scratch directory is a minimal Lake project: Core.lean plus
Problem.lean (a copy of PapercutsLean/Gen/<Name>.lean). The agent gets file tools and the lean-lsp
MCP server only (no shell, no web), a wall-clock limit and a dollar cap (Claude Code's
--max-budget-usd). By default Claude Code runs with an empty config directory, so no user-level
CLAUDE.md, settings, plugins or memory reach the agent; authentication must then come from the
environment (e.g. ANTHROPIC_API_KEY). --no-isolate-config turns this off. Auto-memory is always off
(CLAUDE_CODE_DISABLE_AUTO_MEMORY=1), so a run cannot leave notes for a later run of the same problem.

Afterwards harness/check_proof.py judges the result, and results/<tag>/<Name>/ receives:
  run.json             summary: status, cost, tokens, timings, versions, verdict, witness, objective
  verdict.json         the checker's full output (Lean's messages on a rejection)
  solution.lean        the agent's final Problem.lean
  prompt.md            the prompt it was given
  problem.lean         with --helpers: the problem as given (the generated one plus the helpers block)
Conditions (recorded in run.json): --helpers adds PapercutsLean/Helpers.lean and a per-design helpers
block (harness/helpers.py) and prompt_helpers.md; --source copies the RTL bundle problems/<Name>/src
into the scratch directory and adds prompt_source.md; --persist adds prompt_persist.md, which tells the
agent not to stop early to save money. Without them a run is the plain baseline.
  transcript.jsonl.gz  Claude Code's stream-json events, one per line, scrubbed (harness/scrub.py)
  times.txt.gz         seconds since launch at which each kept transcript line arrived
Raw stdout and stderr stay in the scratch directory (<scratch>/_raw/), never in results/: anything
a wrapper prints, account rate-limit events, machine paths, host and user names, URLs and addresses
are removed or replaced by placeholders, and a leak check runs on the run's results before it ends.
"""
from __future__ import annotations

import argparse
import datetime as dt
import gzip
import hashlib
import json
import os
import platform
import re
import shlex
import shutil
import signal
import subprocess
import sys
import threading
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
from check_proof import check  # noqa: E402
from helpers import variant as helpers_variant  # noqa: E402
from pricing import budget_scale  # noqa: E402
from scrub import Scrubber, claude_version, leak_check  # noqa: E402

LEAN_LSP_MCP = "lean-lsp-mcp==0.33.0"
EFFORTS = ["low", "medium", "high", "xhigh", "max", "default"]
TOOLS = ["Read", "Edit", "Write", "Glob", "Grep", "mcp__lean-lsp"]
DENY = ["Bash", "WebFetch", "WebSearch", "Agent", "Task", "NotebookEdit", "Skill", "CronCreate", "CronDelete",
        "CronList", "RemoteTrigger", "SendMessage", "PushNotification", "ScheduleWakeup", "EnterWorktree",
        "ExitWorktree", "DesignSync", "ListAgents", "TaskStop", "ReportFindings"]
#: stderr or result text meaning the API refused or limited us (not that the agent failed)
API_TROUBLE = re.compile(r"rate.?limit|\b429\b|\b529\b|overloaded|\b401\b|\b403\b|unauthori[sz]ed|forbidden|"
                         r"credit balance|quota|billing|invalid api key|authentication", re.I)


def claude_cmd() -> list[str]:
    """How to start Claude Code: $CLAUDE_CMD (a command line, split like a shell would), else `claude`.

    Set it when the CLI is reached through a wrapper or alias that a subprocess cannot see, e.g.
    CLAUDE_CMD="/opt/tools/bin/some-wrapper claude" or CLAUDE_CMD=/full/path/to/claude.
    """
    cmd = shlex.split(os.environ.get("CLAUDE_CMD", "claude"))
    if not cmd:
        raise SystemExit("CLAUDE_CMD is set but empty")
    return cmd


def scratch_root() -> str:
    return os.environ.get("LEAN_CUTS_SCRATCH", os.path.expanduser("~/lean_cuts_scratch"))


def tool_env() -> dict:
    """The environment for lake, the MCP server and Claude Code: elan's bin first on PATH."""
    env = dict(os.environ)
    elan = os.environ.get("ELAN_HOME", os.path.expanduser("~/.elan"))
    env["PATH"] = f"{elan}/bin:" + env["PATH"]
    env["ELAN_HOME"] = elan
    return env


def cli_version(env: dict) -> str:
    try:
        r = subprocess.run(claude_cmd() + ["--version"], capture_output=True, text=True, timeout=120, env=env)
    except (OSError, subprocess.TimeoutExpired):
        return "unavailable"
    return claude_version(r.stdout + r.stderr)


def first_line(cmd: list[str], **kw) -> str:
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, timeout=120, **kw)
    except (OSError, subprocess.TimeoutExpired) as e:
        return f"unavailable: {e}"
    out = (r.stdout or r.stderr).strip()
    return out.splitlines()[0] if out else ""


def versions(env: dict) -> dict:
    dirty = first_line(["git", "status", "--porcelain", "--untracked-files=no"], cwd=ROOT)
    return {"repo_commit": first_line(["git", "rev-parse", "HEAD"], cwd=ROOT), "repo_dirty": bool(dirty),
            "claude_code": cli_version(env),
            "lean": first_line(["lean", "--version"], env=env),
            "lean_lsp_mcp": LEAN_LSP_MCP, "python": platform.python_version()}


def setup(run: str, gen: str, env: dict, helpers: bool = False, src: str | None = None) -> None:
    if os.path.exists(run):
        shutil.rmtree(run)
    os.makedirs(os.path.join(run, "PapercutsLean"))
    shutil.copy(os.path.join(ROOT, "lean-toolchain"), run)
    shutil.copy(os.path.join(ROOT, "PapercutsLean", "Core.lean"), os.path.join(run, "PapercutsLean"))
    if helpers:
        shutil.copy(os.path.join(ROOT, "PapercutsLean", "Helpers.lean"), os.path.join(run, "PapercutsLean"))
    if src:
        shutil.copytree(src, os.path.join(run, "src"))
    with open(os.path.join(run, "lakefile.toml"), "w") as f:
        f.write('name = "problem"\nversion = "0.1.0"\n\n[[lean_lib]]\nname = "PapercutsLean"\n')
    shutil.copy(gen, os.path.join(run, "Problem.lean"))
    subprocess.run(["lake", "build"], cwd=run, env=env, check=True, capture_output=True)
    if helpers:
        # the library has no root module, so `lake build` builds nothing; build what Problem.lean imports
        subprocess.run(["lake", "build", "PapercutsLean.Helpers"], cwd=run, env=env, check=True, capture_output=True)


def stream(cmd: list[str], cwd: str, env: dict, timeout_s: int, tr_path: str, times_path: str,
           err_path: str) -> tuple[str, float]:
    """Run Claude Code, writing each stdout line to the transcript and its arrival time to times."""
    t0 = time.time()
    killed = threading.Event()
    with open(tr_path, "w") as tr, open(times_path, "w") as tm, open(err_path, "w") as er:
        # its own process group: CLAUDE_CMD may be a wrapper whose child (Claude Code) holds stdout
        # open, so killing only the wrapper would leave this loop waiting forever
        p = subprocess.Popen(cmd, cwd=cwd, env=env, stdout=subprocess.PIPE, stderr=er, text=True,
                             start_new_session=True)

        def kill() -> None:
            killed.set()
            try:
                os.killpg(p.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass

        timer = threading.Timer(timeout_s, kill)
        timer.start()
        try:
            for line in p.stdout:
                tr.write(line)
                tm.write(f"{time.time() - t0:.2f}\n")
            p.wait()
        finally:
            timer.cancel()
    if killed.is_set():
        return "timeout", time.time() - t0
    return ("finished" if p.returncode == 0 else f"exit {p.returncode}"), time.time() - t0


def scan(tr_path: str, run: str) -> tuple[dict, dict, list[str], list[str]]:
    """The result event, tool-call counts, files named outside the scratch dir, API retry events."""
    result, tools, outside, retries = {}, {}, [], 0
    real_run = os.path.realpath(run)
    with open(tr_path) as tr:
        for line in tr:
            try:
                ev = json.loads(line)
            except json.JSONDecodeError:
                continue
            if ev.get("type") == "result":
                result = ev
            if ev.get("type") == "system" and "retry" in str(ev.get("subtype", "")):
                retries += 1
            if ev.get("type") != "assistant":
                continue
            for c in ev.get("message", {}).get("content", []):
                if c.get("type") != "tool_use":
                    continue
                tools[c["name"]] = tools.get(c["name"], 0) + 1
                inp = c.get("input") or {}
                for key in ("file_path", "path", "notebook_path"):
                    p = inp.get(key)
                    if isinstance(p, str) and os.path.isabs(p):
                        rp = os.path.realpath(p)
                        if rp != real_run and not rp.startswith(real_run + os.sep):
                            outside.append(f"{c['name']}:{p}")
    return result, tools, sorted(set(outside)), retries


def publish_transcript(raw_tr: str, raw_tm: str, out: str, sc: Scrubber) -> dict:
    """Scrubbed transcript and matching times into results; counts of what was dropped."""
    dropped = {"non_json_lines": 0, "rate_limit_events": 0, "rate_limit_not_allowed": 0}
    with open(raw_tr) as tr, open(raw_tm) as tm, \
            gzip.open(os.path.join(out, "transcript.jsonl.gz"), "wt") as otr, \
            gzip.open(os.path.join(out, "times.txt.gz"), "wt") as otm:
        for line, t in zip(tr, tm):
            try:
                ev = json.loads(line)
            except json.JSONDecodeError:
                ev = None
            if isinstance(ev, dict) and ev.get("type") == "rate_limit_event":
                dropped["rate_limit_events"] += 1
                if (ev.get("rate_limit_info") or {}).get("status") not in (None, "allowed"):
                    dropped["rate_limit_not_allowed"] += 1
                continue
            kept = sc.event(line)
            if kept is None:
                dropped["non_json_lines"] += 1
                continue
            otr.write(kept + "\n")
            otm.write(t)
    return dropped


def source_dir(name: str) -> str:
    """problems/<Name>/src for a problem (a from-reset problem uses its power-up problem's)."""
    entry = json.load(open(os.path.join(ROOT, "problems", "index.json")))[name]
    d = os.path.join(ROOT, "problems", entry.get("power_up", name), "src")
    if not os.path.isdir(d):
        raise SystemExit(f"{name}: no source bundle {os.path.relpath(d, ROOT)} (build/source_bundles.py)")
    return d


def run_one(name: str, tag: str, model: str = "opus", effort: str = "medium", timeout_s: int = 5400,
            budget_usd: float = 10.0, isolate_config: bool = True, helpers: bool = False,
            source: bool = False, persist: bool = False, max_turns: int | None = None) -> dict:
    gen = os.path.join(ROOT, "PapercutsLean", "Gen", name + ".lean")
    if not os.path.exists(gen):
        raise SystemExit(f"no problem {gen}")
    out = os.path.join(ROOT, "results", tag, name)
    if os.path.exists(os.path.join(out, "run.json")):
        raise SystemExit(f"{out} already has a run; pick another tag")
    src = source_dir(name) if source else None
    run = os.path.join(scratch_root(), tag, name)
    env = tool_env()
    os.makedirs(out, exist_ok=True)
    if helpers:
        # the problem the agent gets (and the checker compares against): with the helpers block
        problem = os.path.join(out, "problem.lean")
        with open(problem, "w") as f:
            f.write(helpers_variant(open(gen).read()))
        gen = problem
    setup(run, gen, env, helpers, src)
    # runs must be independent: no auto-memory, even with --no-isolate-config
    env["CLAUDE_CODE_DISABLE_AUTO_MEMORY"] = "1"
    if isolate_config:
        cfg = os.path.join(scratch_root(), tag, ".claude-config")
        os.makedirs(cfg, exist_ok=True)
        env["CLAUDE_CONFIG_DIR"] = cfg
    prompt = open(os.path.join(HERE, "agent_prompt.md")).read()
    if helpers:
        prompt += open(os.path.join(HERE, "prompt_helpers.md")).read()
    if source:
        prompt += open(os.path.join(HERE, "prompt_source.md")).read()
    if persist:
        prompt += open(os.path.join(HERE, "prompt_persist.md")).read()
    mcp = {"mcpServers": {"lean-lsp": {"type": "stdio", "command": "uvx", "args": [LEAN_LSP_MCP],
                                       "env": {"PATH": env["PATH"], "ELAN_HOME": env["ELAN_HOME"]},
                                       # a stuck elaboration returns an error after 5 min instead of
                                       # blocking the agent (one call once blocked a run for 30 min)
                                       "timeout": 300000}}}
    with open(os.path.join(run, "mcp.json"), "w") as f:
        json.dump(mcp, f)
    # effort "default" passes no --effort: the CLI's built-in default, for CLIs without the flag
    effort_args = [] if effort == "default" else ["--effort", effort]
    # budget_usd is real dollars; for a model with local rates (harness/pricing.py) Claude Code counts
    # at its fallback rates, so its cap is scaled. Only budget_usd is recorded: the scaled value would
    # reveal the local rates.
    cli_budget = round(budget_usd * budget_scale(model), 4)
    cmd = claude_cmd() + ["-p", prompt, "--model", model, *effort_args,
           "--output-format", "stream-json", "--verbose",
           "--mcp-config", os.path.join(run, "mcp.json"), "--strict-mcp-config",
           "--allowedTools", *TOOLS, "--disallowedTools", *DENY, "--permission-mode", "dontAsk",
           "--max-budget-usd", str(cli_budget), "--no-session-persistence"]
    # a turn cap for models Claude Code cannot price (its cost, and so --max-budget-usd, assume
    # Anthropic prices)
    if max_turns:
        cmd += ["--max-turns", str(max_turns)]
    vers = versions(env)
    started = dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds")
    os.makedirs(out, exist_ok=True)
    raw = os.path.join(run, "_raw")
    os.makedirs(raw, exist_ok=True)
    tr, tm, er = (os.path.join(raw, x) for x in ("transcript.jsonl", "times.txt", "stderr.txt"))
    status, wall = stream(cmd, run, env, timeout_s, tr, tm, er)
    result, tools, outside, retries = scan(tr, run)
    stderr = open(er).read()
    subtype = result.get("subtype")
    unknown = re.search(r"unknown option '[^']*'", stderr)
    if unknown and not result:
        status = f"cli rejected an option: {unknown.group(0)}"
    elif subtype == "error_max_turns":
        status = "max turns"
    elif subtype == "error_max_budget_usd":
        status = "budget"
    elif not result and status == "finished":
        status = "no result event"
    trouble = API_TROUBLE.findall(stderr)
    if result.get("is_error"):
        trouble += API_TROUBLE.findall(str(result.get("result")))
    # an endpoint that stops answering shows up only as api_retry events and no result (no error
    # text to match): that is the endpoint's failure, not the agent's
    if retries and not result:
        trouble.append("api_retry without a result")
    api_trouble = bool(trouble)
    sc = Scrubber({"<scratch>": run})
    shutil.copy(os.path.join(run, "Problem.lean"), os.path.join(out, "solution.lean"))
    with open(os.path.join(out, "prompt.md"), "w") as f:
        f.write(prompt)
    verdict = check(gen, os.path.join(out, "solution.lean"))
    # the agent can write machine paths into its own file (pasted tool output, #eval experiments);
    # the verdict above is on the file as written, the published copy has them replaced
    sol_path = os.path.join(out, "solution.lean")
    sol_raw = open(sol_path).read()
    sol_scrubbed = sc.text(sol_raw) != sol_raw
    if sol_scrubbed:
        with open(sol_path, "w") as f:
            f.write(sc.text(sol_raw))
    with open(os.path.join(out, "verdict.json"), "w") as f:
        json.dump(sc.obj(verdict), f, indent=1)
    dropped = publish_transcript(tr, tm, out, sc)
    with open(gen, "rb") as f:
        problem_sha = hashlib.sha256(f.read()).hexdigest()
    summary = {
        "name": name, "tag": tag, "problem_sha256": problem_sha,
        "model_requested": model, "effort": effort,
        "models_used": sorted((result.get("modelUsage") or {}).keys()),
        "budget_usd": budget_usd, "max_turns": max_turns, "timeout_s": timeout_s, "isolate_config": isolate_config,
        "auto_memory": False,
        "condition": {"helpers": helpers, "source": source, "persist": persist},
        "started_utc": started, "wall_s": round(wall, 1), "status": status, "result_subtype": subtype,
        "api_trouble": api_trouble, "api_trouble_kinds": sorted({t.lower() for t in trouble}),
        "api_retries": retries, "stderr_lines": len(stderr.splitlines()), "transcript_dropped": dropped,
        "cost_usd": result.get("total_cost_usd"), "turns": result.get("num_turns"),
        "duration_ms": result.get("duration_ms"), "duration_api_ms": result.get("duration_api_ms"),
        "usage": result.get("usage"), "model_usage": result.get("modelUsage"),
        "tool_calls": tools, "paths_outside_scratch": sc.obj(outside),
        "accepted": verdict["ok"], "reason": sc.obj(verdict.get("reason")),
        "axioms": verdict.get("axioms"), "bv_decide_native": verdict.get("bv_decide_native"),
        "proof_lines": verdict.get("proof_lines"), "witness": verdict.get("witness"),
        "objective": verdict.get("objective"),
        "solution_scrubbed": sol_scrubbed,
        "versions": vers, "agent_summary": sc.obj(result.get("result")),
    }
    with open(os.path.join(out, "run.json"), "w") as f:
        json.dump(summary, f, indent=1)
    leaks = leak_check(out, sc)
    if leaks:
        summary["leaks"] = leaks
        with open(os.path.join(out, "run.json"), "w") as f:
            json.dump(summary, f, indent=1)
    return summary


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("name", help="problem name, e.g. Seq (PapercutsLean/Gen/<name>.lean)")
    ap.add_argument("--tag", required=True)
    ap.add_argument("--model", default="opus")
    ap.add_argument("--effort", default="medium", choices=EFFORTS,
                    help="default: pass no --effort flag (the CLI's own default; for CLIs without the flag)")
    ap.add_argument("--timeout-s", type=int, default=5400)
    ap.add_argument("--budget-usd", type=float, default=10.0)
    ap.add_argument("--no-isolate-config", action="store_true",
                    help="use the normal Claude Code config dir (needed if authentication lives there)")
    ap.add_argument("--helpers", action="store_true", help="give the generated helper lemmas (harness/helpers.py)")
    ap.add_argument("--source", action="store_true", help="give the RTL source bundle (problems/<Name>/src)")
    ap.add_argument("--persist", action="store_true", help="tell the agent not to stop early to save money")
    ap.add_argument("--max-turns", type=int, help="turn cap (for models whose cost Claude Code cannot compute)")
    a = ap.parse_args()
    s = run_one(a.name, a.tag, a.model, a.effort, a.timeout_s, a.budget_usd, not a.no_isolate_config,
                a.helpers, a.source, a.persist, a.max_turns)
    print(json.dumps({k: s[k] for k in ("name", "status", "accepted", "reason", "cost_usd", "wall_s",
                                        "objective", "api_trouble")}))
    return 0 if s["accepted"] else 1


if __name__ == "__main__":
    sys.exit(main())
