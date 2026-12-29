import Carrier
import Three
import Mathlib.Analysis.Real.Sqrt
namespace Cube
open Finset Function
noncomputable section
variable {I J : Type} [Fintype I] [Fintype J]

def load (A : I → J → ℝ) (x : J → Bool) (i : I) :=
  ∑ j, if x j then A i j else -A i j

def bad (B t : ℝ) (b : Bool) := if b then B < t else t < -B

variable (A : I → J → ℝ) (B : ℝ)
open scoped Classical in
def labels (S : Finset J) (x : J → Bool) : Sim I :=
  univ.filter fun a => ∃ y : J → Bool, (∀ j, j ∉ S → y j = x j) ∧ bad B (load A y a.1) a.2

lemma mem (S : Finset J) (x : J → Bool) (a : L I) :
    a ∈ labels A B S x ↔ ∃ y, (∀ j, j ∉ S → y j = x j) ∧ bad B (load A y a.1) a.2 := by
  classical
  simp only [labels,mem_filter,mem_univ,true_and]

omit [Fintype I] in
lemma negLoad (x : J → Bool) (i : I) : load A (rev x) i = -load A x i := by
  unfold load
  rw [← sum_neg_distrib]
  apply sum_congr rfl
  intro j _
  cases p : x j <;> simp [rev,p]

lemma symmLabels [DecidableEq I] (S : Finset J) (x : J → Bool) :
    labels A B S (rev x) = bar (labels A B S x) := by
  ext a
  rw [bm,mem,mem]
  constructor
  · rintro ⟨y,h,t⟩
    refine ⟨rev y,fun j hj => by simp [rev,h j hj],?_⟩
    change bad B (load A (rev y) a.1) (!a.2)
    rw [negLoad]
    cases e : a.2 <;> simp [bad,e] at t ⊢ <;> linarith
  rintro ⟨y,h,t⟩
  refine ⟨rev y,fun j hj => by simp [rev,h j hj],?_⟩
  change bad B (load A y a.1) (!a.2) at t
  rw [negLoad]
  cases e : a.2 <;> simp [bad,e] at t ⊢ <;> linarith

lemma heavy (S : Finset J) (x : J → Bool) (i : I)
    (a : (i,true) ∈ labels A B S x) (b : (i,false) ∈ labels A B S x) :
    B < ∑ j ∈ S, |A i j| := by
  classical
  obtain ⟨y,hy,p⟩ := (mem _ _ _ _ _).mp a
  obtain ⟨z,hz,q⟩ := (mem _ _ _ _ _).mp b
  change B < load A y i at p
  change load A z i < -B at q
  have e : load A y i - load A z i ≤ 2 * ∑ j ∈ S, |A i j| := by
    unfold load
    rw [← sum_sub_distrib,mul_sum]
    refine le_trans (le_of_eq (sum_subset (subset_univ S) ?_).symm) ?_
    · intro j _ n
      rw [hy j n,hz j n,sub_self]
    apply sum_le_sum
    intro j _
    split <;> split <;> linarith [le_abs_self (A i j),neg_le_abs (A i j)]
  linarith

theorem absoluteColumn (pos : 0 ≤ B) (col : ∀ j, ∑ i, |A i j| ≤ B) :
    ∃ x : J → Bool, ∀ i, |load A x i| ≤ B := by
  classical
  by_cases hI : Nonempty I
  case neg => exact ⟨fun _ => true,fun i => (hI ⟨i⟩).elim⟩
  by_cases hJ : Nonempty J
  case neg =>
    have : IsEmpty J := not_nonempty_iff.mp hJ
    exact ⟨fun _ => true,fun i => by simpa [load] using pos⟩
  by_contra! h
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
    have m : T.image Prod.fst ⊆ Three.live A B S := by
      intro i hi
      obtain ⟨⟨k,b⟩,p,rfl⟩ := mem_image.mp hi
      have u := sub p
      have v := (bm (k,b) (labels A B S x)).mp (by rw [← e]; exact u)
      refine mem_filter.mpr ⟨mem_univ _,?_⟩
      cases b
      · exact heavy _ _ _ _ _ v u
      · exact heavy _ _ _ _ _ u v
    rw [← card_image_iff.mpr inj]
    exact (card_le_card m).trans_lt (Three.small A B col S ne)

theorem threeSparse (pos : 0 ≤ B) (sq : B^2 = 3)
    (sparse : ∀ j, #{i | A i j ≠ 0} ≤ 3) (norm : ∀ j, ∑ i, (A i j)^2 ≤ 1) :
    ∃ x : J → Bool, ∀ i, |∑ j, (if x j then A i j else -A i j)| ≤ B :=
  absoluteColumn A B pos fun j => Three.budget B (fun i => A i j) pos sq (sparse j) (norm j)

/-- A constant works for every order and every three-sparse matrix precisely
when it is at least the positive square root of three. -/
theorem sharp (R : ℝ) :
    (∀ (X Y : Type) [Fintype X] [Fintype Y] (M : X → Y → ℝ),
      (∀ j, #{i | M i j ≠ 0} ≤ 3) →
      (∀ j, ∑ i, (M i j)^2 ≤ 1) →
      ∃ s : Y → Bool, ∀ i, |∑ j, (if s j then M i j else -M i j)| ≤ R) ↔
    Real.sqrt 3 ≤ R := by
  let b := Real.sqrt 3
  have p : 0 ≤ b := Real.sqrt_nonneg _
  have e : b^2 = 3 := Real.sq_sqrt (by norm_num)
  constructor
  · intro h
    obtain ⟨s,v⟩ := h (Fin 7) (Fin 7) (Three.plane b)
      (fun j => (Three.planeUnit b e j).1) (fun j => (Three.planeUnit b e j).2.le)
    let y := fun j => if s j then (1 : ℝ) else -1
    obtain ⟨i,q⟩ := Three.planeLower b p y (by intro j; unfold y; split <;> simp)
    have a : ∑ j, Three.plane b i j*y j =
        ∑ j, (if s j then Three.plane b i j else -Three.plane b i j) := by
      apply sum_congr rfl
      intro j _
      unfold y
      split <;> simp
    rw [a] at q
    exact q.symm.trans_le (v i)
  · intro h X Y _ _ M sp u
    obtain ⟨s,v⟩ := threeSparse M b p e sp u
    exact ⟨s,fun i => (v i).trans h⟩

end
end Cube
#print axioms Cube.noCover
#print axioms Cube.absoluteColumn
#print axioms Cube.threeSparse

#print axioms Cube.sharp
