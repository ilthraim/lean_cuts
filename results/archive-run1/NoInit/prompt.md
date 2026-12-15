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
- `Miter.valid_of_inv`: validity from a relation between golden and muxed states that holds at
  power-up, is preserved by one step, and implies the check.

Your task: replace the `sorry` in `theorem max_cut_set` with a complete proof. You must find the
largest valid cut set yourself, prove it valid for all cycles, and prove that every admissible
assignment with more cuts on is invalid.

Rules (a checker enforces them; a violation makes the attempt worthless):
- Edit only `Problem.lean`. Do not change any existing line. You may only replace the `sorry`
  and insert helper `theorem`/`lemma`/`def` declarations directly before `theorem max_cut_set`.
- Do not use `sorry`, `admit`, `native_decide`, `axiom`, `unsafe`, attributes, macros/notation,
  `instance`, `import`, `#`-commands, or any `set_option` other than `maxHeartbeats`/`maxRecDepth`.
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
- Validity usually needs an invariant stronger than "corresponding registers are equal" only when
  a cut changes a register that does not affect the outputs.

When the file compiles with no errors and no `sorry`, stop and reply with a short summary: the
cut set you proved maximal, the invariant you used, and how you refuted the larger sets.
