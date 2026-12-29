import Mathlib.Tactic.Linarith
import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.Data.Fintype.Card
import Mathlib.Algebra.BigOperators.Group.Finset.Basic

/-!
Old block i has two columns (c,-c), both originally positive.
Add (b,b) inside every block and an edge of weight a joining each
second vertex to the next first vertex. A cyclic successor produces
one connected alternating cycle. B = 2c. Each Boolean is a column sign.
With 2c² = 1 and 0 ≤ a < b ≤ c, all squared column norms are at most 1.
-/
namespace Repair
open Finset
noncomputable section

def signed (s : Bool) (w : ℝ) := if s then w else -w

def safe (c a b : ℝ) (s t u v w : Bool) :=
  |signed s c + signed t c + signed u b + signed v a| ≤ 2*c ∧
  |-(signed s c + signed t c) + signed u b + signed w a| ≤ 2*c

theorem block {c a b : ℝ} (ha : 0 ≤ a) (hab : a < b) (hbc : b ≤ c)
    (s t u v w : Bool) : safe c a b s t u v w ↔ s ≠ t := by
  have e : -a ≤ signed v a ∧ signed v a ≤ a := by
    cases v <;> simp [signed] <;> linarith
  have f : -a ≤ signed w a ∧ signed w a ≤ a := by
    cases w <;> simp [signed] <;> linarith
  have p : signed u b = b ∨ signed u b = -b := by cases u <;> simp [signed]
  unfold safe
  rw [abs_le,abs_le]
  constructor
  · rintro h rfl
    rcases p with k|k <;> cases s <;>
      simp only [signed, Bool.false_eq_true, ↓reduceIte] at h <;>
      unfold signed at e f k <;> linarith
  · intro h
    have z : signed s c + signed t c = 0 := by
      cases s <;> cases t <;> simp_all [signed]
    rw [z]
    rcases p with k|k <;> constructor <;> constructor <;> linarith

variable {I : Type}
def fits (c a b : ℝ) (prev : I → I) (s t u v : I → Bool) :=
  ∀ i, safe c a b (s i) (t i) (u i) (v (prev i)) (v i)

theorem characterize {c a b : ℝ} (ha : 0 ≤ a) (hab : a < b) (hbc : b ≤ c)
    (prev : I → I) (s t u v : I → Bool) :
    fits c a b prev s t u v ↔ ∀ i, s i ≠ t i := by
  simp only [fits,block ha hab hbc]

variable [Fintype I]
def flips (s t : I → Bool) : ℕ :=
  ∑ i, ((if s i then 0 else 1) + (if t i then 0 else 1))

theorem exactCost {c a b : ℝ} (ha : 0 ≤ a) (hab : a < b) (hbc : b ≤ c)
    (prev : I → I) (u v : I → Bool) :
    (∃ s t, fits c a b prev s t u v) ∧
    ∀ s t, fits c a b prev s t u v → flips s t = Fintype.card I := by
  constructor
  · exact ⟨fun _ => true, fun _ => false,
      (characterize ha hab hbc _ _ _ _ _).mpr (fun _ => by decide)⟩
  · intro s t h
    have k := (characterize ha hab hbc _ _ _ _ _).mp h
    calc
      _ = ∑ _i : I, (1 : ℕ) := by
        apply sum_congr rfl
        intro i _
        have n := k i
        cases hs : s i <;> cases ht : t i <;> simp_all
      _ = _ := by simp

end
end Repair
#print axioms Repair.exactCost
