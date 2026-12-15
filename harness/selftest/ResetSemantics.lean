/- Self-test of the from-reset query (Core.lean ValidR): Diffeq2's line-10 bit-shrink (pc_sel4) is
valid after reset (uport and yport stay 0, so the shrunk product is 0), as the paper-freeze FV
check proved, and invalid from power-up (uport may start at 0x80000000), as the agent found in
eval-small. harness/doctor.py compiles this file. -/
import PapercutsLean.Gen.Diffeq2Rst
open Papercuts Papercuts.Gen.Diffeq2Rst

def w4 : Sel := ⟨0, 0, 0, 0, 1⟩

-- after reset, x = y = u = 0 in both copies; released, y and u stay 0
theorem w4_valid : miter.ValidR rst w4 := by
  apply Miter.validR_of_inv miter rst w4
    (fun g m => g.xport = m.xport ∧ g.yport = 0 ∧ m.yport = 0 ∧ g.uport = 0 ∧ m.uport = 0)
  · apply Miter.AfterReset.induct'
    · intro s t i _ hr
      simp only [rst, beq_iff_eq] at hr
      simp [miter, orig.step, mod.step, orig.xport.next, orig.yport.next, orig.uport.next,
        mod.xport.next, mod.yport.next, mod.uport.next, w4, hr]
    · intro s t i _ hr
      simp only [rst, beq_iff_eq] at hr
      simp [miter, orig.step, mod.step, orig.xport.next, orig.yport.next, orig.uport.next,
        mod.xport.next, mod.yport.next, mod.uport.next, w4, hr]
  · intro s t i hr ⟨hx, gy, my, gu, mu⟩
    simp only [rst, beq_eq_false_iff_ne, ne_eq] at hr
    have hr0 : i.reset = 0#1 := by bv_omega
    simp only [miter, orig.step, mod.step, orig.xport.next, orig.yport.next, orig.uport.next,
      mod.xport.next, mod.yport.next, mod.uport.next, w4, hr0, hx, gy, my, gu, mu]
    bv_decide
  · intro s t i _ ⟨hx, gy, my, gu, mu⟩
    simp only [miter, check, hx, gy, my, gu, mu]
    simp

-- the same cut fails from power-up (the agent's eval-small counterexample)
theorem w4_not_valid : ¬ miter.Valid w4 := by
  intro h
  have := h ⟨0, 0, 0x80000000⟩ ⟨0, 0, 0x80000000⟩ ⟨rfl, rfl, rfl⟩ (fun _ => ⟨1, 1, 0⟩) 1
  revert this
  decide

