import Face

/-! A quantitative reduction from four-sparse discrepancy to signed incidence coloring. -/
open Finset
open scoped Classical
namespace Corner
noncomputable section
variable {I J : Type} [Fintype I] [Fintype J]
variable (A : I → J → ℝ)

def cost (j : J) := 2 - ∑ i, |A i j|

omit [Fintype J] in
lemma cost_bound (j : J) (sp : #{i | A i j ≠ 0} ≤ 4) (norm : ∑ i, (A i j)^2 ≤ 1) :
    0 ≤ cost A j ∧ ∀ i, A i j ≠ 0 → (|A i j| - 1/2)^2 ≤ cost A j := by
  let T := univ.filter fun i => A i j ≠ 0
  have c : (#T : ℝ) ≤ 4 := by exact_mod_cast sp
  have d := deficit (fun i => A i j) T (by
    intro i n
    by_contra e
    exact n (mem_filter.mpr ⟨mem_univ _,e⟩))
  have b : ∑ i ∈ T, (|A i j| - 1/2)^2 ≤ cost A j := by unfold cost; linarith
  refine ⟨(sum_nonneg fun _ _ => sq_nonneg _).trans b,?_⟩
  intro i hi
  exact le_trans (single_le_sum (f := fun r => (|A r j| - 1/2)^2)
    (fun r _ => sq_nonneg _) (show i ∈ T from mem_filter.mpr ⟨mem_univ _,hi⟩)) b

omit [Fintype J] in
lemma sparse_row (S : Finset J) (i : I)
    (p : ∀ j, 0 ≤ cost A j ∧ ∀ k, A k j ≠ 0 → (|A k j| - 1/2)^2 ≤ cost A j)
    (small : ∑ j ∈ S, cost A j < 1/16)
    (big : 31/16 < ∑ j ∈ S, |A i j|) :
    4 ≤ #{j ∈ S | A i j ≠ 0} := by
  by_contra! h
  let T := S.filter fun j => A i j ≠ 0
  have c : (#T : ℝ) ≤ 3 := by
    have : #T ≤ 3 := Nat.le_of_lt_succ h
    exact_mod_cast this
  have e : ∑ j ∈ T, |A i j| = ∑ j ∈ S, |A i j| := by
    apply sum_subset (filter_subset _ _)
    intro j hj n
    have z : A i j = 0 := by by_contra u; exact n (mem_filter.mpr ⟨hj,u⟩)
    simp [z]
  have b : ∑ j ∈ T, |A i j| ≤ ∑ j ∈ T, (9/16 + 4 * cost A j) := by
    apply sum_le_sum
    intro j hj
    have g := (p j).2 i (mem_filter.mp hj).2
    linarith [sq_nonneg (|A i j| - 5/8)]
  have r : ∑ j ∈ T, cost A j ≤ ∑ j ∈ S, cost A j :=
    sum_le_sum_of_subset_of_nonneg (filter_subset _ _) (fun j _ _ => (p j).1)
  rw [e,sum_add_distrib,sum_const,nsmul_eq_mul,← mul_sum] at b
  linarith

/- Equal incidence counts upgrade the one-sided degree inequalities to regularity. -/
omit [Fintype J] in
lemma regular (S : Finset J) (R : Finset I) (large : #S ≤ #R)
    (sp : ∀ j, #{i | A i j ≠ 0} ≤ 4)
    (rows : ∀ i ∈ R, 4 ≤ #{j ∈ S | A i j ≠ 0}) :
    #S = #R ∧ (∀ i ∈ R, #{j ∈ S | A i j ≠ 0} = 4) ∧
      ∀ j ∈ S, #{i ∈ R | A i j ≠ 0} = 4 := by
  let a := fun i => #{j ∈ S | A i j ≠ 0}
  let b := fun j => #{i ∈ R | A i j ≠ 0}
  have col : ∀ j ∈ S, b j ≤ 4 := by
    intro j _
    apply le_trans _ (sp j)
    exact card_le_card (filter_subset_filter _ (subset_univ R))
  have eq : ∑ i ∈ R, a i = ∑ j ∈ S, b j := by
    have t : (∑ i ∈ R, ∑ j ∈ S, if A i j ≠ 0 then (1 : ℕ) else 0) =
        ∑ j ∈ S, ∑ i ∈ R, if A i j ≠ 0 then (1 : ℕ) else 0 := sum_comm
    simp only [← sum_filter,sum_const,nsmul_eq_mul,mul_one] at t
    exact t
  have x : ∑ _i ∈ R, (4 : ℕ) ≤ ∑ i ∈ R, a i := sum_le_sum rows
  have y : ∑ j ∈ S, b j ≤ ∑ _j ∈ S, (4 : ℕ) := sum_le_sum col
  have z : ∑ _j ∈ S, (4 : ℕ) ≤ ∑ _i ∈ R, (4 : ℕ) := by
    simp only [sum_const,nsmul_eq_mul]
    omega
  have card : #S = #R := by
    simp only [sum_const,nsmul_eq_mul] at x y
    omega
  refine ⟨card,?_,?_⟩
  · intro i hi
    refine le_antisymm ?_ (rows i hi)
    by_contra! h
    have u : ∑ _i ∈ R, (4 : ℕ) < ∑ i ∈ R, a i :=
      sum_lt_sum rows ⟨i,hi,h⟩
    omega
  · intro j hj
    refine le_antisymm (col j hj) ?_
    by_contra! h
    have u : ∑ j ∈ S, b j < ∑ _j ∈ S, (4 : ℕ) :=
      sum_lt_sum col ⟨j,hj,h⟩
    omega

/-- The incidence condition uses only signs and positions, independent of magnitudes. -/
def Colorable : Prop :=
  ∀ (S : Finset J) (R : Finset I), S.Nonempty → #S = #R →
    (∀ i ∈ R, #{j ∈ S | A i j ≠ 0} = 4) →
    (∀ j ∈ S, #{i ∈ R | A i j ≠ 0} = 4) →
    ∃ s : J → Bool, ∀ i ∈ R, Cube.Mixed A S s i

set_option maxHeartbeats 1200000 in
theorem finite_gap (B : ℝ) (lo : 31/16 ≤ B)
    (budget : (Fintype.card J : ℝ) * (2 - B) ≤ 1/16)
    (sp : ∀ j, #{i | A i j ≠ 0} ≤ 4) (norm : ∀ j, ∑ i, (A i j)^2 ≤ 1)
    (colors : Colorable A) :
    ∃ s : J → Bool, ∀ i, |Cube.load A s i| ≤ B := by
  by_contra! fail
  obtain ⟨S,x,ne,sym,large⟩ := Cube.face A B (by linarith) fail
  let R := Cube.paired A B S x
  have p := fun j => cost_bound A j (sp j) (norm j)
  have heavy : ∀ i ∈ R, B < ∑ j ∈ S, |A i j| := by
    intro i hi
    have u : (i,true) ∈ Cube.labels A B S x := (mem_filter.mp hi).2
    exact Cube.heavy A B S x i u ((Cube.bm (i,true) (Cube.labels A B S x)).mp
      (by rw [← sym]; exact u))
  have non : R.Nonempty := card_pos.mp ((card_pos.mpr ne).trans_le large)
  have bound : (#S : ℝ) * (2 - B) ≤ 1/16 := by
    by_cases t : 0 ≤ 2-B
    · exact (mul_le_mul_of_nonneg_right (by exact_mod_cast card_le_univ S) t).trans budget
    · exact (mul_nonpos_of_nonneg_of_nonpos (Nat.cast_nonneg _) (le_of_not_ge t)).trans (by norm_num)
  have sub : (∑ i ∈ R, ∑ j ∈ S, |A i j|) ≤ ∑ j ∈ S, ∑ i, |A i j| := by
    rw [sum_comm]
    exact sum_le_sum fun _ _ =>
      sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun _ _ _ => abs_nonneg _)
  have card : (#S : ℝ) * B ≤ (#R : ℝ) * B :=
    mul_le_mul_of_nonneg_right (by exact_mod_cast large) (by linarith)
  have total : (∑ j ∈ S, cost A j) = (#S : ℝ) * 2 - ∑ j ∈ S, ∑ i, |A i j| := by
    simp only [cost,sum_sub_distrib,sum_const,nsmul_eq_mul]
  have small : ∑ j ∈ S, cost A j < 1/16 := by
    have t := sum_lt_sum_of_nonempty non heavy
    rw [sum_const,nsmul_eq_mul] at t
    linarith
  obtain ⟨eq,rows,cols⟩ := regular A S R large sp (fun i hi =>
    sparse_row A S i p small (lo.trans_lt (heavy i hi)))
  obtain ⟨s,g⟩ := colors S R ne eq rows cols
  refine Cube.impossible A B S x fail sym ?_ s g
  intro i hi k hk nz
  have point : 1/4 ≤ |A i k| := by
    have h := ((p k).2 i nz).trans_lt ((single_le_sum (f := cost A)
      (fun j _ => (p j).1) hk).trans_lt small)
    nlinarith [sq_nonneg (|A i k| - 1/4)]
  have t := single_le_sum (f := fun r => (∑ j ∈ S, |A r j|) - B)
    (fun r hr => sub_nonneg.mpr (heavy r hr).le) hi
  rw [sum_sub_distrib,sum_const,nsmul_eq_mul] at t
  have z := sum_nonneg (s := S) (f := cost A) (fun j _ => (p j).1)
  linarith
end
end Corner
#print axioms Corner.finite_gap
