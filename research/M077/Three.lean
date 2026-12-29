import Floating

/-! Signed cancellation on arbitrary finite matrices. -/
open Finset
namespace Three
noncomputable section
variable {I J : Type} [Fintype I] [Fintype J]
variable (A : I → J → ℝ) (B : ℝ)

def live (S : Finset J) :=
  univ.filter fun i => B < ∑ j ∈ S, |A i j|

omit [Fintype J] in
lemma small (col : ∀ j, ∑ i, |A i j| ≤ B) (S : Finset J) (ne : S.Nonempty) :
    #(live A B S) < #S := by
  obtain ⟨k,hk⟩ := ne
  have ne : S.Nonempty := ⟨k,hk⟩
  have pos : 0 ≤ B := (sum_nonneg fun i _ => abs_nonneg _).trans (col k)
  by_contra! large
  have n : (live A B S).Nonempty := card_pos.mp ((card_pos.mpr ne).trans_le large)
  have e : (#(live A B S) : ℝ)*B < (#S : ℝ)*B := by
    calc
      _ = ∑ _i ∈ live A B S, B := by simp
      _ < ∑ i ∈ live A B S, ∑ j ∈ S, |A i j| :=
        sum_lt_sum_of_nonempty n (fun i hi => (mem_filter.mp hi).2)
      _ = ∑ j ∈ S, ∑ i ∈ live A B S, |A i j| := sum_comm
      _ ≤ ∑ _j ∈ S, B := sum_le_sum fun j _ =>
        (sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun i _ _ => abs_nonneg _)).trans (col j)
      _ = _ := by simp
  exact (not_lt_of_ge (mul_le_mul_of_nonneg_right (by exact_mod_cast large) pos)) e

omit [Fintype J] in
lemma direction (S : Finset J) (small : #(live A B S) < #S) :
    ∃ v : J → ℝ, (∃ j ∈ S, v j ≠ 0) ∧
      ∀ i ∈ live A B S, ∑ j ∈ S, A i j * v j = 0 := by
  classical
  let c : ↥S → ↥(live A B S) → ℝ := fun j i => A i j
  have dep : ¬ LinearIndependent ℝ c := by
    intro k
    have p := k.fintype_card_le_finrank
    rw [Module.finrank_fintype_fun_eq_card, Fintype.card_coe, Fintype.card_coe] at p
    exact (not_le.mpr small) p
  obtain ⟨d,hd,j,hj⟩ := Fintype.not_linearIndependent_iff.mp dep
  let v := fun k => if h : k ∈ S then d ⟨k,h⟩ else 0
  refine ⟨v,⟨j,j.property,by simpa [v] using hj⟩,?_⟩
  intro i hi
  have e := congrFun hd ⟨i,hi⟩
  rw [Finset.sum_apply (M := fun _ : ↥(live A B S) => ℝ)] at e
  rw [← sum_coe_sort]
  simpa [v,c,mul_comm] using e


lemma mixed (S : Finset J) (f : J → ℝ) (z : ∑ j ∈ S, f j = 0)
    (n : ∃ j ∈ S, f j ≠ 0) : ∃ j ∈ S, f j < 0 := by
  by_contra! h
  obtain ⟨j,hj,p⟩ := n
  have g := sum_pos' h ⟨j,hj,lt_of_le_of_ne (h j hj) (Ne.symm p)⟩
  exact g.ne' z

omit [Fintype J] in
theorem cancel (nonneg : 0 ≤ B) (col : ∀ j, ∑ i, |A i j| ≤ B) (S : Finset J) :
    ∃ y : J → ℝ, (∀ j, |y j| = 1) ∧ ∀ i ∈ live A B S,
      (∃ j ∈ S, A i j*y j < 0) ∧ (∃ j ∈ S, 0 < A i j*y j) := by
  classical
  induction S using Finset.strongInductionOn with
  | _ S ih =>
    by_cases ne : S.Nonempty
    case neg =>
      refine ⟨fun _ => 1,fun _ => abs_one,fun i hi => ?_⟩
      have t := (mem_filter.mp hi).2
      rw [not_nonempty_iff_eq_empty.mp ne,sum_empty] at t
      -- The bound is needed even for an empty set.
      exact False.elim ((not_lt_of_ge nonneg) t)
    obtain ⟨v,⟨k,hk,n⟩,zero⟩ := direction A B S (small A B col S ne)
    let T := S.filter fun j => v j = 0
    have sub : T ⊂ S := ⟨filter_subset _ _,fun h => n (mem_filter.mp (h hk)).2⟩
    obtain ⟨w,hw,q⟩ := ih T sub
    let y := fun j => if v j = 0 then w j else if 0 < v j then (1 : ℝ) else -1
    refine ⟨y,fun j => by unfold y; split; exact hw j; split <;> simp,?_⟩
    intro i hi
    by_cases nz : ∃ j ∈ S, A i j*v j ≠ 0
    · obtain ⟨j,hj,a⟩ := mixed S _ (zero i hi) nz
      have p : ∃ j ∈ S, -(A i j*v j) ≠ 0 := by simpa using nz
      obtain ⟨l,hl,b⟩ := mixed S (fun j => -(A i j*v j))
        (by rw [sum_neg_distrib,zero i hi,neg_zero]) p
      have fact : ∀ j, A i j*v j = A i j*y j*|v j| := by
        intro r
        unfold y
        split
        next e => simp [e]
        split
        next e => simp [abs_of_pos e]
        next e => simp [abs_of_nonpos (le_of_not_gt e)]
      rw [fact j] at a
      rw [fact l,neg_neg_iff_pos] at b
      exact ⟨⟨j,hj,lt_of_not_ge fun g => (not_lt_of_ge (mul_nonneg g (abs_nonneg _))) a⟩,
        ⟨l,hl,lt_of_not_ge fun g => (not_lt_of_ge (mul_nonpos_of_nonpos_of_nonneg g (abs_nonneg _))) b⟩⟩
    · have e : ∑ j ∈ T, |A i j| = ∑ j ∈ S, |A i j| := by
        apply sum_subset sub.1
        intro j hj nj
        have t : v j ≠ 0 := fun g => nj (mem_filter.mpr ⟨hj,g⟩)
        exact abs_eq_zero.mpr (by by_contra r; exact nz ⟨j,hj,mul_ne_zero r t⟩)
      obtain ⟨⟨j,hj,a⟩,⟨l,hl,b⟩⟩ := q i (mem_filter.mpr ⟨mem_univ _,by rw [e]; exact (mem_filter.mp hi).2⟩)
      exact ⟨⟨j,sub.1 hj,by simpa [y,(mem_filter.mp hj).2] using a⟩,
        ⟨l,sub.1 hl,by simpa [y,(mem_filter.mp hl).2] using b⟩⟩

end
end Three
#print axioms Three.cancel
