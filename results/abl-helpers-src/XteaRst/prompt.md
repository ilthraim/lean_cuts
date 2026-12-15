You are proving one theorem in Lean 4 (version 4.36, core library only, no Mathlib).

`Problem.lean` in the current directory is a mechanically generated model of a hardware design
(the golden copy, `orig`) and a copy of it with candidate deletions ("cuts") inserted behind
select bits (`mod`). Both copies run in lockstep on one clock and the same input stream. A select
assignment `Sel` is fixed for the whole run; a select bit at 1 applies that cut. Doc comments on
the `Sel` fields describe each cut.

`PapercutsLean/Core.lean` defines the frame:
- `Miter.Valid m sel`: from every allowed power-up state pair (`init`), on every input sequence,
  the per-cycle check (`check`, "the outputs agree") holds on every cycle.
- `Miter.IsMax m adm card sel`: `sel` is admissible, valid, and no admissible valid assignment has
  more cuts on (`card`).
- `Miter.IsMaxLex m adm cuts bits sel`: as `IsMax`, but ranked lexicographically: no admissible
  valid assignment has more cuts on, or as many cuts on and more bits removed. Some problems
  state this one instead of `IsMax`; the doc comments on `cuts` and `bits` say what they count.
- `Miter.valid_of_inv`: validity from a relation between golden and muxed states that holds at
  power-up, is preserved by one step, and implies the check.

Some problems state the query from reset, as the design's own reset sees it: `IsMaxR rst ...` /
`IsMaxLexR rst ...` with `Miter.ValidR m rst sel` in place of `Valid`. `rst i` says the reset
input is asserted on input `i` (the file defines it). `Miter.AfterReset m rst sel s t`: the state
pairs reached by holding reset for one or more cycles from an allowed power-up pair (`init`).
`ValidR` asks the check to hold on every cycle from such a pair, on every input sequence that keeps
reset released (`∀ n, rst (ins n) = false`). So a valid set may rely on what reset establishes
(registers at their reset values, state machines in reachable states), and a refutation must start
with a reset: build the `AfterReset` proof with `Miter.AfterReset.first` (and `.more` for longer
resets) from a concrete power-up pair and a concrete input with reset asserted, then run inputs
with reset released. Tools for validity: `Miter.validR_of_inv` (an invariant that holds after
reset, is preserved by a step with reset released, and implies the check there) and
`Miter.AfterReset.induct'` (prove the invariant's first premise by induction over the reset
cycles). `Miter.validR_of_valid` turns power-up validity into validity from reset.

Some problems model a bit-shrink cut as an amount rather than an on/off bit: a `Sel` field of
several bits whose doc comment says "bits removed, 0 to k". Its value is how many top bits of the
signal read as 0 (0 means the cut is off), and `admissible` bounds it by k. The largest valid
assignment then also has to pick each amount.

Your task: replace the `sorry` in `theorem max_cut_set` with a complete proof. You must find the
largest valid cut set (and any amounts) yourself, prove it valid for all cycles, and prove that every
admissible assignment the objective ranks higher is invalid.

Name your answer: among your helper declarations, define the assignment you prove maximal as
`def witness : Sel := ...` and prove `theorem witness_max : <the body of max_cut_set's statement
with sel replaced by witness>`, e.g. `theorem witness_max : miter.IsMax admissible card witness`.
Then prove `max_cut_set` from them, e.g. `exact ⟨witness, witness_max⟩` (keep the statement line
unchanged up to its `:=`). The checker requires both names.

Rules (a checker enforces them; a violation makes the attempt worthless):
- Edit only `Problem.lean`. Do not change any existing line. You may only replace the `sorry`
  and insert helper `theorem`/`lemma`/`def` declarations directly before `theorem max_cut_set`.
- Do not use `sorry`, `admit`, `native_decide`, `axiom`, `unsafe`, attributes, macros/notation,
  `instance`, `import`, `#`-commands, or any `set_option` other than `maxHeartbeats` (at most 4000000; 0 is refused)/`maxRecDepth`.
- The final file must compile with no errors.

Tools: the lean-lsp MCP server (`lean_diagnostic_messages`, `lean_goal`, `lean_multi_attempt`,
`lean_run_code`, `lean_hover_info`, `lean_local_search`, ...) plus file read/edit. There is no shell.
`lean_run_code` is useful for experiments, e.g. `#eval` of the step functions on concrete inputs
(write `import PapercutsLean.Core` and paste the definitions you need, or use the same namespace).

Hints:
- `bv_decide` decides goals about fixed-width `BitVec` (including `if`, comparisons, arithmetic)
  once definitions are unfolded (`simp only [...]` or `unfold`).
- An invalid assignment is refuted by one concrete input sequence and power-up state on which the
  check fails; `Valid` then specializes to a false equation that `simp`/`decide` can evaluate.
  One sequence can refute many assignments at once.
- From reset, the invariant usually has to say more than "corresponding registers are equal": what
  reset sets up and every released step keeps (a state register within its reachable values, a
  register that stays 0). Check candidate invariants by `#eval` on traces that start with a reset.
- Keep every refutation short. Pick the starting state yourself (any state allowed by `init`; from
  reset, the state one reset cycle leaves from it), so the
  difference a cut makes reaches the check in one or two cycles. For a cut deep in a pipeline,
  start with the pipeline already loaded instead of feeding values through it from the input.
  Unrolling many cycles of wide arithmetic symbolically is very slow.
- A Lean tool call that runs for more than 5 minutes is aborted. If elaboration is that slow,
  split the proof into smaller lemmas or shorten the trace rather than raising limits.
- Validity usually needs an invariant stronger than "corresponding registers are equal" only when
  a cut changes a register that does not affect the outputs.

When the file compiles with no errors and no `sorry`, stop and reply with a short summary: the
cut set you proved maximal, the invariant you used, and how you refuted the larger sets.

Helpers (this run): `Problem.lean` imports `PapercutsLean/Helpers.lean`, and a generated block
just before `theorem max_cut_set` belongs to the fixed text. Use them:
- `simp only [miter_unfold]` unfolds the model (`miter`, `init`, `check`, the steps, every
  `.next` function, `rst`); `simp only [miter_count]` unfolds `card` (or `cuts`/`bits`) and
  `admissible`. No need to list the definitions by hand.
- Refutations: `Miter.checks_of_valid miter sel hv s t hinit [i0, i1, ...]` (from power-up) and
  `Miter.checks_after_reset miter rst sel hv s t hinit r hr [i0, i1, ...] his` (one reset cycle with
  input `r`, then released inputs) give `(miter.checks sel s t is).all id = true` for a valid
  `sel`; `Miter.checks_of_validR` starts from any `AfterReset` pair. Evaluate it on your concrete
  states and inputs (`simp only [Miter.checks, miter_unfold, ...] at h`, or `decide` once `sel`
  is concrete) to reach `false = true`.
- `unread_<select>` lemmas (if any) name selects the model never reads: switching one changes
  nothing, so they can be on in your witness for free, and can be set to 0 when you refute.
- `Miter.valid_congr` / `Miter.validR_congr`: two assignments with the same muxed step and check
  are valid together or not at all.
- Counting: once your lemmas fix which selects can be on (`h : sel.pc_selK = 0`, ...),
  `simp only [miter_count, h, ...]` and then `bv_omega` proves the bound on `card` (or `cuts`).

RTL sources (this run): `src/` holds the design the model was generated from (read-only, for
reference; the Lean model is what you must prove things about).
- `src/golden/<module>.sv`: the original design, elaborated per instance. The line numbers in the
  `Sel` doc comments ("... cut 9: bitshrink, line 15") refer to these files.
- `src/muxed/<module>_muxed.sv`: the same modules with every cut behind a select; there each
  module's selects are named `pc_sel<k>` locally.
- `src/selects.json`: each Lean select -> its module, its local select name in the muxed file,
  the cut type and the golden line.
Reading what a register means (a state machine's states, a FIFO pointer, a counter's range) is
often the quickest way to guess which cuts are valid and what an invariant must say. The model
can differ from the source in detail (asynchronous resets become synchronous, undriven bits are
free inputs, some cuts are held off): when they disagree, the model is right.
