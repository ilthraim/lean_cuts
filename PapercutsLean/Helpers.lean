import PapercutsLean.Core
import Lean.Meta.Tactic.Simp.RegisterCommand

/-!
Helper lemmas for the `helpers` condition of the agent runs (harness/agent_run.py --helpers).
A problem run with helpers imports this module instead of Core and gets, generated per design
(harness/helpers.py): its definitions tagged `miter_unfold` (the model) and `miter_count` (the
objective and `admissible`), and a lemma per select the model never reads.
-/

-- the model's definitions: `simp only [miter_unfold]` unfolds a step, the check and `init`
register_simp_attr miter_unfold
-- the objective (`card`, or `cuts` and `bits`) and `admissible`
register_simp_attr miter_count

namespace Papercuts

variable {Sel In SG SM : Type}

/-- Every run from the state pair `(s, t)` passes the check on every cycle. -/
def Miter.SafeFrom (m : Miter Sel In SG SM) (sel : Sel) (s : SG) (t : SM) : Prop :=
  ∀ (ins : Nat → In) (n : Nat), m.ok sel (run m.stepG s ins n) (run (m.stepM sel) t ins n) (ins n) = true

theorem Miter.SafeFrom.step {m : Miter Sel In SG SM} {sel : Sel} {s : SG} {t : SM}
    (h : m.SafeFrom sel s t) (i : In) : m.SafeFrom sel (m.stepG s i) (m.stepM sel t i) := by
  intro ins n
  rw [run_step, run_step]
  exact h (fun k => Nat.casesOn k i ins) (n + 1)

theorem Miter.SafeFrom.checks {m : Miter Sel In SG SM} {sel : Sel} :
    ∀ {s : SG} {t : SM}, m.SafeFrom sel s t → ∀ is : List In, (m.checks sel s t is).all id = true
  | _, _, _, [] => rfl
  | _, _, h, i :: is => by
    simp only [Miter.checks, List.all_cons, id, Bool.and_eq_true]
    exact ⟨h (fun _ => i) 0, Miter.SafeFrom.checks (h.step i) is⟩

/-- Refuting from power-up: a valid `sel` passes the check on every cycle of every concrete input
list from every allowed power-up pair. For a refutation, pick `s`, `t` and the list so that some
check is `false`, then evaluate (`simp only [miter_unfold, Miter.checks, ...]`, `decide`). -/
theorem Miter.checks_of_valid (m : Miter Sel In SG SM) (sel : Sel) (h : m.Valid sel) (s : SG) (t : SM)
    (hi : m.init s t) (is : List In) : (m.checks sel s t is).all id = true :=
  Miter.SafeFrom.checks (fun ins n => h s t hi ins n) is

/-- Every run from `(s, t)` that keeps reset released passes the check on every cycle. -/
def Miter.SafeFromR (m : Miter Sel In SG SM) (rst : In → Bool) (sel : Sel) (s : SG) (t : SM) : Prop :=
  ∀ (ins : Nat → In), (∀ n, rst (ins n) = false) → ∀ n : Nat,
    m.ok sel (run m.stepG s ins n) (run (m.stepM sel) t ins n) (ins n) = true

theorem Miter.SafeFromR.step {m : Miter Sel In SG SM} {rst : In → Bool} {sel : Sel} {s : SG} {t : SM}
    (h : m.SafeFromR rst sel s t) (i : In) (hi : rst i = false) :
    m.SafeFromR rst sel (m.stepG s i) (m.stepM sel t i) := by
  intro ins hins n
  rw [run_step, run_step]
  exact h (fun k => Nat.casesOn k i ins) (fun k => by cases k with | zero => exact hi | succ k => exact hins k) (n + 1)

theorem Miter.SafeFromR.checks {m : Miter Sel In SG SM} {rst : In → Bool} {sel : Sel} :
    ∀ {s : SG} {t : SM}, m.SafeFromR rst sel s t → ∀ is : List In, (∀ i ∈ is, rst i = false) →
      (m.checks sel s t is).all id = true
  | _, _, _, [], _ => rfl
  | _, _, h, i :: is, his => by
    have hi : rst i = false := his i (List.mem_cons_self ..)
    simp only [Miter.checks, List.all_cons, id, Bool.and_eq_true]
    exact ⟨h (fun _ => i) (fun _ => hi) 0,
      Miter.SafeFromR.checks (h.step i hi) is (fun j hj => his j (List.mem_cons_of_mem _ hj))⟩

/-- The same with reset released: from every pair reset can leave. -/
theorem Miter.checks_of_validR (m : Miter Sel In SG SM) (rst : In → Bool) (sel : Sel)
    (h : m.ValidR rst sel) {s : SG} {t : SM} (hr : m.AfterReset rst sel s t) (is : List In)
    (his : ∀ i ∈ is, rst i = false) : (m.checks sel s t is).all id = true :=
  Miter.SafeFromR.checks (fun ins hins n => h s t hr ins hins n) is his

/-- Refuting from reset: one reset cycle with input `r` from the power-up pair `(s, t)`, then the
released inputs `is`; a valid `sel` passes every check. -/
theorem Miter.checks_after_reset (m : Miter Sel In SG SM) (rst : In → Bool) (sel : Sel)
    (h : m.ValidR rst sel) (s : SG) (t : SM) (hi : m.init s t) (r : In) (hr : rst r = true)
    (is : List In) (his : ∀ i ∈ is, rst i = false) :
    (m.checks sel (m.stepG s r) (m.stepM sel t r) is).all id = true :=
  m.checks_of_validR rst sel h (Miter.AfterReset.first hi hr) is his

/-- Two assignments with the same muxed step and the same check are valid together or not at all
(e.g. two that differ only in a select the model never reads). -/
theorem Miter.valid_congr (m : Miter Sel In SG SM) {a b : Sel} (hs : m.stepM a = m.stepM b)
    (ho : m.ok a = m.ok b) : m.Valid a ↔ m.Valid b := by
  unfold Miter.Valid
  rw [hs, ho]

theorem Miter.afterReset_congr (m : Miter Sel In SG SM) (rst : In → Bool) {a b : Sel}
    (hs : m.stepM a = m.stepM b) {s : SG} {t : SM} (h : m.AfterReset rst a s t) :
    m.AfterReset rst b s t := by
  induction h with
  | first hi hr => rw [hs]; exact .first hi hr
  | more _ hr ih => rw [hs]; exact .more ih hr

/-- `valid_congr` from reset. -/
theorem Miter.validR_congr (m : Miter Sel In SG SM) (rst : In → Bool) {a b : Sel}
    (hs : m.stepM a = m.stepM b) (ho : m.ok a = m.ok b) : m.ValidR rst a ↔ m.ValidR rst b := by
  constructor
  · intro h s t hr ins hins n
    have := h s t (m.afterReset_congr rst hs.symm hr) ins hins n
    rwa [hs, ho] at this
  · intro h s t hr ins hins n
    have := h s t (m.afterReset_congr rst hs hr) ins hins n
    rwa [← hs, ← ho] at this

end Papercuts
