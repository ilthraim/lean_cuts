"""Real prices for models Claude Code cannot price, kept outside the repository.

Claude Code prices a model it does not recognise at fixed fallback rates (FALLBACK below, USD per
million tokens; run.json's model_usage then says costBasis "unknown"). Those rates are not what the
gateway bills, so for such models cost_usd and --max-budget-usd are off by a model-dependent factor.

Real rates go in a local JSON file, never in the repository: $LEAN_CUTS_PRICES, else
~/.config/lean_cuts/prices.json. Keys are --model names (case ignored), values USD per million tokens:

    {"Some-Model": {"input": 1.0, "output": 2.0, "cache_read": 0.1, "cache_write": 1.0}}

cache_read and cache_write default to input. With the file:
  * real_cost() turns a run's model_usage into dollars; it is printed, never written under results/,
    so the rates cannot be read back from published results;
  * budget_scale() converts a real-dollar budget into the --max-budget-usd value Claude Code needs to
    stop at about that real spend (see there for how close).
Without the file, or for a model not in it, everything behaves as before.
"""
from __future__ import annotations

import json
import os

#: Claude Code's rates for a model it does not know, USD per million tokens (they reproduce its
#: costUSD exactly on DeepSeek-V4-Pro, gemini-4-carbon and gpt-6-luna runs with Claude Code 2.1.341)
FALLBACK = {"input": 2.0, "output": 10.0, "cache_read": 0.1, "cache_write": 2.5}
#: model_usage token fields for each rate
FIELDS = {"input": "inputTokens", "output": "outputTokens", "cache_read": "cacheReadInputTokens",
          "cache_write": "cacheCreationInputTokens"}


def prices_file() -> str:
    return os.environ.get("LEAN_CUTS_PRICES", os.path.expanduser("~/.config/lean_cuts/prices.json"))


def _load() -> dict[str, dict[str, float]]:
    try:
        with open(prices_file()) as f:
            raw = json.load(f)
    except FileNotFoundError:
        return {}
    out = {}
    for model, p in raw.items():
        inp = float(p["input"])
        out[model.lower()] = {"input": inp, "output": float(p["output"]),
                              "cache_read": float(p.get("cache_read", inp)),
                              "cache_write": float(p.get("cache_write", inp))}
    return out


def rates(model: str) -> dict[str, float] | None:
    return _load().get(model.lower())


def tokens_cost(usage: dict, r: dict[str, float]) -> float:
    """Dollars for one model_usage entry at rates r."""
    return sum((usage.get(FIELDS[k]) or 0) * r[k] for k in FIELDS) / 1e6


def real_cost(model_usage: dict | None) -> float | None:
    """Real dollars for a run: local rates where known, Claude Code's own figure for models it
    prices itself (costBasis other than "unknown"); None if some model has neither."""
    if not model_usage:
        return None
    total = 0.0
    for model, u in model_usage.items():
        r = rates(model)
        if r:
            total += tokens_cost(u, r)
        elif u.get("costBasis") != "unknown" and u.get("costUSD") is not None:
            total += u["costUSD"]
        else:
            return None
    return total


def budget_scale(model: str) -> float:
    """Factor from a real-dollar budget to Claude Code's --max-budget-usd for this model (1.0 if
    the model has no local rates).

    Claude Code counts at FALLBACK, so the factor is FALLBACK/real, which differs by token kind. We
    take it over input and output only (the bulk of a run): for a run that is mostly input it stops
    close to the real budget, one heavier on output stops earlier (under budget). Cache reads cost
    about the same either way (FALLBACK is $0.10), so a run made mostly of cache reads could
    overshoot by up to this factor; none of the runs so far comes close (DeepSeek-V4-Pro read 4%
    of its input from cache).
    """
    r = rates(model)
    if not r:
        return 1.0
    # below 1 for a model dearer than FALLBACK: Claude Code then undercounts, so the cap must shrink
    return min(FALLBACK["input"] / r["input"], FALLBACK["output"] / r["output"])
