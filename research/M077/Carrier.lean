import Target
namespace Cube
open Finset Function
noncomputable section
variable {I J : Type} [DecidableEq I] [DecidableEq J] [Nonempty I]

structure Cover (I J : Type) [DecidableEq I] [DecidableEq J] where
  lab : Finset J → (J → Bool) → Sim I
  fixed : ∀ S x y, (∀ j, j ∉ S → x j = y j) → lab S x = lab S y
  mirror : ∀ S x, lab S (rev x) = bar (lab S x)
  sub : ∀ S x j, j ∈ S → ∀ b, lab (S.erase j) (update x j b) ⊆ lab S x
  base : ∀ x, lab ∅ x ≠ bar (lab ∅ x)
  thin : ∀ S x, S.Nonempty → lab S x = bar (lab S x) →
    ∀ T : Sim I, T ⊆ lab S x → ok T → #T < #S

variable (c : Cover I J)
def C : ℕ → Test I → Co J
  | 0, f, S, x => f {tip (c.lab S x)}
  | n+1, f, S, x => D (C n (cone (tip (c.lab S x)) f)) S x

lemma localD {f g : Co J} {S : Finset J} {x : J → Bool}
    (e : ∀ j ∈ S, ∀ b, f (S.erase j) (update x j b) = g (S.erase j) (update x j b)) :
    D f S x = D g S x :=
  sum_congr rfl fun j hj => congrArg₂ (· + ·) (e j hj false) (e j hj true)

lemma CN (n : ℕ) (f : Test I) : Normal (C c n f) := by
  induction n generalizing f with
  | zero =>
    intro S x y e
    rw [C,C,c.fixed S x y e]
  | succ n ih =>
    intro S x y e
    rw [C,C,c.fixed S x y e]
    exact ND _ (ih _) _ _ _ e

lemma plus (n : ℕ) (f g : Test I) :
    C c n (fun T => f T + g T) = fun S x => C c n f S x + C c n g S x := by
  induction n generalizing f g with
  | zero => rfl
  | succ n ih =>
    funext S x
    have e : ∀ a, cone a (fun T => f T + g T) = fun T => cone a f T + cone a g T := by
      intro a
      funext T
      unfold cone
      split <;> simp
    rw [C,C,C,e,ih,Dadd]

lemma cz (n : ℕ) : C c n (fun _ => 0) = fun _ _ => 0 := by
  have e := plus c n (fun _ => 0) (fun _ => 0)
  simp only [twice] at e
  exact e

lemma chain (n : ℕ) (f : Test I) (S : Finset J) (x : J → Bool) (m : #S = n+1) :
    C c (n+1) (d f) S x = D (C c n f) S x := by
  induction n using Nat.strong_induction_on generalizing S x f with
  | ind n ih =>
    rw [C]
    let a := tip (c.lab S x)
    suffices e : D (C c n (d (cone a f))) S x = 0 by
      have t := congrArg (fun w => D (C c n w) S x) (homotopy a f)
      simp only [plus,Dadd,e,add_zero] at t
      exact t
    cases n with
    | zero =>
      unfold D
      apply sum_eq_zero
      intro j _
      have h : ∀ y, C c 0 (d (cone a f)) (S.erase j) y = f {a} := by
        intro y
        simp [C,d,cone]
      rw [h,h,twice]
    | succ k =>
      refine Eq.trans (localD ?_) (DD (C c k (cone a f)) S x)
      intro j hj b
      exact ih k (by omega) _ _ _ (by rw [card_erase_of_mem hj]; omega)

lemma support (n : ℕ) (S : Finset J) (x : J → Bool) (m : #S = n)
    (f g : Test I) (e : ∀ T, T ⊆ c.lab S x → ok T → #T = n+1 → f T = g T) :
    C c n f S x = C c n g S x := by
  induction n generalizing S x f g with
  | zero =>
    have s := card_eq_zero.mp m
    subst S
    have a := (tips (c.base x)).1
    rw [C,C]
    apply e _ (singleton_subset_iff.mpr a) _ (card_singleton _)
    intro b hb
    rw [mem_singleton.mp hb]
    exact fun h => (tips (c.base x)).2.1 ((mem_singleton.mp h).symm ▸ a)
  | succ n ih =>
    rw [C,C]
    apply localD
    intro j hj b
    apply ih _ _ (by rw [card_erase_of_mem hj]; omega)
    intro T t v q
    have sub := Subset.trans t (c.sub S x j hj b)
    by_cases sym : c.lab S x = bar (c.lab S x)
    · have bad := c.thin S x ⟨j,hj⟩ sym T sub v
      omega
    obtain ⟨a,z,_⟩ := tips sym
    unfold cone
    split
    · rfl
    next k =>
      apply e _ (insert_subset a sub) _ (by rw [card_insert_of_notMem k,q])
      intro l hl h
      rcases mem_insert.mp hl with rfl|p
      · rcases mem_insert.mp h with u|u
        · exact z (u.symm ▸ a)
        exact z (sub u)
      rcases mem_insert.mp h with u|u
      · exact z (by rw [← u,oo]; exact sub p)
      exact v l p u

lemma vanish (n : ℕ) (f : Test I) (S : Finset J) (x : J → Bool) (m : #S = n)
    (ne : S.Nonempty) (sym : c.lab S x = bar (c.lab S x)) : C c n f S x = 0 := by
  rw [support c n S x m f (fun _ => 0) (by
    intro T t v q
    have := c.thin S x ne sym T t v
    omega),cz]

lemma reflects (n : ℕ) (f : Test I) (S : Finset J) (x : J → Bool) (m : #S = n) :
    C c n f S (rev x) = C c n (fun T => f (bar T)) S x := by
  induction n generalizing S x f with
  | zero =>
    have s := card_eq_zero.mp m
    subst S
    rw [C,C,c.mirror,(tips (c.base x)).2.2.1]
    simp [bar]
  | succ n ih =>
    have ne := card_pos.mp (show 0 < #S by omega)
    by_cases sym : c.lab S x = bar (c.lab S x)
    · rw [vanish c _ _ S x m ne sym,vanish c _ _ S (rev x) m ne (by rw [c.mirror,bb]; exact sym.symm)]
    rw [C,C,c.mirror,(tips sym).2.2.1,← Drev]
    apply localD
    intro j hj b
    rw [ih _ _ _ (by rw [card_erase_of_mem hj]; omega)]
    have h : ∀ a : L I, (fun T => cone (opp a) f (bar T)) = cone a (fun T => f (bar T)) := by
      intro a
      funext T
      simp only [cone,bm,oo]
      simp [bar]
    rw [h]

variable [Fintype J] [Nonempty J]
set_option maxHeartbeats 1200000 in
theorem noCover : IsEmpty (Cover I J) := by
  constructor
  intro r
  let g : Co J := fun S x => C r #S (fan #S) S x
  apply obstruction g
  · intro S x y e
    exact CN r #S (fan #S) _ _ _ e
  intro S x
  by_cases s : S = ∅
  · subst S
    have t := (tips (r.base x)).2.2.1
    have a : ({tip (r.lab ∅ x)} : Sim I) ≠ bar {tip (r.lab ∅ x)} := by
      intro h
      have u := (bm (tip (r.lab ∅ x)) {tip (r.lab ∅ x)}).mp
        (by rw [← h]; simp)
      exact (tips (r.base x)).2.1 (by rw [mem_singleton.mp u]; exact (tips (r.base x)).1)
    have z : D g ∅ x = 0 := by simp [D]
    rw [z,zero_add,ite_eq_left rfl]
    unfold g
    rw [card_empty,C,C,r.mirror,t]
    have y := fan0 _ a
    rw [bar,image_singleton] at y
    exact y
  have pos := card_pos.mpr (nonempty_iff_ne_empty.mpr s)
  let n := #S - 1
  have m : #S = n+1 := by unfold n; omega
  have t : D g S x = D (C r n (fan n)) S x := by
    apply localD
    intro j hj b
    simp only [g,card_erase_of_mem hj,n]
  rw [ite_eq_right s,add_zero,t,← chain r n _ _ _ m]
  unfold g
  rw [m,reflects r _ _ S x m]
  have u := congrFun (congrFun (plus r (n+1) (fan (n+1)) (fun T => fan (n+1) (bar T))) S) x
  refine u.symm.trans (support r _ _ _ m _ _ ?_)
  intro T _ v q
  exact fanStep n T v q

end
end Cube
