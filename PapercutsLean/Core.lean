import Std.Tactic.BVDecide

/-!
Generic frame for the papercuts query on a sequential design.

A `Miter` holds the golden design and the muxed design. The muxed design takes a select
assignment `sel` that stays fixed for the whole run (a cut is a choice, not a signal).
Both designs run in lockstep on one clock, on the same input stream. `ok` is the miter's
check on one cycle (the negation of the BTOR2 `bad` property): usually "the outputs agree".
-/

namespace Papercuts

structure Miter (Sel In SG SM : Type) where
  /-- Which pairs of power-up states are allowed (reset values, or shared free values). -/
  init  : SG → SM → Prop
  stepG : SG → In → SG
  stepM : Sel → SM → In → SM
  ok    : Sel → SG → SM → In → Bool

/-- State after `n` clock edges. -/
def run {S I : Type} (step : S → I → S) (s0 : S) (ins : Nat → I) : Nat → S
  | 0 => s0
  | n + 1 => step (run step s0 ins n) (ins n)

variable {Sel In SG SM : Type}

/-- The cut set `sel` preserves equivalence: the check holds on every cycle of every run. -/
def Miter.Valid (m : Miter Sel In SG SM) (sel : Sel) : Prop :=
  ∀ s0 t0, m.init s0 t0 → ∀ (ins : Nat → In) (n : Nat),
    m.ok sel (run m.stepG s0 ins n) (run (m.stepM sel) t0 ins n) (ins n) = true

/-- `sel` is a largest valid cut set among the admissible ones (`adm` rules out turning on both
cuts of a same-node pair). -/
def Miter.IsMax (m : Miter Sel In SG SM) (adm : Sel → Prop) (card : Sel → Nat) (sel : Sel) : Prop :=
  adm sel ∧ m.Valid sel ∧ ∀ sel', adm sel' → m.Valid sel' → card sel' ≤ card sel

/-- `sel` is admissible and valid, and no admissible valid assignment beats it lexicographically:
more cuts on, or as many cuts and more bits removed. -/
def Miter.IsMaxLex (m : Miter Sel In SG SM) (adm : Sel → Prop) (cuts bits : Sel → Nat) (sel : Sel) :
    Prop :=
  adm sel ∧ m.Valid sel ∧ ∀ sel', adm sel' → m.Valid sel' →
    cuts sel' < cuts sel ∨ (cuts sel' = cuts sel ∧ bits sel' ≤ bits sel)

/-! ### From reset

The same query as the design's own reset sees it (as Jasper's SEC check does): both copies start
from a shared power-up state, reset is held (`rst` is true) for one or more cycles, then released
for good, and the check must hold on every cycle after. `rst` reads the reset input of one cycle. -/

/-- The state pairs reachable by holding reset for one or more cycles from a power-up pair. -/
inductive Miter.AfterReset (m : Miter Sel In SG SM) (rst : In → Bool) (sel : Sel) : SG → SM → Prop
  | first {s t i} : m.init s t → rst i = true → m.AfterReset rst sel (m.stepG s i) (m.stepM sel t i)
  | more {s t i} : m.AfterReset rst sel s t → rst i = true →
      m.AfterReset rst sel (m.stepG s i) (m.stepM sel t i)

/-- The cut set `sel` preserves equivalence after reset: from every state pair reset can leave,
on every input sequence that keeps reset released, the check holds on every cycle. -/
def Miter.ValidR (m : Miter Sel In SG SM) (rst : In → Bool) (sel : Sel) : Prop :=
  ∀ s0 t0, m.AfterReset rst sel s0 t0 → ∀ (ins : Nat → In), (∀ n, rst (ins n) = false) → ∀ n : Nat,
    m.ok sel (run m.stepG s0 ins n) (run (m.stepM sel) t0 ins n) (ins n) = true

/-- `IsMax` with validity from reset. -/
def Miter.IsMaxR (m : Miter Sel In SG SM) (rst : In → Bool) (adm : Sel → Prop) (card : Sel → Nat)
    (sel : Sel) : Prop :=
  adm sel ∧ m.ValidR rst sel ∧ ∀ sel', adm sel' → m.ValidR rst sel' → card sel' ≤ card sel

/-- `IsMaxLex` with validity from reset. -/
def Miter.IsMaxLexR (m : Miter Sel In SG SM) (rst : In → Bool) (adm : Sel → Prop) (cuts bits : Sel → Nat)
    (sel : Sel) : Prop :=
  adm sel ∧ m.ValidR rst sel ∧ ∀ sel', adm sel' → m.ValidR rst sel' →
    cuts sel' < cuts sel ∨ (cuts sel' = cuts sel ∧ bits sel' ≤ bits sel)

/-- Validity from reset from a relation that holds after reset, is preserved by one step with
reset released, and implies the check there. -/
theorem Miter.validR_of_inv (m : Miter Sel In SG SM) (rst : In → Bool) (sel : Sel)
    (Inv : SG → SM → Prop)
    (h0 : ∀ s t, m.AfterReset rst sel s t → Inv s t)
    (hstep : ∀ s t i, rst i = false → Inv s t → Inv (m.stepG s i) (m.stepM sel t i))
    (hok : ∀ s t i, rst i = false → Inv s t → m.ok sel s t i = true) :
    m.ValidR rst sel := by
  intro s0 t0 hr ins hins n
  apply hok _ _ _ (hins n)
  induction n with
  | zero => exact h0 _ _ hr
  | succ n ih => exact hstep _ _ _ (hins n) ih

/-- A property of every state pair reset can leave: it holds after the first reset cycle and is
kept by further reset cycles. -/
theorem Miter.AfterReset.induct' {m : Miter Sel In SG SM} {rst : In → Bool} {sel : Sel}
    (P : SG → SM → Prop)
    (h1 : ∀ s t i, m.init s t → rst i = true → P (m.stepG s i) (m.stepM sel t i))
    (h2 : ∀ s t i, P s t → rst i = true → P (m.stepG s i) (m.stepM sel t i)) :
    ∀ s t, m.AfterReset rst sel s t → P s t := by
  intro s t h
  induction h with
  | first hi hr => exact h1 _ _ _ hi hr
  | more _ hr ih => exact h2 _ _ _ ih hr

/-- One step, then a run: the same as a run whose first input is that step's. -/
theorem run_step {S I : Type} (step : S → I → S) (s : S) (i : I) (ins : Nat → I) (n : Nat) :
    run step (step s i) ins n = run step s (fun k => Nat.casesOn k i ins) (n + 1) := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [run, ih]

/-- Validity from power-up implies validity from reset: a run after reset is a power-up run whose
first cycles hold reset. So a set valid in the power-up query is valid in the from-reset one. -/
theorem Miter.validR_of_valid (m : Miter Sel In SG SM) (rst : In → Bool) (sel : Sel)
    (h : m.Valid sel) : m.ValidR rst sel := by
  -- every pair reset can leave is one from which every run passes the check
  have key : ∀ s t, m.AfterReset rst sel s t → ∀ (ins : Nat → In) (n : Nat),
      m.ok sel (run m.stepG s ins n) (run (m.stepM sel) t ins n) (ins n) = true := by
    intro s t hr
    induction hr with
    | @first s t i hi _ =>
      intro ins n
      rw [run_step, run_step]
      exact h s t hi (fun k => Nat.casesOn k i ins) (n + 1)
    | @more s t i _ _ ih =>
      intro ins n
      rw [run_step, run_step]
      exact ih (fun k => Nat.casesOn k i ins) (n + 1)
  intro s0 t0 hr ins _ n
  exact key s0 t0 hr ins n

/-- The check on each cycle of one concrete run (for testing the translation). -/
def Miter.checks (m : Miter Sel In SG SM) (sel : Sel) : SG → SM → List In → List Bool
  | _, _, [] => []
  | s, t, i :: is => m.ok sel s t i :: m.checks sel (m.stepG s i) (m.stepM sel t i) is

/-- Validity from an inductive relation between the two state spaces. -/
theorem Miter.valid_of_inv (m : Miter Sel In SG SM) (sel : Sel) (Inv : SG → SM → Prop)
    (h0 : ∀ s t, m.init s t → Inv s t)
    (hstep : ∀ s t i, Inv s t → Inv (m.stepG s i) (m.stepM sel t i))
    (hok : ∀ s t i, Inv s t → m.ok sel s t i = true) :
    m.Valid sel := by
  intro s0 t0 hinit ins n
  apply hok
  induction n with
  | zero => exact h0 _ _ hinit
  | succ n ih => exact hstep _ _ _ ih

end Papercuts
