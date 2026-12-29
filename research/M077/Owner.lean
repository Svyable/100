import Floating

open Finset
namespace Owner
noncomputable section
variable {I J : Type} [Fintype I] [Fintype J]
variable {A : I → J → ℝ} {t M : I → ℝ}

def unique (A : I → J → ℝ) (t : I → ℝ) :=
  ∀ i j, t i < |A i j| → ∀ r, r ≠ i → |A r j| ≤ t r

def load (A : I → J → ℝ) (y : J → ℝ) (i : I) := ∑ j, A i j * y j

def good (A : I → J → ℝ) (t M : I → ℝ) :=
  ∃ y : J → ℝ, (∀ j, |y j| = 1) ∧ ∀ i, |load A y i| ≤ M i + t i

omit [Fintype I] [Fintype J] in
lemma oppose (a b : ℝ) (h : |b| ≤ |a|) :
    ∃ s : ℝ, |s| = 1 ∧ |a+s*b| = |a|-|b| := by
  rcases le_total 0 a with p|p <;> rcases le_total 0 b with q|q
  · rw [abs_of_nonneg p,abs_of_nonneg q] at h ⊢
    exact ⟨-1,by simp,by rw [neg_one_mul,← sub_eq_add_neg,abs_of_nonneg (sub_nonneg.mpr h)]⟩
  · rw [abs_of_nonneg p,abs_of_nonpos q] at h ⊢
    exact ⟨1,abs_one,by rw [one_mul,abs_of_nonneg (by linarith : 0 ≤ a+b)]; ring⟩
  · rw [abs_of_nonpos p,abs_of_nonneg q] at h ⊢
    exact ⟨1,abs_one,by rw [one_mul,abs_of_nonpos (by linarith : a+b ≤ 0)]; ring⟩
  · rw [abs_of_nonpos p,abs_of_nonpos q] at h ⊢
    exact ⟨-1,by simp,by rw [neg_one_mul,abs_of_nonpos (by linarith : a + -b ≤ 0)]; ring⟩

omit [Fintype J] in
lemma remote (sp : Floating.sparse A) {i r s : I} {j : J}
    (a : A i j ≠ 0) (b : r ≠ i) (d : A r j ≠ 0) (e : s ≠ i) (f : s ≠ r) :
    A s j = 0 := by
  classical
  by_contra g
  have sub : ({s,r,i} : Finset I) ⊆ univ.filter (fun x => A x j ≠ 0) := by
    intro z hz
    simp only [mem_insert,mem_singleton] at hz
    rcases hz with rfl|rfl|rfl <;> simp [a,d,g]
  have k := (card_le_card sub).trans (sp j)
  simp [f,e,b] at k

omit [Fintype J] in
lemma remCount [DecidableEq I] (sp : Floating.sparse A) {i : I} {j : J} (a : A i j ≠ 0) :
    #{r | r ≠ i ∧ A r j ≠ 0} ≤ 1 := by
  classical
  apply card_le_one.mpr
  intro r hr s hs
  obtain ⟨b,d⟩ := (mem_filter.mp hr).2
  obtain ⟨e,g⟩ := (mem_filter.mp hs).2
  by_contra n
  exact g (remote sp a b d e (Ne.symm n))

omit [Fintype I] in
lemma peak (a : J → ℝ) (c : ℝ) (h : ∃ j k, j ≠ k ∧ c < |a j| ∧ c < |a k|) :
    ∃ j k, j ≠ k ∧ c < |a k| ∧ |a k| ≤ |a j| ∧
      ∀ l, l ≠ j → |a l| ≤ |a k| := by
  classical
  obtain ⟨p,q,n,hp,hq⟩ := h
  obtain ⟨j,_,hj⟩ := exists_max_image univ (fun i => |a i|) ⟨p,mem_univ _⟩
  have m : ∃ l, l ≠ j ∧ c < |a l| := by
    by_cases e : p = j
    · exact ⟨q,e ▸ Ne.symm n,hq⟩
    · exact ⟨p,e,hp⟩
  obtain ⟨l,ne,hl⟩ := m
  obtain ⟨k,hk,g⟩ := exists_max_image (univ.erase j) (fun i => |a i|)
    ⟨l,by simp [ne]⟩
  exact ⟨j,k,Ne.symm (mem_erase.mp hk).1,hl.trans_le (g l (by simp [ne])),
    hj k (mem_univ _),fun i ni => g i (by simp [ni])⟩

variable [DecidableEq J]
def put (A : I → J → ℝ) (j : J) (v : I → ℝ) (i : I) (l : J) :=
  if l = j then v i else A i l

omit [Fintype I] [DecidableEq J] in
lemma changeLoad {j : J} {B : I → J → ℝ} {y z : J → ℝ}
    (m : ∀ r l, l ≠ j → B r l * z l = A r l * y l) (i : I) :
    load B z i = load A y i + (B i j*z j - A i j*y j) := by
  have e : load B z i - load A y i = B i j*z j - A i j*y j := by
    unfold load
    rw [← sum_sub_distrib,sum_eq_single j]
    · intro l _ n; rw [m i l n,sub_self]
    · simp
  linarith

omit [Fintype I] in
lemma singleton (j : J) (r : I) (z : ∀ i, i ≠ r → A i j = 0)
    (b : |A r j| ≤ M r + t r) (h : good (put A j 0) t M) : good A t M := by
  obtain ⟨y,p,q⟩ := h
  obtain ⟨u,hu,g⟩ : ∃ u : ℝ, |u| = 1 ∧ |load (put A j 0) y r + A r j*u| ≤ M r + t r := by
    rcases TwoHub.cancel (q r) b with a|a
    · exact ⟨1,abs_one,by simpa using a⟩
    · exact ⟨-1,by simp,by simpa using a⟩
  let w := fun l => if l = j then u else y l
  refine ⟨w,fun l => by unfold w; split; exact hu; exact p l,fun i => ?_⟩
  have d := changeLoad (j := j) (A := put A j 0) (B := A) (y := y) (z := w)
    (fun i l n => by simp [put,w,n]) i
  have e : load A w i = load (put A j 0) y i + A i j * u := by simpa [put,w] using d
  rw [e]
  by_cases ir : i = r
  · subst i; exact g
  · simpa [z i ir] using q i

variable [DecidableEq I]
def merge (A : I → J → ℝ) (i : I) (j k : J) (s : ℝ) :=
  put (put A k 0) j (fun r => if r = i then 0 else A r j + s*A r k)

omit [Fintype I] in
lemma liftPair (i : I) (j k : J) (jk : j ≠ k) (s : ℝ)
    (hs : |s| = 1) (e : |A i j + s*A i k| = |A i j| - |A i k|)
    (b : |A i j| ≤ M i)
    (h : good (merge A i j k s) t (fun r => if r = i then |A i k| else M r)) :
    good A t M := by
  obtain ⟨y,p,q⟩ := h
  let w := fun l => if l = k then s*y j else y l
  refine ⟨w,?_,fun r => ?_⟩
  · intro l; unfold w; split
    · rw [abs_mul,hs,p,mul_one]
    · exact p l
  have d := changeLoad (j := k) (A := put A k 0) (B := A) (y := y) (z := w)
    (fun r l n => by simp [put,w,n]) r
  have f := changeLoad (j := j) (A := put A k 0) (B := merge A i j k s) (y := y) (z := y)
    (fun r l n => by simp [merge,put,n]) r
  have g := q r
  by_cases ri : r = i
  · subst r
    simp only [ite_true] at g
    have a : load A w i = load (merge A i j k s) y i + (A i j+s*A i k)*y j := by
      rw [d,f]; simp [merge,put,w,jk]; ring
    rw [a]
    apply (abs_add_le _ _).trans
    rw [abs_mul,e,p,mul_one]
    linarith
  · have a : load A w r = load (merge A i j k s) y r := by
      rw [d,f]; simp [merge,put,w,jk,ri]; ring
    rw [a]
    simpa [ri] using g

/- A light replacement column does not change ownership. -/
omit [Fintype J] in
lemma addLight (i : I) (j k : J) (jk : j ≠ k) (v : I → ℝ)
    (sp : Floating.sparse A) (un : unique A t)
    (m : ∀ r l, |A r l| ≤ M r) (tm : ∀ r, t r ≤ M r)
    (ct : t i ≤ |A i k|) (rank : ∀ l, l ≠ j → |A i l| ≤ |A i k|)
    (light : ∀ r, |v r| ≤ t r) (size : #{r | v r ≠ 0} ≤ 2)
    : Floating.sparse (put (put A k 0) j v) ∧ unique (put (put A k 0) j v) t ∧
    ∀ r l, |put (put A k 0) j v r l| ≤ (if r = i then |A i k| else M r) := by
  have pos : ∀ r, 0 ≤ t r := fun r => (abs_nonneg _).trans (light r)
  constructor
  · intro l
    by_cases a : l = j
    · subst l; simpa [put] using size
    by_cases b : l = k
    · simp [put,b,Ne.symm jk]
    simpa [put,a,b] using sp l
  constructor
  · intro r l d x xr
    by_cases a : l = j
    · subst l; simp [put] at d; exact False.elim ((not_lt.mpr (light r)) d)
    by_cases b : l = k
    · simp [put,b,Ne.symm jk] at d; exact False.elim ((not_lt.mpr (pos r)) d)
    simp [put,a,b] at d ⊢
    exact un r l d x xr
  · intro r l
    have nr : t r ≤ if r = i then |A i k| else M r := by
      split
      next e => subst r; exact ct
      exact tm r
    by_cases a : l = j
    · subst l; simpa [put] using (light r).trans nr
    by_cases b : l = k
    · simpa [put,a,b,Ne.symm jk] using (pos r).trans nr
    simp only [put,ite_eq_right a,ite_eq_right b]
    split
    next e => subst r; exact rank l a
    exact m r l

private theorem reduce (S : Finset J) (pos : ∀ i, 0 ≤ t i) (tm : ∀ i, t i ≤ M i)
    (sp : Floating.sparse A) (un : unique A t)
    (m : ∀ i j, |A i j| ≤ M i) (free : ∀ l ∉ S, ∀ r, |A r l| ≤ t r) :
    good A t M := by
  induction S using Finset.strongInductionOn generalizing A M with
  | _ S ih =>
    by_cases bad : ∃ i j k, j ≠ k ∧ t i < |A i j| ∧ t i < |A i k|
    case neg =>
      have one : ∀ i j, |A i j| ≤ M i + t i := fun i j => by linarith [m i j,pos i]
      have two : ∀ i j k, j ≠ k → |A i j| + |A i k| ≤ M i + t i := by
        intro i j k n
        by_cases a : t i < |A i j|
        · have b := le_of_not_gt (fun e => bad ⟨i,j,k,n,a,e⟩)
          exact add_le_add (m i j) b
        · linarith [m i k]
      obtain ⟨y,h,g⟩ := Floating.twoLargest A sp (fun i => M i + t i)
        (fun i => add_nonneg ((pos i).trans (tm i)) (pos i)) one two
      exact ⟨y,fun j => by rcases h j with e|e <;> simp [e],g⟩
    obtain ⟨i,h⟩ := bad
    obtain ⟨j,k,n,d,f,rank⟩ := peak (A i) (t i) h
    have a : A i j ≠ 0 := abs_pos.mp ((pos i).trans_lt (d.trans_le f))
    have b : A i k ≠ 0 := abs_pos.mp ((pos i).trans_lt d)
    have hk : k ∈ S := by by_contra g; exact (not_lt.mpr (free k g i)) d
    obtain ⟨s,hs,e⟩ := oppose _ _ f
    apply liftPair i j k n s hs e (m i j)
    let N := fun r => if r = i then |A i k| else M r
    have tn : ∀ r, t r ≤ N r := by
      intro r
      by_cases p : r = i
      · subst r; simpa [N] using d.le
      · simpa [N,p] using tm r
    have recu : ∀ v : I → ℝ, (∀ r, |v r| ≤ t r) → #{r | v r ≠ 0} ≤ 2 →
        good (put (put A k 0) j v) t N := by
      intro v l sz
      obtain ⟨w,x,y⟩ := addLight i j k n v sp un m tm d.le rank l sz
      apply ih (S.erase k) (erase_ssubset hk) tn w x y
      intro u hu r
      by_cases uj : u = j
      · simpa [put,uj] using l r
      by_cases uk : u = k
      · simpa [put,uj,uk,Ne.symm n] using pos r
      have ns : u ∉ S := fun m => hu (mem_erase.mpr ⟨uk,m⟩)
      simpa [put,uj,uk] using free u ns r
    have first : ∀ r, r ≠ i → |A r j| ≤ t r := un i j (d.trans_le f)
    have second : ∀ r, r ≠ i → |s*A r k| ≤ t r := by
      intro r rne
      rw [abs_mul,hs,one_mul]
      exact un i k d r rne
    by_cases clash : ∃ r, r ≠ i ∧ A r j ≠ 0 ∧ A r k ≠ 0
    · obtain ⟨r,ri,rj,rk⟩ := clash
      apply singleton j r
      · intro x xr
        by_cases xi : x = i
        · simp [merge,put,xi]
        simp [merge,put,xi,remote sp a ri rj xi xr,remote sp b ri rk xi xr]
      · simp only [merge,put,ite_true,ite_eq_right ri]
        exact (abs_add_le _ _).trans (add_le_add ((first r ri).trans (tm r)) (second r ri))
      · have eq : put (merge A i j k s) j 0 = put (put A k 0) j 0 := by
          funext x y
          by_cases yj : y = j <;> simp [merge,put,yj]
        rw [eq]
        exact recu 0 (fun x => by simpa using pos x) (by simp)
    · unfold merge
      apply recu
      · intro r
        by_cases ri : r = i
        · simpa [ri] using pos i
        rw [ite_eq_right ri]
        by_cases z : A r j = 0
        · rw [z,zero_add]; exact second r ri
        have zz : A r k = 0 := by by_contra g; exact clash ⟨r,ri,z,g⟩
        rw [zz,mul_zero,add_zero]; exact first r ri
      · let X := univ.filter fun r => r ≠ i ∧ A r j ≠ 0
        let Y := univ.filter fun r => r ≠ i ∧ A r k ≠ 0
        apply le_trans (b := #(X ∪ Y))
        · apply card_le_card
          intro r hr
          have p := (mem_filter.mp hr).2
          by_cases ri : r = i
          · simp [ri] at p
          by_cases z : A r j = 0
          · have g : A r k ≠ 0 := by intro q; simp [z,q] at p
            exact mem_union_right _ (mem_filter.mpr ⟨mem_univ _,ri,g⟩)
          exact mem_union_left _ (mem_filter.mpr ⟨mem_univ _,ri,z⟩)
        exact (card_union_le X Y).trans (Nat.add_le_add (remCount sp a) (remCount sp b))

omit [DecidableEq I] [DecidableEq J] in
theorem ownership (pos : ∀ i, 0 ≤ t i) (tm : ∀ i, t i ≤ M i)
    (sp : Floating.sparse A) (un : unique A t)
    (m : ∀ i j, |A i j| ≤ M i) : good A t M := by
  classical
  exact reduce univ pos tm sp un m (by simp)

/-- The Euclidean hypothesis is on each full column. -/
def unit (A : I → J → ℝ) := ∀ j, ∑ i, (A i j)^2 ≤ 1

omit [DecidableEq J] [DecidableEq I] [Fintype J] in
lemma unitOne (u : unit A) (i : I) (j : J) : |A i j| ≤ 1 := by
  have z : (A i j)^2 ≤ 1 :=
    (single_le_sum (f := fun r => (A r j)^2) (fun _ _ => sq_nonneg _) (mem_univ i)).trans (u j)
  nlinarith [sq_abs (A i j)]

omit [DecidableEq J] [DecidableEq I] [Fintype J] in
lemma unitUnique (u : unit A) {c : ℝ} (p : 0 ≤ c) (q : 2*c^2 = 1) :
    unique A (fun _ => c) := by
  classical
  intro i j d r n
  by_contra! k
  have z : ∑ x ∈ ({r,i} : Finset I), (A x j)^2 ≤ 1 :=
    (sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun _ _ _ => sq_nonneg _)).trans (u j)
  rw [sum_insert (by simp [n]),sum_singleton] at z
  nlinarith [sq_abs (A i j),sq_abs (A r j)]

/- Unrestricted support and arbitrary unit columns. c is 1 / √2. -/
omit [DecidableEq J] [DecidableEq I] in
theorem unrestrictedBound (sp : Floating.sparse A) (u : unit A) {c : ℝ}
    (p : 0 ≤ c) (q : 2*c^2 = 1) :
    ∃ y : J → ℝ, (∀ j, |y j| = 1) ∧ ∀ i, |∑ j, A i j * y j| ≤ 1 + c := by
  exact ownership (M := fun _ => 1) (fun _ => p) (fun _ => by nlinarith)
    sp (unitUnique u p q) (unitOne u)

/- A sharper heterogeneous certificate. A counterexample at 2c must
contain a column violating both endpoint margins for any such envelope. -/
omit [DecidableEq J] [DecidableEq I] in
theorem exactBudget (sp : Floating.sparse A) {c : ℝ}
    (lo : ∀ i, c ≤ M i) (hi : ∀ i, M i ≤ 2*c) (bound : ∀ i j, |A i j| ≤ M i)
    (margin : ∀ i r j, i ≠ r → |A i j| + M i ≤ 2*c ∨ |A r j| + M r ≤ 2*c) :
    ∃ y : J → ℝ, (∀ j, |y j| = 1) ∧ ∀ i, |∑ j, A i j * y j| ≤ 2*c := by
  have q : unique A (fun i => 2*c-M i) := by
    intro i j d r n
    rcases margin i r j (Ne.symm n) with a|a <;> linarith
  obtain ⟨y,h,g⟩ := ownership (M := M) (fun i => sub_nonneg.mpr (hi i))
    (fun i => by linarith [lo i]) sp q bound
  exact ⟨y,h,fun i => by have k := g i; unfold load at k; linarith⟩

end
end Owner
#print axioms Owner.ownership
#print axioms Owner.unrestrictedBound
#print axioms Owner.exactBudget
