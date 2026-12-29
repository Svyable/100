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
omit [DecidableEq J] in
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
  exact add_add_add_comm ..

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


def Normal (g : Co J) : Prop :=
  ∀ S x y, (∀ i, i ∉ S → x i = y i) → g S x = g S y

lemma agree {S : Finset J} {x y : J → Bool} (e : ∀ i, i ∉ S → x i = y i)
    (j : J) (b : Bool) : ∀ i, i ∉ S.erase j → update x j b i = update y j b i := by
  intro i h
  by_cases q : i = j
  · simp [q]
  simp [q,e i (fun g => h (mem_erase.mpr ⟨q,g⟩))]

lemma ND (g : Co J) (p : Normal g) : Normal (D g) := by
  intro S x y e
  exact sum_congr rfl fun j _ => congrArg₂ (· + ·) (p _ _ _ (agree e j false)) (p _ _ _ (agree e j true))

variable [Fintype J] [Nonempty J]

def nextJ (S : Finset J) : J :=
  if h : ∃ i, i ∉ S then h.choose else Classical.arbitrary J

lemma outside (S : Finset J) (h : S ≠ univ) : nextJ S ∉ S := by
  have e : ∃ i, i ∉ S := by
    by_contra! t
    exact h (eq_univ_of_forall t)
  unfold nextJ
  split
  next a => exact a.choose_spec
  next a => exact (a e).elim

def path (J : Type) [Fintype J] [DecidableEq J] [Nonempty J] : ℕ → Finset J
  | 0 => ∅
  | n+1 => insert (nextJ (path J n)) (path J n)

lemma plen (n : ℕ) (h : n ≤ Fintype.card J) : #(path J n) = n := by
  induction n with
  | zero => simp [path]
  | succ n ih =>
    have a := ih (by omega)
    have b : path J n ≠ univ := by
      intro e
      rw [e,card_univ] at a
      omega
    rw [path,card_insert_of_notMem (outside _ b),a]

def flag : Co J := fun S x =>
  if S = path J #S ∧ S ≠ univ ∧ x (nextJ S) = true then 1 else 0

lemma nf : Normal (flag (J := J)) := by
  intro S x y e
  by_cases h : S = univ
  · simp [flag,h]
  simp only [flag,e _ (outside _ h)]

lemma df (S : Finset J) (x : J → Bool) (ne : S.Nonempty) :
    D flag S x = if S = path J #S then 1 else 0 := by
  let n := #S - 1
  have hn : #S = n+1 := by have := card_pos.mpr ne; unfold n; omega
  let P := path J n
  let a := nextJ P
  have ps : path J #S = insert a P := by rw [hn,path]
  have m : #S ≤ Fintype.card J := card_le_univ S
  have pu : P ≠ univ := by
    have u : #P = n := plen _ (by omega)
    intro e
    rw [e,card_univ] at u
    omega
  have ap : a ∉ P := outside _ pu
  unfold D
  by_cases good : S = path J #S
  · have eq := good.trans ps
    rw [ite_eq_left good,sum_eq_single_of_mem a (by rw [eq]; simp)]
    · have e : S.erase a = P := by rw [eq,erase_insert ap]
      have c : #P = n := plen _ (by omega)
      simp only [flag,e,c]; change (if P = P ∧ P ≠ univ ∧ update x a false a = true then (1:K) else 0) + (if P = P ∧ P ≠ univ ∧ update x a true a = true then 1 else 0) = 1; simp [pu]
    · intro j hj h
      have e : S.erase j ≠ path J #(S.erase j) := by
        rw [card_erase_of_mem hj]
        change S.erase j ≠ P
        intro z
        apply ap
        rw [← z]
        exact mem_erase.mpr ⟨Ne.symm h,by rw [eq]; simp⟩
      simp [flag,e]
  rw [ite_eq_right good]
  apply sum_eq_zero
  intro j hj
  by_cases e : S.erase j = path J #(S.erase j)
  · rw [card_erase_of_mem hj] at e
    change S.erase j = P at e
    have nj : a ≠ j := by
      intro q
      exact good (by rw [ps,q,← e,insert_erase hj])
    have c : #P = n := plen _ (by omega)
    have q : nextJ P ≠ j := nj
    simp [flag,e,c,q,twice]
  simp [flag,e]

def Defect (g : Co J) : Prop :=
  ∀ S x, g S x + g S (rev x) = D g S x + (if S = univ then 1 else 0)

omit [Nonempty J] in
lemma adjust (g h : Co J) (p : Defect g) :
    Defect (fun S x => g S x + (h S x + h S (rev x)) + D h S x) := by
  intro S x
  dsimp only
  rw [Dadd,Dadd,Dadd,Drev,DD,rr]
  calc
    _ = (g S x + g S (rev x)) + D h S x + D h S (rev x) +
        ((h S x + h S (rev x)) + (h S x + h S (rev x))) := by ac_rfl
    _ = _ := by rw [p,twice,add_zero,add_zero]; ac_rfl

lemma dead (g : Co J) (p : Defect g) (ng : Normal g) : False := by
  have step : ∀ n ≤ Fintype.card J, ∃ f : Co J, Defect f ∧ Normal f ∧
      ∀ S x, #S < n → f S x = 0 := by
    intro n
    induction n with
    | zero => exact fun _ => ⟨g,p,ng,by simp⟩
    | succ n ih =>
      intro hn
      obtain ⟨f,q,nf',z⟩ := ih (by omega)
      let h : Co J := fun S x => if #S = n ∧ x (nextJ S) = true then f S x else 0
      have norm : Normal h := by
        intro S x y e
        by_cases a : #S = n
        · have u : S ≠ univ := by intro u; rw [u,card_univ] at a; omega
          simp only [h,nf' S x y e,e _ (outside _ u)]
        simp [h,a]
      refine ⟨_,adjust f h q,?_,?_⟩
      · intro S x y e
        have t : ∀ j, j ∉ S → rev x j = rev y j := fun j hj => by simp [rev,e j hj]
        dsimp only
        rw [nf' _ _ _ e,norm _ _ _ e,norm _ _ _ t,ND h norm _ _ _ e]
      intro S x m
      dsimp only
      have low : ∀ a : Co J, (∀ T y, #T < n → a T y = 0) → D a S x = 0 := by
        intro a ha
        apply sum_eq_zero
        intro j hj
        have t : #(S.erase j) < n := by rw [card_erase_of_mem hj]; have := card_pos.mpr ⟨j,hj⟩; omega
        rw [ha _ _ t,ha _ _ t,add_zero]
      rw [low h (by intro T y t; simp [h,t.ne]),add_zero]
      by_cases a : #S = n
      · have u : S ≠ univ := by intro u; rw [u,card_univ] at a; omega
        have k := q S x
        rw [low f z,ite_eq_right u,add_zero] at k
        cases b : x (nextJ S)
        · simpa [h,a,rev,b] using k
        · simp [h,a,rev,b,twice]
      simp [h,a,z S x (by omega)]
  obtain ⟨f,q,n,z⟩ := step _ le_rfl
  let x : J → Bool := fun _ => true
  have e := q univ x
  have d : D f univ x = 0 := by
    apply sum_eq_zero
    intro j hj
    have t : #(univ.erase j) < Fintype.card J := by
      rw [card_erase_of_mem hj,card_univ]
      have := Fintype.card_pos (α := J)
      omega
    rw [z _ _ t,z _ _ t,add_zero]
  rw [n univ x (rev x) (by simp),twice,d] at e
  simp at e

lemma obstruction (g : Co J) (ng : Normal g)
    (p : ∀ S x, g S x + g S (rev x) = D g S x + (if S = ∅ then 1 else 0)) : False := by
  apply dead (fun S x => g S x + flag S x)
  · intro S x
    rw [Dadd,add_add_add_comm,p]
    by_cases z : S = ∅
    · subst S
      have n : (∅ : Finset J) ≠ univ := (nonempty_iff_ne_empty.mp univ_nonempty).symm
      have d : D (flag (J := J)) ∅ x = 0 := by simp [D]
      rw [d]
      cases e : x (nextJ ∅) <;> simp [flag,path,rev,n,e,add_assoc,twice]
    rw [df S x (nonempty_iff_ne_empty.mpr z),ite_eq_right z,add_zero]
    by_cases u : S = univ
    · subst S
      have h : path J #(univ : Finset J) = univ := eq_of_subset_of_card_le
        (subset_univ _) (plen _ (card_le_univ _)).ge
      rw [h]
      simp [flag,add_assoc,twice]
    by_cases a : S = path J #S
    · have aa : (S = path J #S) = True := eq_true a
      cases e : x (nextJ S) <;> simp [flag,rev,e,u,aa]
    simp [flag,u,a]
  · intro S x y e
    dsimp only
    rw [ng _ _ _ e,nf _ _ _ e]
end
end Cube
