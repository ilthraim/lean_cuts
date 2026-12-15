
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
