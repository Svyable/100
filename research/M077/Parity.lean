import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Linarith

/-! Cubical and simplicial parity over the two-element field. -/
namespace Cube
open Finset Function
noncomputable section
abbrev K := ZMod 2
lemma twice (x : K) : x + x = 0 := by
  have h : (1 : K) + 1 = 0 := by decide
  simpa [add_mul] using congrArg (fun a : K => a * x) h

variable {J : Type} [DecidableEq J]

lemma pairs (S : Finset J) (f : J → J → K)
    (h : ∀ i j, i ≠ j → f i j = f j i) :
    ∑ i ∈ S, ∑ j ∈ S.erase i, f i j = 0 := by
  induction S using Finset.induction_on with
  | empty => simp
  | @insert a S ha ih =>
    rw [sum_insert ha,erase_insert ha]
    have e : ∀ i ∈ S, ∑ j ∈ (insert a S).erase i, f i j =
        f a i + ∑ j ∈ S.erase i, f i j := by
      intro i hi
      have n : a ≠ i := by intro q; exact ha (q.symm ▸ hi)
      rw [erase_insert_of_ne n,sum_insert (by simp [ha]),h a i n]
    rw [sum_congr rfl e,sum_add_distrib,ih,add_zero,twice]

abbrev Co (J : Type) := Finset J → (J → Bool) → K
def rev (x : J → Bool) := fun j => !(x j)
@[simp] lemma rr (x : J → Bool) : rev (rev x) = x := by funext i; simp [rev]

def D (g : Co J) (S : Finset J) (x : J → Bool) : K :=
  ∑ j ∈ S, (g (S.erase j) (update x j false) + g (S.erase j) (update x j true))

lemma DD (g : Co J) (S : Finset J) (x : J → Bool) : D (D g) S x = 0 := by
  unfold D
  simp only [← sum_add_distrib]
  apply pairs
  intro i j n
  simp only [erase_right_comm (a := i) (b := j)]
  simp only [update_comm n]
  abel

lemma Dadd (f g : Co J) (S : Finset J) (x : J → Bool) :
    D (fun T y => f T y + g T y) S x = D f S x + D g S x := by
  unfold D
  rw [← sum_add_distrib]
  apply sum_congr rfl
  intro i _
  abel

lemma Drev (g : Co J) (S : Finset J) (x : J → Bool) :
    D (fun T y => g T (rev y)) S x = D g S (rev x) := by
  have u : ∀ i b, rev (update x i b) = update (rev x) i (!b) := by
    intro i b
    funext j
    by_cases h : j = i <;> simp [rev,h]
  unfold D
  apply sum_congr rfl
  intro i _
  simp [u,add_comm]


end
end Cube
