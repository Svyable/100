import Four
open scoped Classical
open Finset Function
noncomputable section
namespace Cube
variable {I J : Type} [Fintype I] [Fintype J]
variable (A : I → J → ℝ) (B : ℝ)

def paired (S : Finset J) (x : J → Bool) : Finset I := by
  classical
  exact univ.filter fun i => (i,true) ∈ labels A B S x

lemma face (pos : 0 ≤ B) (fail : ∀ x, ∃ i, B < |load A x i|) :
    ∃ (S : Finset J) (x : J → Bool), S.Nonempty ∧
      labels A B S x = bar (labels A B S x) ∧ #S ≤ #(paired A B S x) := by
  classical
  have hI : Nonempty I := ⟨(fail (fun _ => true)).choose⟩
  have hJ : Nonempty J := by
    by_contra h
    have : IsEmpty J := not_nonempty_iff.mp h
    obtain ⟨i,hb⟩ := fail (fun _ => true)
    exact pos.not_gt (by simpa [load] using hb)
  by_contra! small
  have h := fail
  apply (noCover (I := I) (J := J)).false
  refine ⟨labels A B,?_,symmLabels _ _,?_,?_,?_⟩
  · intro S x y e
    ext a
    rw [mem,mem]
    exact ⟨fun ⟨w,p,q⟩ => ⟨w,fun j hj => (p j hj).trans (e j hj),q⟩,
      fun ⟨w,p,q⟩ => ⟨w,fun j hj => (p j hj).trans (e j hj).symm,q⟩⟩
  · intro S x j hj b a ha
    obtain ⟨w,p,q⟩ := (mem _ _ _ _ _).mp ha
    refine (mem _ _ _ _ _).mpr ⟨w,?_,q⟩
    intro k hk
    have n : k ≠ j := by intro t; subst k; exact hk hj
    exact (p k (fun g => hk (mem_erase.mp g).2)).trans (update_of_ne n _ _)
  · intro x e
    obtain ⟨i,t⟩ := h x
    have l : ∃ b, (i,b) ∈ labels A B ∅ x := by
      rcases lt_abs.mp t with g|g
      · exact ⟨true,(mem _ _ _ _ _).mpr ⟨x,fun _ _ => rfl,g⟩⟩
      · exact ⟨false,(mem _ _ _ _ _).mpr ⟨x,fun _ _ => rfl,show load A x i < -B by linarith⟩⟩
    obtain ⟨b,u⟩ := l
    have v := (bm (i,b) (labels A B ∅ x)).mp (by rw [← e]; exact u)
    have g : B < ∑ j ∈ (∅ : Finset J), |A i j| := by
      cases b
      · exact heavy _ _ _ _ _ v u
      · exact heavy _ _ _ _ _ u v
    rw [sum_empty] at g
    exact pos.not_gt g
  · intro S x ne e T sub okT
    have inj : Set.InjOn Prod.fst (↑T : Set (L I)) := by
      rintro ⟨i,b⟩ p ⟨k,d'⟩ q r
      change i = k at r
      subst k
      cases b <;> cases d'
      · rfl
      · exact (okT _ p q).elim
      · exact (okT _ p q).elim
      · rfl
    have m : T.image Prod.fst ⊆ paired A B S x := by
      intro i hi
      obtain ⟨⟨k,b⟩,p,rfl⟩ := mem_image.mp hi
      have u := sub p
      have v := (bm (k,b) (labels A B S x)).mp (by rw [← e]; exact u)
      refine mem_filter.mpr ⟨mem_univ _,?_⟩
      cases b
      · exact v
      · exact u
    rw [← card_image_iff.mpr inj]
    exact (card_le_card m).trans_lt (small S x ne e)

def term (a : ℝ) (b : Bool) := if b then a else -a

omit [Fintype I] in
lemma omitOne (S : Finset J) (y z : J → Bool) (i : I)
    (out : ∀ j, j ∉ S → y j = z j)
    (p : B < load A y i) (q : load A z i < -B)
    (k : J) (hk : k ∈ S) (low : term (A i k) (y k) ≤ term (A i k) (z k)) :
    B < (∑ j ∈ S, |A i j|) - |A i k| := by
  classical
  let f := fun j => term (A i j) (y j) - term (A i j) (z j)
  have e : load A y i - load A z i = ∑ j ∈ S, f j := by
    unfold load
    rw [← sum_sub_distrib]
    symm
    apply sum_subset (subset_univ S)
    intro j _ n
    simp [f,out j n]
  have r : ∑ j ∈ S.erase k, f j ≤ 2 * ∑ j ∈ S.erase k, |A i j| := by
    rw [mul_sum]
    apply sum_le_sum
    intro j _
    unfold f term
    split <;> split <;> linarith [le_abs_self (A i j),neg_le_abs (A i j)]
  have l : f k ≤ 0 := sub_nonpos.mpr low
  linarith [sum_erase_add _ f hk,sum_erase_add _ (fun j => |A i j|) hk]

def Mixed (S : Finset J) (s : J → Bool) (i : I) :=
  (∃ j ∈ S, term (A i j) (s j) < 0) ∧ (∃ j ∈ S, 0 < term (A i j) (s j))

lemma impossible (S : Finset J) (x : J → Bool) (fail : ∀ y, ∃ i, B < |load A y i|)
    (sym : labels A B S x = bar (labels A B S x))
    (tight : ∀ i ∈ paired A B S x, ∀ k ∈ S, A i k ≠ 0 →
      (∑ j ∈ S, |A i j|) - |A i k| ≤ B)
    (s : J → Bool) (good : ∀ i ∈ paired A B S x, Mixed A S s i) : False := by
  classical
  let y := fun j => if j ∈ S then s j else x j
  have hy : ∀ j, j ∉ S → y j = x j := fun j h => ite_eq_right h
  obtain ⟨i,hi⟩ := fail y
  have u : (i,true) ∈ labels A B S x := by
    rcases lt_abs.mp hi with p|p
    · exact (mem _ _ _ _ _).mpr ⟨y,hy,p⟩
    · have t : (i,false) ∈ labels A B S x :=
        (mem _ _ _ _ _).mpr ⟨y,hy,show load A y i < -B by linarith⟩
      exact (bm (i,false) (labels A B S x)).mp (by rw [← sym]; exact t)
  have v : (i,false) ∈ labels A B S x :=
    (bm (i,true) (labels A B S x)).mp (by rw [← sym]; exact u)
  have h : i ∈ paired A B S x := mem_filter.mpr ⟨mem_univ _,u⟩
  obtain ⟨⟨j,hj,a⟩,⟨k,hk,b⟩⟩ := good i h
  rcases lt_abs.mp hi with p|p
  · obtain ⟨z,hz,q⟩ := (mem _ _ _ _ _).mp v
    have nz : A i j ≠ 0 := by intro t; simp [t,term] at a
    apply (tight i h j hj nz).not_gt
    apply omitOne A B S y z i (fun r n => (hy r n).trans (hz r n).symm) p q j hj
    simp only [y,ite_eq_left hj]
    unfold term at a ⊢
    cases t : s j <;> cases z j <;> simp [t] at a ⊢ <;> linarith
  · obtain ⟨z,hz,q⟩ := (mem _ _ _ _ _).mp u
    have nz : A i k ≠ 0 := by intro t; simp [t,term] at b
    apply (tight i h k hk nz).not_gt
    apply omitOne A B S z y i (fun r n => (hz r n).trans (hy r n).symm) q (by linarith) k hk
    simp only [y,ite_eq_left hk]
    unfold term at b ⊢
    cases t : s k <;> cases z k <;> simp [t] at b ⊢ <;> linarith
end Cube
end
