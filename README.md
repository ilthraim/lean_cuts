# lean_cuts

The papercuts query, stated and proved in Lean 4: for a sequential hardware design with candidate
deletions ("cuts") behind select bits, find the largest admissible set of cuts that keeps the
design equivalent to the original on every cycle, and prove both that the set is valid and that no
larger one is. Each problem is one Lean theorem, `max_cut_set`; an LLM agent (Claude Code, headless)
writes the proof, and the Lean kernel checks it.

## Layout

| Path | What |
|---|---|
| `PapercutsLean/Core.lean` | the frame: `Miter`, `Valid`, `IsMax`, `IsMaxLex`, `valid_of_inv`; from reset: `AfterReset`, `ValidR`, `IsMaxR`, `IsMaxLexR`, `validR_of_inv`, `validR_of_valid` (power-up validity implies validity from reset) |
| `PapercutsLean/Gen/*.lean` | the problems, generated from BTOR2 miters (do not edit) |
| `problems/<Name>/` | each problem's source miter (`miter.btor`, `miter.info`) and cut metadata (`meta.json`) |
| `problems/index.json` | problem -> design, build, objective; `problems/sets.json`: named problem sets (`small`, `large`, `qnr`, `amount`, `reset`) |
| `problems/<Name>Rst/` | from-reset version of a dataset problem: same miter, validity only after a reset with the paper freeze's reset expression, as the FV check has it (`build/reset_problems.py`) |
| `problems/<Name>/src/` | RTL bundle for the `--source` condition: papercuts' elaborated golden and muxed sources of the design and a select map (`build/source_bundles.py`). These are derived from the designs of the digital-design dataset (OpenCores, VTR, Koios); each design keeps its own license, and elaboration drops the original headers, so consult the upstream design for its terms |
| `problems/<Name>Amt/` | amount-field version of a dataset problem: each bitshrink takes an amount 0..width-1, objective most cuts then most bits (`build/amount_problems.py`) |
| `PapercutsLean/Helpers.lean`, `harness/helpers.py` | the `--helpers` condition: refutation lemmas (`checks_of_valid`, `checks_after_reset`), `valid_congr`, simp sets `miter_unfold` / `miter_count`, and per design a lemma for each select the model never reads |
| `harness/` | the agent harness: `agent_run.py` (one run), `batch.py` (several, with limits), `check_proof.py` (the checker), `doctor.py` (setup check), `agent_prompt.md` |
| `results/<tag>/<Name>/` | everything a run produced (see below); `results/archive-*`: runs from before this repository |
| `analysis/` | `summarize.py` (table of runs), `fv_compare.py` (proved set vs the paper's FV results) |
| `data/fv/` | per-cut FV (Jasper) verdicts from the papercuts paper freeze, for comparison |
| `build/` | problem generation (BTOR2 -> Lean, differential testing, re-muxing); needs the papercuts workspace, not needed to run agents |

## Running agents

Prerequisites: Python 3.9+, git, [elan](https://github.com/leanprover/elan) (the toolchain in
`lean-toolchain` is installed on first use), [uv](https://docs.astral.sh/uv/) (`uvx` starts the
pinned `lean-lsp-mcp`), and the `claude` CLI. Claude Code runs with an empty config directory by
default, so its authentication must come from the environment (e.g. `ANTHROPIC_API_KEY`); pass
`--no-isolate-config` to use a stored login instead.

If the CLI is reached through a wrapper or a shell alias (which a subprocess cannot see), set
`CLAUDE_CMD` to the command line that starts it, e.g. `CLAUDE_CMD="/path/to/wrapper claude"` or
`CLAUDE_CMD=/full/path/to/claude`; the harness splits it like a shell would and appends its own
arguments.

```sh
export ELAN_HOME=~/.elan                  # wherever elan lives
python3 harness/doctor.py                 # no model calls; must print DOCTOR PASSED
python3 harness/batch.py --smoke          # a few cents: one tiny proof, one run stopped by its cap
python3 harness/batch.py --tag eval1 --set small --batch-budget-usd 30
python3 harness/scrub.py results/eval1      # leak check; must print "clean"
git add results && git commit -m "results: eval1" && git push
```

Defaults: model `opus`, effort `medium` (`--effort default` passes no effort flag, for CLIs
without one; `run.json` then records `default` next to the CLI version), $10 and 90 minutes per run, one run at a time. Limits:
`--budget-usd` per run (Claude Code's `--max-budget-usd`, checked after each API call),
`--batch-budget-usd` in total (a run starts only if the spend so far plus the caps of all runs in
flight stays under it), `--jobs`, `--timeout-s`. After a run that hits API trouble (rate limits,
overload, authentication, quota) the batch starts no further runs.

Conditions: `--helpers` gives the generated helper lemmas, `--source` the RTL source bundle (both
add a section to the prompt; `run.json` records `condition`). Without them a run is the baseline.

The agent works in a scratch directory outside the repository (`$LEAN_CUTS_SCRATCH`, default
`~/lean_cuts_scratch`), with file tools and the lean-lsp MCP server only: no shell, no web.

## What a run keeps

`results/<tag>/<Name>/`: `run.json` (status, verdict, the proved witness and its objective value,
cost, token usage, timings, tool-call counts, files the agent named outside its scratch directory,
API retry and trouble counts, versions of the repository, Claude Code, Lean and lean-lsp-mcp),
`verdict.json` (checker output, with Lean's messages on a rejection), `solution.lean`, `prompt.md`,
`transcript.jsonl.gz` (Claude Code's stream-json events), `times.txt.gz` (arrival time of each
transcript line). `results/<tag>/batch.jsonl` has one line per finished run.

Raw output never enters `results/`: Claude Code's stdout and stderr go to `<scratch>/_raw/` on the
machine that ran them. What is published is scrubbed (`harness/scrub.py`): lines that are not
Claude Code events (e.g. a wrapper's banner) and the account's rate-limit events are dropped, the
init event keeps only the model, tools and version, and machine paths, host, domain and user names,
URLs, e-mail and IP addresses become placeholders (`<scratch>`, `<home>`, `<host>`, ...). Each run
ends with a leak check, and a batch stops if anything survives. Before pushing, run
`python3 harness/scrub.py results/<tag>` (exit 1 means do not push).

## The checker

`harness/check_proof.py` accepts a solution only if the generated text and the theorem statement
are unchanged, no escape hatch is used (`sorry`, `native_decide`, axioms, attributes, macros,
`set_option` other than bounded `maxHeartbeats`/`maxRecDepth`, ...), the agent defines
`witness : Sel` and `witness_max` proving the statement's body for it, Lean compiles the file, and
`#print axioms` shows only `propext`, `Classical.choice`, `Quot.sound` and the auxiliary axioms
`bv_decide` adds when it settles a SAT query with Lean's compiled LRAT checker (counted and
reported; `--kernel-only` rejects them).

## Semantics, in one paragraph

Both copies of the design start from the same arbitrary power-up state (registers with no initial
value are free and shared) and run in lockstep on the same inputs; a cut set is valid if the
outputs agree on every cycle of every run. This is stronger than equivalence from a reset state,
so a cut set valid here is valid under any reset. The BTOR2 -> Lean translation
(`build/btor2lean.py`) is trusted; `build/difftest.py` checks it against btorsim, the reference BTOR2
simulator of Btor2Tools, on random traces (`build/difftest_all.sh` runs every problem; the last
run's log is `results/difftest.txt`).
