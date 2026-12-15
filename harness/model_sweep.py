#!/usr/bin/env python3
"""Run several models in turn on the same problems, with the same caps, and compare them.

    python3 harness/model_sweep.py                       # every model in MODELS on FastAntilog
    python3 harness/model_sweep.py --set small           # every model on the small set
    python3 harness/model_sweep.py Diffeq1 Fht --models sonnet haiku

Each model runs as one batch (harness/batch.py) under results/<prefix>-<model>/, so the usual rules
hold: a run is cut off at --max-turns turns, --timeout-s seconds or --budget-usd dollars, whichever
comes first, and a batch stops starting runs after API trouble or a leak. Problems that already have
a run under a model's tag are skipped, so the script can be rerun after an interruption.

Cost is what Claude Code reports (cost$). For a model it does not know it uses fixed fallback rates,
not the real price. real$ uses the gateway's rates from a local file outside the repository
(harness/pricing.py; n/a for a model without them), and --budget-usd is then about real dollars too.
real$ is only printed, never written under results/. Tokens and turns compare across models as well.
At the end every tag gets the leak check (harness/scrub.py); push only the tags that come out clean.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
from batch import SETS_FILE, batch  # noqa: E402
from pricing import real_cost  # noqa: E402
from scrub import leak_check  # noqa: E402

# the --model names on the run host
MODELS = ["sonnet", "haiku", "DeepSeek-V4-Pro", "gemini-4-carbon", "GLM-5.3-Flash", "gpt-6-luna"]


def slug(model: str) -> str:
    return re.sub(r"[^a-z0-9]+", "-", model.lower()).strip("-")


def lean_calls(s: dict) -> int:
    return sum(v for k, v in (s.get("tool_calls") or {}).items() if "lean" in k)


def tokens(s: dict) -> tuple[int, int]:
    u = s.get("usage") or {}
    inp = sum(u.get(k) or 0 for k in ("input_tokens", "cache_read_input_tokens", "cache_creation_input_tokens"))
    return inp, u.get("output_tokens") or 0


def model_matches(requested: str, used: list[str]) -> bool:
    """Did the run use the model asked for (and not a fallback)? Aliases such as `sonnet` match
    claude-sonnet-*; other names must appear in a used model's id, case ignored."""
    r = requested.lower()
    return any(r in u.lower() for u in used)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("names", nargs="*", help="problems (default: FastAntilog)")
    ap.add_argument("--set", help="a named problem set from problems/sets.json")
    ap.add_argument("--models", nargs="+", default=MODELS)
    ap.add_argument("--prefix", default="model", help="tags are <prefix>-<model>")
    ap.add_argument("--max-turns", type=int, default=100)
    ap.add_argument("--timeout-s", type=int, default=1800)
    ap.add_argument("--budget-usd", type=float, default=10.0, help="per run (only effective where cost is reported)")
    ap.add_argument("--jobs", type=int, default=1, help="runs in flight per model")
    ap.add_argument("--effort", default="default",
                    help="default: pass no --effort flag (other providers' models may reject it)")
    ap.add_argument("--no-isolate-config", action="store_true")
    a = ap.parse_args()
    names = list(a.names)
    if a.set:
        names += json.load(open(SETS_FILE))[a.set]
    names = names or ["FastAntilog"]

    rows = []
    for model in a.models:
        tag = f"{a.prefix}-{slug(model)}"
        todo = [n for n in names if not os.path.exists(os.path.join(ROOT, "results", tag, n, "run.json"))]
        skipped = [n for n in names if n not in todo]
        print(f"\n=== {model} -> results/{tag}" + (f" (already run: {' '.join(skipped)})" if skipped else ""),
              flush=True)
        if todo:
            done = batch(todo, tag, a.budget_usd * len(todo) + 1.0, a.budget_usd, a.jobs, a.timeout_s, model,
                         a.effort, not a.no_isolate_config, max_turns=a.max_turns)
            if not done:
                print(f"{model}: no run finished", flush=True)
        for n in names:
            p = os.path.join(ROOT, "results", tag, n, "run.json")
            if os.path.exists(p):
                rows.append((model, tag, json.load(open(p))))

    print("\n" + "=" * 120)
    hdr = f"{'model':18} {'problem':22} {'status':12} {'acc':5} {'objective':14} {'cost$':>7} {'real$':>7} " \
          f"{'turns':>5} {'wall_s':>7} {'lean':>5} {'tok_in':>10} {'tok_out':>8}  models used"
    print(hdr)
    for model, tag, s in rows:
        inp, out = tokens(s)
        used = s.get("models_used") or []
        flag = "" if model_matches(model, used) else "  <-- not the model requested?"
        real = real_cost(s.get("model_usage"))
        print(f"{model:18} {s['name']:22} {str(s.get('status'))[:12]:12} {str(bool(s.get('accepted'))):5} "
              f"{str(s.get('objective'))[:14]:14} {(s.get('cost_usd') or 0):7.2f} "
              f"{'n/a' if real is None else f'{real:.2f}':>7} {s.get('turns') or 0:5} "
              f"{round(s.get('wall_s') or 0):7} {lean_calls(s):5} {inp:10} {out:8}  {','.join(used)}{flag}")

    print("\nper model (real$ total: printed only, never written under results/):")
    for model in a.models:
        rs = [s for m, _, s in rows if m == model]
        if not rs:
            continue
        reals = [real_cost(s.get("model_usage")) for s in rs]
        total = "n/a" if any(r is None for r in reals) else f"{sum(reals):.2f}"
        acc = sum(bool(s.get("accepted")) for s in rs)
        print(f"  {model:18} accepted {acc}/{len(rs)}  real$ {total:>7}  turns {sum(s.get('turns') or 0 for s in rs):5}  "
              f"tok_in {sum(tokens(s)[0] for s in rs):10}  tok_out {sum(tokens(s)[1] for s in rs):8}")

    print("\nleak check:")
    bad = False
    for tag in sorted({t for _, t, _ in rows}):
        leaks = leak_check(os.path.join(ROOT, "results", tag))
        bad |= bool(leaks)
        print(f"  results/{tag}: " + ("clean" if not leaks else "LEAK in " + ", ".join(
            f"{f} {h}" for f, h in sorted(leaks.items()))))
    if bad:
        print("do not push a tag with a leak (python3 harness/scrub.py results/<tag> for details)")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
