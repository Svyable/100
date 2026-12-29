import Sharp

open Finset

/-- Independent statement, with a concrete sign type and no graph hypotheses. -/
theorem twoSparseKomlos {I J : Type} [Fintype I] [Fintype J]
    (A : I → J → ℝ)
    (sparse : ∀ j, (univ.filter fun i => A i j ≠ 0).card ≤ 2)
    (norm : ∀ j, ∑ i, (A i j)^2 ≤ 1) (B : ℝ) (pos : 0 ≤ B) (sq : B^2 = 2) :
    ∃ s : J → Bool, ∀ i, |∑ j, (if s j then A i j else -A i j)| ≤ B := by
  classical
  obtain ⟨y,h,g⟩ := Sharp.komlos A sparse norm B pos sq
  refine ⟨fun j => decide (y j = 1),fun i => ?_⟩
  have e : (∑ j, (if decide (y j = 1) then A i j else -A i j)) = ∑ j, A i j*y j := by
    apply sum_congr rfl
    intro j _
    rcases h j with p|p
    · simp [p]
    · simp [p, show (-1 : ℝ) ≠ 1 by linarith]
  rw [e]
  exact g i
#print axioms twoSparseKomlos
