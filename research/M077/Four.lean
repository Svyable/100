import Column

/-! Four-sparse real discrepancy. -/
open Finset
namespace Corner
noncomputable section
variable {I J : Type} [Fintype I] [Fintype J]

def Works (R : ℝ) : Prop :=
  ∀ (X Y : Type) [Fintype X] [Fintype Y] (M : X → Y → ℝ),
    (∀ j, #{i | M i j ≠ 0} ≤ 4) →
    (∀ j, ∑ i, (M i j)^2 ≤ 1) →
    ∃ s : Y → Bool, ∀ i, |∑ j, (if s j then M i j else -M i j)| ≤ R

/-- The exact deficit in the column-sum estimate. -/
lemma deficit (a : I → ℝ) (S : Finset I) (h : ∀ i, i ∉ S → a i = 0) :
    2 - ∑ i, |a i| = (4 - (#S : ℝ))/4 + (1 - ∑ i, (a i)^2)
        + ∑ i ∈ S, (|a i| - 1/2)^2 := by
  have e : ∑ i ∈ S, |a i| = ∑ i, |a i| :=
    sum_subset (subset_univ _) fun i _ n => by simp [h i n]
  have f : ∑ i ∈ S, (a i)^2 = ∑ i, (a i)^2 :=
    sum_subset (subset_univ _) fun i _ n => by simp [h i n]
  have g : ∑ i ∈ S, (|a i| - 1/2)^2 = ∑ i ∈ S, ((a i)^2 - |a i| + 1/4) := by
    apply sum_congr rfl
    intro i _
    rw [sub_sq,sq_abs]
    ring
  rw [g,sum_add_distrib,sum_sub_distrib,e,f,sum_const,nsmul_eq_mul]
  ring

theorem upper : Works 2 := by
  intro X Y _ _ A sp norm
  apply Cube.absoluteColumn A 2 (by norm_num)
  intro j
  let S := univ.filter fun i => A i j ≠ 0
  have c : (#S : ℝ) ≤ 4 := by exact_mod_cast sp j
  have d := deficit (fun i => A i j) S (by
    intro i n
    by_contra e
    exact n (mem_filter.mpr ⟨mem_univ _,e⟩))
  have z : 0 ≤ ∑ i ∈ S, (|A i j| - 1/2)^2 := sum_nonneg fun _ _ => sq_nonneg _
  linarith [norm j]

end
end Corner
#print axioms Corner.upper
