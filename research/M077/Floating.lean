import Hub
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.LinearAlgebra.Dimension.Finite
import Mathlib.Combinatorics.Hall.Finite
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.FieldSimp

open Finset
noncomputable section
namespace Floating
variable {I J : Type} [Fintype I]
variable (A : I → J → ℝ)

def sparse := ∀ j, #{i | A i j ≠ 0} ≤ 2
def supp (S : Finset J) (i : I) := S.filter fun j => A i j ≠ 0
def dense (S : Finset J) := univ.filter fun i => 2 ≤ #(supp A S i)

lemma count (h : sparse A) (D : Finset I) (S : Finset J) :
    ∑ i ∈ D, #(supp A S i) ≤ #S * 2 := by
  calc
    _ = ∑ i ∈ D, ∑ j ∈ S, if A i j ≠ 0 then 1 else 0 := by simp only [supp, ← sum_filter, sum_const, smul_eq_mul, mul_one]
    _ = ∑ j ∈ S, #(D.filter fun i => A i j ≠ 0) := by rw [sum_comm]; simp only [← sum_filter, sum_const, smul_eq_mul, mul_one]
    _ ≤ ∑ _j ∈ S, 2 := sum_le_sum fun j _ => (card_le_card
      (filter_subset_filter _ (subset_univ D))).trans (h j)
    _ = _ := by simp

lemma hall (h : sparse A) (S : Finset J) :
    ∃ f : ↥(dense A S) → J, Function.Injective f ∧ ∀ i : ↥(dense A S), f i ∈ supp A S i := by
  classical
  apply (Finset.all_card_le_biUnion_card_iff_existsInjective' (fun i : ↥(dense A S) =>
    supp A S i.val)).mp
  intro d
  let T := d.biUnion (fun i => supp A S i.val)
  let D := d.image (fun i => i.val)
  have hd : #D = #d := card_image_of_injective _ Subtype.val_injective
  have low : #D * 2 ≤ ∑ i ∈ D, #(supp A T i) := by
    rw [← smul_eq_mul, ← sum_const]
    apply sum_le_sum
    intro i hi
    obtain ⟨a,ha,rfl⟩ := mem_image.mp hi
    apply le_trans (mem_filter.mp a.property).2
    apply card_le_card
    intro j hj
    exact mem_filter.mpr ⟨mem_biUnion.mpr ⟨a,ha,hj⟩,(mem_filter.mp hj).2⟩
  have k := low.trans (count A h D T)
  rw [hd] at k
  change #d ≤ #T
  omega

lemma pairs (h : sparse A) (S : Finset J) (large : #S ≤ #(dense A S))
    (i : I) (hi : i ∈ dense A S) : #(supp A S i) = 2 := by
  have m : ∀ j ∈ dense A S, 2 ≤ #(supp A S j) := fun _ hj => (mem_filter.mp hj).2
  by_contra ne
  have q := sum_lt_sum (s := dense A S) (f := fun _ => 2) (g := fun j => #(supp A S j))
    m ⟨i,hi,lt_of_le_of_ne (m i hi) (Ne.symm ne)⟩
  simp only [sum_const,smul_eq_mul] at q
  have k := count A h (dense A S) S
  omega

lemma direction (S : Finset J) (small : #(dense A S) < #S) :
    ∃ v : J → ℝ, (∃ j ∈ S, v j ≠ 0) ∧
      ∀ i ∈ dense A S, ∑ j ∈ S, A i j * v j = 0 := by
  classical
  let c : ↥S → ↥(dense A S) → ℝ := fun j i => A i j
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
  rw [Finset.sum_apply (M := fun _ : ↥(dense A S) => ℝ)] at e
  rw [← sum_coe_sort]
  simpa [v,c,mul_comm] using e

def stop (x v : ℝ) := if 0 < v then (1-x)/v else (-1-x)/v

lemma stop_rule {x v : ℝ} (hx : |x| < 1) (hv : v ≠ 0) :
    0 < stop x v ∧ |x + stop x v * v| = 1 ∧
    ∀ t, 0 ≤ t → t ≤ stop x v → |x+t*v| ≤ 1 := by
  rw [abs_lt] at hx
  unfold stop
  split
  next h =>
    refine ⟨div_pos (by linarith) h,?_,?_⟩
    · rw [div_mul_cancel₀ _ hv]; ring_nf; simp
    · intro t ht e
      rw [le_div_iff₀ h] at e
      rw [abs_le]
      constructor <;> linarith [mul_nonneg ht h.le]
  next h =>
    have neg : v < 0 := lt_of_le_of_ne (le_of_not_gt h) hv
    refine ⟨div_pos_of_neg_of_neg (by linarith) neg,?_,?_⟩
    · rw [div_mul_cancel₀ _ hv]; ring_nf; simp
    · intro t ht e
      rw [le_div_iff_of_neg neg] at e
      rw [abs_le]
      constructor <;> linarith [mul_nonpos_of_nonneg_of_nonpos ht neg.le]

lemma move (S : Finset J) (small : #(dense A S) < #S)
    (x : J → ℝ) (hx : ∀ j ∈ S, |x j| < 1) :
    ∃ y : J → ℝ, (∀ j ∈ S, |y j| ≤ 1) ∧ (∃ j ∈ S, |y j| = 1) ∧
      ∀ i ∈ dense A S, ∑ j ∈ S, A i j * (y j - x j) = 0 := by
  obtain ⟨v,⟨j,hj,n⟩,q⟩ := direction A S small
  obtain ⟨k,hk,m⟩ := exists_min_image (S.filter fun i => v i ≠ 0)
    (fun i => stop (x i) (v i)) ⟨j,mem_filter.mpr ⟨hj,n⟩⟩
  obtain ⟨a,b⟩ := mem_filter.mp hk
  obtain ⟨p,d,_⟩ := stop_rule (hx k a) b
  let t := stop (x k) (v k)
  refine ⟨fun i => x i + t * v i,?_,⟨k,a,d⟩,?_⟩
  · intro i hi
    by_cases e : v i = 0
    · simpa [e] using (hx i hi).le
    · exact (stop_rule (hx i hi) e).2.2 t p.le (m i (mem_filter.mpr ⟨hi,e⟩))
  · intro i hi
    calc
      _ = t * ∑ j ∈ S, A i j * v j := by
        rw [mul_sum]
        apply sum_congr rfl
        intro j _
        ring
      _ = 0 := by rw [q i hi,mul_zero]

lemma guardPair {a b x y M : ℝ} (ha : |a| ≤ M) (hb : |b| ≤ M)
    (hx : |x| ≤ 1) (hy : |y| ≤ 1) :
    ∃ s : ℝ, |s| = 1 ∧ ∀ t : ℝ, |t| = 1 → |a*(s-x) + b*(t-y)| ≤ 2*M := by
  let z := a*x+b*y
  have dz : |z| ≤ |a| + M := by
    apply (abs_add_le _ _).trans
    rw [abs_mul,abs_mul]
    nlinarith [abs_nonneg a,abs_nonneg b]
  have choose : ∃ s : ℝ, |s| = 1 ∧ |a*s-z| ≤ M := by
    rw [abs_le] at dz
    rcases le_total 0 a with h|h <;> rcases le_total 0 z with k|k
    · rw [abs_of_nonneg h] at dz ha
      exact ⟨1,abs_one,abs_le.mpr (by constructor <;> linarith)⟩
    · rw [abs_of_nonneg h] at dz ha
      exact ⟨-1,by simp,abs_le.mpr (by constructor <;> linarith)⟩
    · rw [abs_of_nonpos h] at dz ha
      exact ⟨-1,by simp,abs_le.mpr (by constructor <;> linarith)⟩
    · rw [abs_of_nonpos h] at dz ha
      exact ⟨1,abs_one,abs_le.mpr (by constructor <;> linarith)⟩
  obtain ⟨s,p,q⟩ := choose
  refine ⟨s,p,fun t ht => ?_⟩
  rw [show a*(s-x) + b*(t-y) = (a*s-z)+b*t by unfold z; ring]
  apply (abs_add_le _ _).trans
  rw [abs_mul,ht,mul_one]
  linarith

def err (S : Finset J) (x y : J → ℝ) (i : I) :=
  ∑ j ∈ S, A i j * (y j - x j)

omit [Fintype I] in
lemma restrictErr (S : Finset J) (x y : J → ℝ) (i : I) :
    err A S x y i = err A (supp A S i) x y i := by
  symm
  apply sum_subset (filter_subset _ _)
  intro j hj n
  have k : A i j = 0 := by by_contra g; exact n (mem_filter.mpr ⟨hj,g⟩)
  rw [k,zero_mul]

variable {M : I → ℝ}
lemma sparseRow (S : Finset J) (i : I) (h : i ∉ dense A S)
    (hm : 0 ≤ M i) (ha : ∀ j, |A i j| ≤ M i)
    (x y : J → ℝ) (hx : ∀ j ∈ S, |x j| ≤ 1) (hy : ∀ j ∈ S, |y j| = 1) :
    |err A S x y i| ≤ 2 * M i := by
  rw [restrictErr]
  have c : #(supp A S i) < 2 := by simpa [dense] using h
  by_cases e : #(supp A S i) = 0
  · simp [err,card_eq_zero.mp e,hm]
  obtain ⟨j,hj⟩ := card_eq_one.mp (show #(supp A S i) = 1 by omega)
  have m : j ∈ S := (mem_filter.mp (show j ∈ supp A S i by rw [hj]; simp)).1
  rw [hj,err,sum_singleton,abs_mul]
  have p := abs_sub (y j) (x j)
  nlinarith [hy j m,hx j m,abs_nonneg (A i j),ha j]

lemma protect (h : sparse A) (ha : ∀ i j, |A i j| ≤ M i)
    (S : Finset J) (large : #S ≤ #(dense A S))
    (x : J → ℝ) (hx : ∀ j ∈ S, |x j| ≤ 1)
    (i : ↥(dense A S)) (j : J) (hj : j ∈ supp A S i) :
    ∃ s : ℝ, |s| = 1 ∧ ∀ y : J → ℝ, (∀ k ∈ S, |y k| = 1) → y j = s →
      |err A S x y i| ≤ 2 * M i := by
  classical
  have two := pairs A h S large i i.property
  obtain ⟨k,ek⟩ := card_eq_one.mp (show #((supp A S i).erase j) = 1 by
    rw [card_erase_of_mem hj,two])
  have hk : k ∈ (supp A S i).erase j := by simp [ek]
  obtain ⟨ne,m⟩ := mem_erase.mp hk
  have a := (mem_filter.mp hj).1
  have b := (mem_filter.mp m).1
  obtain ⟨s,p,q⟩ := guardPair (ha i j) (ha i k) (hx j a) (hx k b)
  refine ⟨s,p,fun y hy e => ?_⟩
  have eq : supp A S i = {j,k} := by rw [← insert_erase hj,ek]
  rw [restrictErr,eq,err,sum_insert (by simp [Ne.symm ne]),sum_singleton,e]
  exact q _ (hy k b)

lemma terminal (h : sparse A) (hm : ∀ i, 0 ≤ M i) (ha : ∀ i j, |A i j| ≤ M i)
    (S : Finset J) (large : #S ≤ #(dense A S))
    (x : J → ℝ) (hx : ∀ j ∈ S, |x j| ≤ 1) :
    ∃ y : J → ℝ, (∀ j ∈ S, |y j| = 1) ∧ ∀ i, |err A S x y i| ≤ 2 * M i := by
  classical
  obtain ⟨f,inj,g⟩ := hall A h S
  choose s p q using fun i => protect A h ha S large x hx i (f i) (g i)
  let y := fun j => if k : ∃ i, f i = j then s k.choose else 1
  have hy : ∀ j ∈ S, |y j| = 1 := by
    intro j _
    unfold y
    split
    · exact p _
    · exact abs_one
  refine ⟨y,hy,fun i => ?_⟩
  by_cases d : i ∈ dense A S
  · let a : ↥(dense A S) := ⟨i,d⟩
    apply q a y hy
    have k : ∃ b, f b = f a := ⟨a,rfl⟩
    change y (f a) = s a
    unfold y
    rw [dite_eq_left k,inj k.choose_spec]
  · exact sparseRow A S i d (hm i) (ha i) x y hx hy

/-- Starting in the open cube, round all variables on S. -/
theorem roundOpen (h : sparse A) (hm : ∀ i, 0 ≤ M i) (ha : ∀ i j, |A i j| ≤ M i)
    (S : Finset J) (x : J → ℝ) (hx : ∀ j ∈ S, |x j| < 1) :
    ∃ y : J → ℝ, (∀ j ∈ S, |y j| = 1) ∧ ∀ i, |err A S x y i| ≤ 2 * M i := by
  classical
  induction S using Finset.strongInductionOn generalizing x with
  | _ S ih =>
    have le : ∀ j ∈ S, |x j| ≤ 1 := fun j hj => (hx j hj).le
    by_cases c : #S ≤ #(dense A S)
    · exact terminal A h hm ha S c x le
    obtain ⟨z,hz,⟨k,hk,ek⟩,e⟩ := move A S (lt_of_not_ge c) x hx
    let T := S.filter fun j => |z j| < 1
    have st : T ⊂ S := by
      refine ⟨filter_subset _ _,fun g => ?_⟩
      exact (mem_filter.mp (g hk)).2.ne ek
    obtain ⟨w,p,q⟩ := ih T st z (fun _ m => (mem_filter.mp m).2)
    let y := fun j => if j ∈ T then w j else z j
    have hy : ∀ j ∈ S, |y j| = 1 := by
      intro j hj
      unfold y
      split
      next a => exact p j a
      next a => exact le_antisymm (hz j hj) (le_of_not_gt (fun t => a (mem_filter.mpr ⟨hj,t⟩)))
    refine ⟨y,hy,fun i => ?_⟩
    by_cases d : i ∈ dense A S
    · have eq : err A S x y i = err A T z w i := by
        calc
          _ = err A S z y i + ∑ j ∈ S, A i j * (z j - x j) := by
            unfold err
            rw [← sum_add_distrib]
            apply sum_congr rfl
            intro j _
            ring
          _ = err A S z y i := by rw [e i d,add_zero]
          _ = err A T z y i := by
            symm
            apply sum_subset st.1
            intro j _ n
            simp [y,n]
          _ = err A T z w i := sum_congr rfl fun j m => by simp [y,m]
      rw [eq]
      exact q i
    · exact sparseRow A S i d (hm i) (ha i) x y le hy

variable [Fintype J]

/-- No support decomposition is assumed. Each row gets its own cap. -/
theorem signing (h : sparse A) (hm : ∀ i, 0 ≤ M i) (ha : ∀ i j, |A i j| ≤ M i) :
    ∃ y : J → ℝ, (∀ j, y j = 1 ∨ y j = -1) ∧
      ∀ i, |∑ j, A i j * y j| ≤ 2 * M i := by
  obtain ⟨y,p,q⟩ := roundOpen A h hm ha univ (fun _ => 0) (by simp)
  refine ⟨y,fun j => ?_,fun i => by simpa [err] using q i⟩
  rcases le_total 0 (y j) with a|a
  · left; simpa [abs_of_nonneg a] using p j (mem_univ _)
  · right; have e := p j (mem_univ _); rw [abs_of_nonpos a] at e; linarith

/-- Lower only the unique entry above half the row budget, if it exists. -/
lemma cap (a : J → ℝ) (B : ℝ) (hb : 0 ≤ B)
    (one : ∀ j, |a j| ≤ B)
    (two : ∀ j k, j ≠ k → |a j| + |a k| ≤ B) :
    ∃ m : ℝ, ∃ c : J → ℝ, 0 ≤ m ∧ (∀ j, |c j| ≤ m) ∧
      (∀ j, c j ≠ 0 → a j ≠ 0) ∧
      ∀ y : J → ℝ, (∀ j, y j = 1 ∨ y j = -1) →
        |∑ j, c j * y j| ≤ 2*m → |∑ j, a j * y j| ≤ B := by
  classical
  by_cases h : ∀ j, |a j| ≤ B/2
  · exact ⟨B/2,a,by linarith,h,fun _ e => e,fun y _ g => by linarith⟩
  push Not at h
  obtain ⟨k,e⟩ := h
  let m := B - |a k|
  have hm : 0 ≤ m := sub_nonneg.mpr (one k)
  have mk : m ≤ |a k| := by unfold m; linarith
  let z := if 0 ≤ a k then m else -m
  have hz : |z| = m ∧ |a k - z| = |a k| - m := by
    unfold z
    split
    next p =>
      rw [abs_of_nonneg p] at mk ⊢
      exact ⟨abs_of_nonneg hm,abs_of_nonneg (sub_nonneg.mpr mk)⟩
    next p =>
      have n := le_of_not_ge p
      rw [abs_of_nonpos n] at mk ⊢
      rw [abs_neg,abs_of_nonneg hm,abs_of_nonpos (show a k - -m ≤ 0 by linarith)]
      exact ⟨rfl,by ring⟩
  let c := fun j => if j = k then z else a j
  refine ⟨m,c,hm,?_,?_,?_⟩
  · intro j
    unfold c
    split
    · exact hz.1.le
    next p => unfold m; linarith [two j k p]
  · intro j n
    by_cases p : j = k
    · subst j; exact abs_pos.mp (by linarith)
    · simpa [c,p] using n
  · intro y ys g
    have d : (∑ j, a j * y j) - ∑ j, c j * y j = (a k - z) * y k := by
      rw [← sum_sub_distrib,sum_eq_single k]
      · simp [c,sub_mul]
      · intro j _ jk; simp [c,jk]
      · simp
    have v : |y k| = 1 := by rcases ys k with f|f <;> simp [f]
    rw [sub_eq_iff_eq_add.mp d]
    apply (abs_add_le _ _).trans
    rw [abs_mul,v,mul_one,hz.2]
    unfold m at *
    linarith

theorem twoLargest (h : sparse A) (B : I → ℝ) (hb : ∀ i, 0 ≤ B i)
    (one : ∀ i j, |A i j| ≤ B i)
    (two : ∀ i j k, j ≠ k → |A i j| + |A i k| ≤ B i) :
    ∃ y : J → ℝ, (∀ j, y j = 1 ∨ y j = -1) ∧
      ∀ i, |∑ j, A i j * y j| ≤ B i := by
  choose m C p q r d using fun i => cap (A i) (B i) (hb i) (one i) (two i)
  have hc : sparse C := by
    intro j
    apply le_trans _ (h j)
    apply card_le_card
    intro i e
    exact mem_filter.mpr ⟨mem_univ _,r i j (mem_filter.mp e).2⟩
  obtain ⟨y,hy,k⟩ := signing C hc p q
  exact ⟨y,hy,fun i => d i y hy (k i)⟩

/-- A general signed core with no restrictions on its topology can now
seed the previously proved cycle extension theorem. -/
theorem coreLayers (h : sparse A) {B : ℝ} (hb : 0 ≤ B) (sq : B^2 = 2)
    (one : ∀ i j, |A i j| ≤ B)
    (two : ∀ i j k, j ≠ k → |A i j| + |A i k| ≤ B)
    (ls : List (Hub.Layer I ℝ)) (good : ∀ l ∈ ls, Hub.good l) :
    ∃ y : J → ℝ, (∀ j, y j = 1 ∨ y j = -1) ∧
      Hub.bounded B (fun i => ∑ j, A i j * y j) ∧
      ∃ g, Hub.extend B (fun i => ∑ j, A i j * y j) ls g ∧ Hub.bounded B g := by
  obtain ⟨y,p,q⟩ := twoLargest A h (fun _ => B) (fun _ => hb) one two
  exact ⟨y,p,q,Hub.network hb sq (f := fun i => ∑ j, A i j * y j) q ls good⟩

/-- At equal endpoint magnitudes the two-row Hadamard pair forces equality. -/
theorem tight {a s t : ℝ} (ha : 0 ≤ a) (p : s = 1 ∨ s = -1) (q : t = 1 ∨ t = -1) :
    max |a*s + a*t| |a*s - a*t| = 2*a := by
  have e : |a+a| = 2*a := by rw [abs_of_nonneg (by linarith : 0 ≤ a+a)]; ring
  have f : |-a + -a| = 2*a := by rw [← neg_add,abs_neg,e]
  rcases p with rfl|rfl <;> rcases q with rfl|rfl <;>
    simp only [mul_one,mul_neg,sub_eq_add_neg,neg_neg,neg_add_cancel,add_neg_cancel,
      abs_zero,e,f] <;> simp [show 0 ≤ 2*a by linarith]

/-- Linear rounding on the closed cube, preserving all integral coordinates. -/
theorem closedCube (h : sparse A) (hm : ∀ i, 0 ≤ M i) (ha : ∀ i j, |A i j| ≤ M i)
    (x : J → ℝ) (hx : ∀ j, |x j| ≤ 1) :
    ∃ y : J → ℝ, (∀ j, |y j| = 1) ∧ (∀ j, |x j| = 1 → y j = x j) ∧
      ∀ i, |∑ j, A i j * (y j - x j)| ≤ 2 * M i := by
  classical
  let S := univ.filter fun j => |x j| < 1
  obtain ⟨w,p,q⟩ := roundOpen A h hm ha S x (fun _ m => (mem_filter.mp m).2)
  let y := fun j => if j ∈ S then w j else x j
  refine ⟨y,?_,?_,?_⟩
  · intro j
    unfold y
    split
    next m => exact p j m
    next m => exact le_antisymm (hx j) (le_of_not_gt (fun e => m (mem_filter.mpr ⟨mem_univ _,e⟩)))
  · intro j e
    simp [y,S,e]
  · intro i
    have eq : (∑ j, A i j * (y j - x j)) = err A S x w i := by
      calc
        _ = err A S x y i := by
          symm
          apply sum_subset (subset_univ S)
          intro j _ n
          simp [y,n]
        _ = err A S x w i := sum_congr rfl fun j m => by simp [y,m]
    rw [eq]
    exact q i
end Floating
end
#print axioms Floating.roundOpen
#print axioms Floating.closedCube
#print axioms Floating.twoLargest
#print axioms Floating.coreLayers
#print axioms Floating.tight
