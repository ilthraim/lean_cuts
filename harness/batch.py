#!/usr/bin/env python3
"""Run the agent on several problems under a total spending cap.

    python3 harness/batch.py --tag eval1 --batch-budget-usd 60 Seq Ctr Fht
    python3 harness/batch.py --tag eval1 --batch-budget-usd 60 --set small
    python3 harness/batch.py --smoke

Limits:
  --budget-usd        per run (Claude Code's --max-budget-usd; it checks after each API call, so a
                      run can overshoot by one call's cost; run.json records the actual cost).
                      For a model Claude Code cannot price, real rates from a local file outside the
                      repository (harness/pricing.py) turn this into real dollars, approximately
  --batch-budget-usd  total: a run starts only if the money spent so far plus the per-run cap of
                      every run in flight, including the new one, stays under it
  --jobs              runs in flight at once (default 1)
  --timeout-s         wall clock per run
After any run that reports API trouble (rate limiting, overload, authentication, quota or billing
errors, or no result at all) no further run starts; runs in flight finish. Every finished run is
appended to results/<tag>/batch.jsonl.

--smoke checks that the harness obeys these limits, for a few cents: it runs SeqEnc (a tiny
problem, expected to be proved) and then Ctr with a $0.05 cap (expected to stop on the cap), and
prints what happened against what was expected.
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import os
import sys
import threading
from concurrent.futures import FIRST_COMPLETED, ThreadPoolExecutor, wait

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
from agent_run import EFFORTS, run_one  # noqa: E402
from pricing import real_cost  # noqa: E402

SETS_FILE = os.path.join(ROOT, "problems", "sets.json")


def batch(names: list[str], tag: str, total: float, per_run: float, jobs: int, timeout_s: int, model: str,
          effort: str, isolate: bool, per_run_caps: dict[str, float] | None = None,
          helpers: bool = False, source: bool = False, persist: bool = False,
          max_turns: int | None = None) -> list[dict]:
    os.makedirs(os.path.join(ROOT, "results", tag), exist_ok=True)
    log_path = os.path.join(ROOT, "results", tag, "batch.jsonl")
    lock = threading.Lock()
    spent, done, stop = 0.0, [], None
    queue = list(names)
    running: dict = {}

    def cap(n: str) -> float:
        return (per_run_caps or {}).get(n, per_run)

    with ThreadPoolExecutor(max_workers=jobs) as ex:
        while queue or running:
            while queue and stop is None and len(running) < jobs:
                n = queue[0]
                reserved = sum(cap(m) for m in running.values())
                if spent + reserved + cap(n) > total:
                    if not running:
                        stop = f"batch budget: spent ${spent:.2f}, next run could cost ${cap(n):.2f}, cap ${total:.2f}"
                    break
                queue.pop(0)
                print(f"[{dt.datetime.now():%H:%M:%S}] start {n} (cap ${cap(n):.2f}, spent ${spent:.2f})", flush=True)
                running[ex.submit(run_one, n, tag, model, effort, timeout_s, cap(n), isolate, helpers, source, persist, max_turns)] = n
            if not running:
                break
            finished, _ = wait(running, return_when=FIRST_COMPLETED)
            for fut in finished:
                n = running.pop(fut)
                try:
                    s = fut.result()
                except BaseException as e:  # a harness failure stops the batch; it is not the agent's
                    s = {"name": n, "status": f"harness error: {e!r}", "accepted": False, "cost_usd": None,
                         "api_trouble": False}
                    stop = stop or f"harness error on {n}: {e!r}"
                # real dollars where local rates are known (harness/pricing.py), else Claude Code's
                # figure; only printed, never logged, so the rates stay out of results/
                cost = real_cost(s.get("model_usage"))
                if cost is None:
                    cost = s.get("cost_usd") or 0.0
                with lock:
                    spent += cost
                    done.append(s)
                    with open(log_path, "a") as f:
                        f.write(json.dumps({k: v for k, v in s.items() if k != "agent_summary"}) + "\n")
                print(f"[{dt.datetime.now():%H:%M:%S}] done {n}: {s['status']}, accepted={s['accepted']}, "
                      f"${cost:.2f}, {s.get('wall_s')} s, objective={s.get('objective')}",
                      flush=True)
                if s.get("leaks"):
                    stop = stop or (f"{n}: machine details survived scrubbing in {sorted(s['leaks'])}; "
                                    f"fix before pushing (python3 harness/scrub.py results/{tag})")
                if str(s.get("status", "")).startswith("cli rejected"):
                    stop = stop or f"the claude CLI rejected an option on {n}: {s['status']}"
                if s.get("api_trouble") or s.get("status") == "no result event":
                    stop = stop or f"API trouble on {n} (raw stderr: in the scratch directory, <scratch>/_raw/stderr.txt); not starting more runs"
    if stop:
        print("STOPPED: " + stop, flush=True)
    if queue:
        print("not run: " + " ".join(queue), flush=True)
    print(f"total spent ${spent:.2f} of ${total:.2f}; {sum(bool(s['accepted']) for s in done)}/{len(done)} accepted",
          flush=True)
    return done


def smoke(a) -> int:
    tag = a.tag or "smoke-" + dt.datetime.now().strftime("%Y%m%d-%H%M%S")
    print(f"smoke test, tag {tag}")
    done = batch(["SeqEnc", "Ctr"], tag, total=3.0, per_run=2.0, jobs=1, timeout_s=900, model=a.model,
                 effort=a.effort, isolate=not a.no_isolate_config, per_run_caps={"Ctr": 0.05})
    by = {s["name"]: s for s in done}
    ok = True

    def expect(cond: bool, what: str) -> None:
        nonlocal ok
        ok &= cond
        print(("  ok    " if cond else "  FAIL  ") + what)

    print("checks:")
    se, ct = by.get("SeqEnc", {}), by.get("Ctr", {})
    expect(se.get("accepted") is True, f"SeqEnc proved and accepted (status {se.get('status')}, "
                                       f"reason {se.get('reason')})")
    expect(not se.get("api_trouble"), "SeqEnc: no API trouble reported")
    expect(bool(se.get("witness")), f"SeqEnc: witness recorded {se.get('witness')}")
    expect(ct.get("status") == "budget", f"Ctr stopped on its $0.05 cap (status {ct.get('status')})")
    print(f"  info  Ctr cost ${ct.get('cost_usd')} against its $0.05 cap (overshoot is at most one API call)")
    expect(not ct.get("api_trouble"), "Ctr: no API trouble reported")
    models = sorted(set(se.get("models_used", []) + ct.get("models_used", [])))
    print(f"  info  models used: {models}; effort {a.effort}")
    print("SMOKE PASSED" if ok else "SMOKE FAILED")
    return 0 if ok else 1


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("names", nargs="*")
    ap.add_argument("--set", help=f"a named problem set from {os.path.relpath(SETS_FILE, ROOT)}")
    ap.add_argument("--tag")
    ap.add_argument("--batch-budget-usd", type=float)
    ap.add_argument("--budget-usd", type=float, default=10.0)
    ap.add_argument("--jobs", type=int, default=1)
    ap.add_argument("--timeout-s", type=int, default=5400)
    ap.add_argument("--model", default="opus")
    ap.add_argument("--effort", default="medium", choices=EFFORTS,
                    help="default: pass no --effort flag (the CLI's own default)")
    ap.add_argument("--no-isolate-config", action="store_true")
    ap.add_argument("--smoke", action="store_true")
    ap.add_argument("--helpers", action="store_true", help="condition: generated helper lemmas (agent_run.py)")
    ap.add_argument("--source", action="store_true", help="condition: RTL source bundle (agent_run.py)")
    ap.add_argument("--persist", action="store_true", help="condition: do not stop early (agent_run.py)")
    ap.add_argument("--max-turns", type=int, help="turn cap per run (agent_run.py)")
    a = ap.parse_args()
    if a.smoke:
        return smoke(a)
    names = list(a.names)
    if a.set:
        names += json.load(open(SETS_FILE))[a.set]
    if not names or not a.tag or a.batch_budget_usd is None:
        ap.error("give problems (names or --set), --tag and --batch-budget-usd")
    done = batch(names, a.tag, a.batch_budget_usd, a.budget_usd, a.jobs, a.timeout_s, a.model, a.effort,
                 not a.no_isolate_config, helpers=a.helpers, source=a.source, persist=a.persist,
                 max_turns=a.max_turns)
    return 0 if done and all(s["accepted"] for s in done) else 1


if __name__ == "__main__":
    sys.exit(main())
