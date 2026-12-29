import Parity
namespace Cube
open Finset Function
noncomputable section
variable {I : Type} [DecidableEq I]
abbrev L (I : Type) := I × Bool
abbrev Sim (I : Type) := Finset (L I)
abbrev Test (I : Type) := Sim I → K
def opp (a : L I) : L I := (a.1,!a.2)
omit [DecidableEq I] in
@[simp] lemma oo (a : L I) : opp (opp a) = a := by cases a; simp [opp]
def bar (T : Sim I) : Sim I := T.image opp
omit [DecidableEq I] in
lemma oi : Injective (opp (I := I)) := fun a b h => by simpa using congrArg opp h
@[simp] lemma bm (a : L I) (T : Sim I) : a ∈ bar T ↔ opp a ∈ T := by
  constructor
  · intro h
    obtain ⟨b,g,rfl⟩ := mem_image.mp h
    simpa using g
  · exact fun h => mem_image.mpr ⟨opp a,h,oo _⟩
@[simp] lemma bb (T : Sim I) : bar (bar T) = T := by ext a; simp
lemma be (T : Sim I) (a : L I) : bar (T.erase a) = (bar T).erase (opp a) := by
  ext b
  have e : opp b = a ↔ b = opp a := by
    constructor <;> intro h <;> simpa using congrArg opp h
  simp [ne_eq,e]
def ok (T : Sim I) : Prop := ∀ a ∈ T, opp a ∉ T
omit [DecidableEq I] in
lemma okSub {T U : Sim I} (h : ok T) (e : U ⊆ T) : ok U :=
  fun a ha g => h a (e ha) (e g)
lemma dis {T : Sim I} (h : ok T) (m : T.Nonempty) : T ≠ bar T := by
  obtain ⟨a,ha⟩ := m
  intro e
  exact h a ha ((bm a T).mp (by rw [← e]; exact ha))

def d (f : Test I) (T : Sim I) : K := ∑ a ∈ T, f (T.erase a)
lemma dd (f : Test I) (T : Sim I) : d (d f) T = 0 := by
  unfold d
  exact pairs T (fun a b => f ((T.erase a).erase b)) (fun _ _ _ => by rw [erase_right_comm])
lemma db (f : Test I) (T : Sim I) : d f (bar T) = d (fun U => f (bar U)) T := by
  unfold d bar
  rw [sum_image oi.injOn]
  exact sum_congr rfl fun a _ => congrArg f (be T a).symm

def cone (a : L I) (f : Test I) (T : Sim I) : K := if a ∈ T then 0 else f (insert a T)
lemma homotopy (a : L I) (f : Test I) :
    (fun T => cone a (d f) T + d (cone a f) T) = f := by
  funext T
  by_cases h : a ∈ T
  · rw [cone,ite_eq_left h,zero_add,d,sum_eq_single_of_mem a h]
    · simp [cone,insert_erase h]
    intro b _ n
    simp [cone,Ne.symm n,h]
  · rw [cone,ite_eq_right h,d,sum_insert h,erase_insert h,d,add_assoc]
    have e : ∑ b ∈ T, cone a f (T.erase b) = ∑ b ∈ T, f ((insert a T).erase b) := by
      apply sum_congr rfl
      intro b hb
      have n : a ≠ b := by intro t; subst b; exact h hb
      simp [cone,h,erase_insert_of_ne n]
    rw [e,twice,add_zero]

variable [Nonempty I]
def pool (T : Sim I) := (T \ bar T) ∪ (bar T \ T)
omit [Nonempty I] in
lemma poolBar (T : Sim I) : pool (bar T) = pool T := by simp [pool,union_comm]
def chooseL (P : Sim I) : L I :=
  if h : P.Nonempty then h.choose else (Classical.arbitrary I,true)
def side (T : Sim I) : Prop := chooseL (pool T) ∈ T
def tip (T : Sim I) := if chooseL (pool T) ∈ T then chooseL (pool T) else opp (chooseL (pool T))
lemma pick {T : Sim I} (e : T ≠ bar T) :
    (chooseL (pool T) ∈ T ∧ chooseL (pool T) ∉ bar T) ∨
    (chooseL (pool T) ∈ bar T ∧ chooseL (pool T) ∉ T) := by
  have ne : (pool T).Nonempty := by
    by_contra z
    apply e
    ext a
    exact ⟨fun h => by by_contra q; exact z ⟨a,mem_union_left _ (mem_sdiff.mpr ⟨h,q⟩)⟩,
      fun h => by by_contra q; exact z ⟨a,mem_union_right _ (mem_sdiff.mpr ⟨h,q⟩)⟩⟩
  have t : chooseL (pool T) ∈ pool T := by
    unfold chooseL
    split
    next h => exact h.choose_spec
    next h => exact (h ne).elim
  exact (mem_union.mp t).imp mem_sdiff.mp mem_sdiff.mp

lemma tips {T : Sim I} (e : T ≠ bar T) :
    tip T ∈ T ∧ opp (tip T) ∉ T ∧ tip (bar T) = opp (tip T) ∧ (side (bar T) ↔ ¬side T) := by
  unfold tip side
  rw [poolBar]
  rcases pick e with ⟨a,b⟩|⟨a,b⟩
  · rw [ite_eq_left a,ite_eq_right b]
    exact ⟨a,fun g => b ((bm _ _).mpr g),rfl,by simp [a,b]⟩
  · rw [ite_eq_right b,ite_eq_left a,oo]
    exact ⟨(bm _ _).mp a,b,rfl,by simp [a,b]⟩

open scoped Classical in
def fan : ℕ → Test I
  | 0 => fun T => if side T then 1 else 0
  | n+1 => fun T => if side T then d (fan n) T else 0

lemma fan0 (T : Sim I) (e : T ≠ bar T) : fan 0 T + fan 0 (bar T) = 1 := by
  classical
  by_cases h : side T <;> simp [fan,(tips e).2.2.2,h]

lemma fanStep (n : ℕ) (T : Sim I) (h : ok T) (m : #T = n+2) :
    fan (n+1) T + fan (n+1) (bar T) = d (fan n) T := by
  classical
  induction n using Nat.strong_induction_on generalizing T with
  | ind n ih =>
    have e := dis h (card_pos.mp (by omega))
    have z : d (fan n) T + d (fan n) (bar T) = 0 := by
      rw [db]
      unfold d
      rw [← sum_add_distrib]
      cases n with
      | zero =>
        have t : ∀ a ∈ T, fan 0 (T.erase a) + fan 0 (bar (T.erase a)) = 1 := by
          intro a ha
          exact fan0 _ (dis (okSub h (erase_subset _ _))
            (card_pos.mp (by rw [card_erase_of_mem ha]; omega)))
        rw [sum_congr rfl t,sum_const,m]
        exact two_nsmul _ |>.trans (twice _)
      | succ k =>
        have t : ∀ a ∈ T, fan (k+1) (T.erase a) + fan (k+1) (bar (T.erase a)) =
            d (fan k) (T.erase a) := by
          intro a ha
          exact ih k (by omega) _ (okSub h (erase_subset _ _)) (by rw [card_erase_of_mem ha]; omega)
        rw [sum_congr rfl t]
        exact dd _ _
    have same : d (fan n) (bar T) = d (fan n) T := by
      apply add_left_cancel (a := d (fan n) T)
      rw [z,twice]
    rw [fan,fan]
    by_cases a : side T <;> simp [(tips e).2.2.2,a,same]

end
end Cube
