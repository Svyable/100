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


omit [Fintype J] in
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

def core (a : J → ℝ) (b : ℝ) (j : J) :=
  if (∑ k, |a k|) ≤ b + 2*|a j| then a j else 0

def Tail (a : J → ℝ) (b : ℝ) :=
  ∀ j k, j ≠ k → a j ≠ 0 → a k ≠ 0 → (∑ l, |a l|) ≤ b + |a j| + |a k|

lemma retain (a : J → ℝ) (t : Tail a B) (big : B < ∑ j, |a j|) :
    B < ∑ j, |core a B j| := by
  classical
  by_cases h : ∀ j, core a B j = a j
  · simpa only [h] using big
  push Not at h
  obtain ⟨j,hj⟩ := h
  have bad : B + 2*|a j| < ∑ k, |a k| := lt_of_not_ge fun g => hj (ite_eq_left g)
  have nj : a j ≠ 0 := by intro e; apply hj; simp [core,e]
  have eq : ∀ k ∈ univ.erase j, core a B k = a k := by
    intro k hk
    by_cases e : a k = 0
    · simp [core,e]
    exact ite_eq_left (by linarith [t k j (mem_erase.mp hk).1 e nj])
  have m : ∑ k ∈ univ.erase j, |core a B k| = ∑ k ∈ univ.erase j, |a k| :=
    sum_congr rfl fun k hk => congrArg abs (eq k hk)
  have q := add_sum_erase univ (fun k => |a k|) (mem_univ j)
  have z := add_sum_erase univ (fun k => |core a B k|) (mem_univ j)
  linarith [abs_nonneg (core a B j),abs_nonneg (a j)]

lemma boundOne (a y : J → ℝ) (hy : ∀ j, |y j| = 1)
    (n : ∃ j, core a B j*y j < 0) : ∑ j, a j*y j ≤ B := by
  classical
  obtain ⟨j,hj⟩ := n
  unfold core at hj
  split at hj
  next e =>
    have p : |a j| = -(a j*y j) := by
      rw [← abs_of_neg hj,abs_mul,hy,mul_one]
    have q := add_sum_erase univ (fun k => a k*y k) (mem_univ j)
    have z := add_sum_erase univ (fun k => |a k|) (mem_univ j)
    have m : ∑ k ∈ univ.erase j, a k*y k ≤ ∑ k ∈ univ.erase j, |a k| := by
      apply sum_le_sum
      intro k _
      exact (le_abs_self _).trans (by rw [abs_mul,hy,mul_one])
    linarith
  next => simp at hj

theorem signing (pos : 0 ≤ B) (col : ∀ j, ∑ i, |A i j| ≤ B)
    (tail : ∀ i, Tail (A i) B) :
    ∃ y : J → ℝ, (∀ j, |y j| = 1) ∧ ∀ i, |∑ j, A i j*y j| ≤ B := by
  let C := fun i => core (A i) B
  have c : ∀ j, ∑ i, |C i j| ≤ B := by
    intro j
    apply le_trans _ (col j)
    apply sum_le_sum
    intro i _
    unfold C core
    split <;> simp
  obtain ⟨y,hy,g⟩ := cancel C B pos c univ
  refine ⟨y,hy,fun i => ?_⟩
  by_cases e : (∑ j, |A i j|) ≤ B
  · apply (abs_sum_le_sum_abs _ _).trans
    simp only [abs_mul,hy,mul_one]; exact e
  obtain ⟨⟨j,_,a⟩,⟨k,_,b⟩⟩ := g i (mem_filter.mpr ⟨mem_univ _,retain B _ (tail i) (lt_of_not_ge e)⟩)
  refine abs_le.mpr ⟨?_,boundOne B _ y hy ⟨j,a⟩⟩
  have p := boundOne B (A i) (fun r => -y r) (by intro r; simp [hy])
    ⟨k,by rw [mul_neg]; exact neg_neg_of_pos b⟩
  simp only [mul_neg,sum_neg_distrib] at p
  linarith

lemma short (a : J → ℝ) (pos : 0 ≤ B) (one : ∀ j, |a j| ≤ B)
    (sp : #{j | a j ≠ 0} ≤ 3) : Tail a B := by
  classical
  intro j k n hj hk
  let S := univ.filter fun r => a r ≠ 0
  have jS : j ∈ S := mem_filter.mpr ⟨mem_univ _,hj⟩
  have kS : k ∈ S.erase j := mem_erase.mpr ⟨Ne.symm n,mem_filter.mpr ⟨mem_univ _,hk⟩⟩
  have count : #((S.erase j).erase k) ≤ 1 := by
    rw [card_erase_of_mem kS,card_erase_of_mem jS]
    change #S ≤ 3 at sp
    omega
  have e : ∑ r ∈ S, |a r| = ∑ r, |a r| := by
    apply sum_subset (subset_univ _)
    intro r hr h
    exact abs_eq_zero.mpr (by by_contra g; exact h (mem_filter.mpr ⟨hr,g⟩))
  have m : ∑ r ∈ (S.erase j).erase k, |a r| ≤ B := by
    calc
      _ ≤ ∑ _r ∈ (S.erase j).erase k, B := sum_le_sum fun r _ => one r
      _ = (#((S.erase j).erase k) : ℝ)*B := by simp
      _ ≤ B := by simpa using mul_le_mul_of_nonneg_right (show (#((S.erase j).erase k) : ℝ) ≤ 1 by exact_mod_cast count) pos
  linarith [add_sum_erase S (fun r => |a r|) jS,add_sum_erase (S.erase j) (fun r => |a r|) kS]

lemma budget (a : I → ℝ) (pos : 0 ≤ B) (sq : B^2 = 3)
    (sp : #{i | a i ≠ 0} ≤ 3) (unit : ∑ i, (a i)^2 ≤ 1) : ∑ i, |a i| ≤ B := by
  let S := univ.filter fun i => a i ≠ 0
  have e : ∑ i ∈ S, |a i| = ∑ i, |a i| := by
    apply sum_subset (subset_univ _)
    intro r hr h
    exact abs_eq_zero.mpr (by by_contra g; exact h (mem_filter.mpr ⟨hr,g⟩))
  have t : ∑ i ∈ S, (a i)^2 ≤ 1 :=
    (sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun _ _ _ => sq_nonneg _)).trans unit
  have h : ∑ i ∈ S, 2*B*|a i| ≤ ∑ i ∈ S, (3*(a i)^2+1) := by
    apply sum_le_sum
    intro i _
    have u := sq_nonneg (B*|a i|-1)
    rw [sub_sq,mul_pow,sq_abs,sq] at u
    linarith
  rw [← mul_sum,e,sum_add_distrib,← mul_sum,sum_const,nsmul_eq_mul,mul_one] at h
  have d : (#S : ℝ) ≤ 3 := by exact_mod_cast sp
  by_contra! g
  nlinarith [mul_lt_mul_of_pos_left g (show 0 < B by nlinarith)]

theorem degreeThree (pos : 0 ≤ B) (sq : B^2 = 3)
    (sp : ∀ j, #{i | A i j ≠ 0} ≤ 3) (unit : ∀ j, ∑ i, (A i j)^2 ≤ 1)
    (rows : ∀ i, #{j | A i j ≠ 0} ≤ 3) :
    ∃ y : J → ℝ, (∀ j, |y j| = 1) ∧ ∀ i, |∑ j, A i j*y j| ≤ B := by
  have col := fun j => budget B (fun i => A i j) pos sq (sp j) (unit j)
  apply signing A B pos col
  intro i
  exact short B _ pos (fun j => (single_le_sum (f := fun r => |A r j|)
    (fun _ _ => abs_nonneg _) (mem_univ i)).trans (col j)) (rows i)

/- Seven translates of {0,1,3} modulo seven. -/
def line (i : Fin 7) : Finset (Fin 7) := {i,i+1,i+3}
def plane (b : ℝ) (i j : Fin 7) : ℝ := if j ∈ line i then b/3 else 0

set_option maxRecDepth 4096 in
set_option maxHeartbeats 2000000 in
lemma mono (y : Fin 7 → Bool) :
    ∃ i : Fin 7, y i = y (i+1) ∧ y (i+1) = y (i+3) := by
  have d : ∀ a b c d e f g : Bool,
    (a = b ∧ b = d) ∨
    (b = c ∧ c = e) ∨
    (c = d ∧ d = f) ∨
    (d = e ∧ e = g) ∨
    (e = f ∧ f = a) ∨
    (f = g ∧ g = b) ∨
    (g = a ∧ a = c) := by decide
  rcases d (y 0) (y 1) (y 2) (y 3) (y 4) (y 5) (y 6) with h|h|h|h|h|h|h
  · exact ⟨0,h⟩
  · exact ⟨1,h⟩
  · exact ⟨2,h⟩
  · exact ⟨3,h⟩
  · exact ⟨4,h⟩
  · exact ⟨5,h⟩
  · exact ⟨6,h⟩

lemma planeUnit (sq : B^2 = 3) (j : Fin 7) :
    #{i | plane B i j ≠ 0} ≤ 3 ∧ ∑ i, (plane B i j)^2 = 1 := by
  have d : ∀ k : Fin 7, #{i | k ∈ line i} = 3 := by decide
  have nz : B/3 ≠ 0 := by
    intro h
    have e : B = 0 := by linarith
    rw [e] at sq
    norm_num at sq
  constructor
  · simpa [plane,nz] using (d j).le
  · have e : ∀ i, (plane B i j)^2 = if j ∈ line i then (B/3)^2 else 0 := by
      intro i
      unfold plane
      split <;> simp
    simp only [e,← sum_filter,sum_const,d,nsmul_eq_mul]
    norm_num
    nlinarith

theorem planeLower (pos : 0 ≤ B) (y : Fin 7 → ℝ) (hy : ∀ j, |y j| = 1) :
    ∃ i, |∑ j, plane B i j*y j| = B := by
  obtain ⟨i,a,b⟩ := mono (fun j => decide (0 ≤ y j))
  have eq : ∀ x z : Fin 7, decide (0 ≤ y x) = decide (0 ≤ y z) → y x = y z := by
    intro x z h
    have u := hy x
    have v := hy z
    by_cases p : 0 ≤ y x
    · have q : 0 ≤ y z := of_decide_eq_true (h.symm.trans (decide_eq_true p))
      rw [abs_of_nonneg p] at u
      rw [abs_of_nonneg q] at v
      exact u.trans v.symm
    · have q : ¬ 0 ≤ y z := by intro g; exact p (of_decide_eq_true (h.trans (decide_eq_true g)))
      rw [abs_of_nonpos (le_of_not_ge p)] at u
      rw [abs_of_nonpos (le_of_not_ge q)] at v
      linarith
  have m : ∀ j ∈ line i, y j = y i := by
    intro j hj
    simp only [line,mem_insert,mem_singleton] at hj
    rcases hj with rfl|rfl|rfl
    · rfl
    · exact (eq _ _ a).symm
    · exact (eq _ _ (a.trans b)).symm
  have size : ∀ k, #(line k) = 3 := by decide
  refine ⟨i,?_⟩
  have e : ∑ j, plane B i j*y j = B*y i := by
    simp only [plane,ite_mul,zero_mul,← sum_filter,filter_mem_eq_inter,univ_inter]
    rw [sum_congr rfl (g := fun _ => B/3*y i) (fun j hj => by rw [m j hj]),sum_const,size,nsmul_eq_mul]
    ring
  rw [e,abs_mul,hy,mul_one,abs_of_nonneg pos]

/-- Two heavy pivots 3/5 with disjoint residual pairs of magnitude 14/25.
Either relative sign leaves the same four absolute values. -/
theorem obstruction (s : ℝ) (h : |s| = 1) :
    (3/5 : ℝ)^2 + 2*(14/25 : ℝ)^2 ≤ 1 ∧
    (1:ℝ) < 3*(3/5 : ℝ)^2 ∧
    1 < 2*(14/25 : ℝ)^2 + 2*(s*(14/25))^2 := by
  have u : s^2 = 1 := by rw [← sq_abs,h,one_pow]
  rw [mul_pow,u]
  norm_num

omit [Fintype J] in
lemma move (S : Finset J) (small : #(live A B S) < #S)
    (x : J → ℝ) (hx : ∀ j ∈ S, |x j| < 1) :
    ∃ y : J → ℝ, (∀ j ∈ S, |y j| ≤ 1) ∧ (∃ j ∈ S, |y j| = 1) ∧
      ∀ i ∈ live A B S, ∑ j ∈ S, A i j * (y j - x j) = 0 := by
  obtain ⟨v,⟨j,hj,n⟩,q⟩ := direction A B S small
  obtain ⟨k,hk,m⟩ := exists_min_image (S.filter fun i => v i ≠ 0)
    (fun i => Floating.stop (x i) (v i)) ⟨j,mem_filter.mpr ⟨hj,n⟩⟩
  obtain ⟨a,b⟩ := mem_filter.mp hk
  obtain ⟨p,d,_⟩ := Floating.stop_rule (hx k a) b
  let t := Floating.stop (x k) (v k)
  refine ⟨fun i => x i + t * v i,?_,⟨k,a,d⟩,?_⟩
  · intro i hi
    by_cases e : v i = 0
    · simpa [e] using (hx i hi).le
    · exact (Floating.stop_rule (hx i hi) e).2.2 t p.le (m i (mem_filter.mpr ⟨hi,e⟩))
  · intro i hi
    calc
      _ = t * ∑ j ∈ S, A i j * v j := by
        rw [mul_sum]
        apply sum_congr rfl
        intro j _
        ring
      _ = 0 := by rw [q i hi,mul_zero]


omit [Fintype J] in
lemma fractional (pos : 0 ≤ B) (col : ∀ j, ∑ i, |A i j| ≤ B)
    (S : Finset J) (x : J → ℝ) (hx : ∀ j ∈ S, |x j| < 1) :
    ∃ y : J → ℝ, (∀ j ∈ S, |y j| = 1) ∧ ∀ i, |Floating.err A S x y i| ≤ 2*B := by
  classical
  induction S using Finset.strongInductionOn generalizing x with
  | _ S ih =>
    by_cases ne : S.Nonempty
    case neg =>
      rw [not_nonempty_iff_eq_empty.mp ne]
      exact ⟨x,by simp,fun i => by simp [Floating.err]; linarith⟩
    obtain ⟨z,hz,⟨k,hk,ek⟩,e⟩ := Three.move A B S (small A B col S ne) x hx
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
    by_cases d : i ∈ live A B S
    · have eq : Floating.err A S x y i = Floating.err A T z w i := by
        calc
          _ = Floating.err A S z y i + ∑ j ∈ S, A i j * (z j - x j) := by
            unfold Floating.err
            rw [← sum_add_distrib]
            apply sum_congr rfl
            intro j _
            ring
          _ = Floating.err A S z y i := by rw [e i d,add_zero]
          _ = Floating.err A T z y i := by
            symm
            apply sum_subset st.1
            intro j _ n
            simp [y,n]
          _ = Floating.err A T z w i := sum_congr rfl fun j m => by simp [y,m]
      rw [eq]
      exact q i
    · have m : ∑ j ∈ S, |A i j| ≤ B := le_of_not_gt fun h => d (mem_filter.mpr ⟨mem_univ _,h⟩)
      unfold Floating.err
      apply (abs_sum_le_sum_abs _ _).trans
      calc
        _ ≤ ∑ j ∈ S, 2*|A i j| := by
          apply sum_le_sum
          intro j hj
          rw [abs_mul,mul_comm]
          exact mul_le_mul_of_nonneg_right ((abs_sub _ _).trans (by linarith [hy j hj,hx j hj])) (abs_nonneg _)
        _ ≤ 2*B := by rw [← mul_sum]; linarith

theorem arbitrary (pos : 0 ≤ B) (sq : B^2 = 3)
    (sp : ∀ j, #{i | A i j ≠ 0} ≤ 3) (unit : ∀ j, ∑ i, (A i j)^2 ≤ 1) :
    ∃ y : J → ℝ, (∀ j, |y j| = 1) ∧ ∀ i, |∑ j, A i j*y j| ≤ 2*B := by
  have col := fun j => budget B (fun i => A i j) pos sq (sp j) (unit j)
  obtain ⟨y,h,g⟩ := fractional A B pos col univ (fun _ => 0) (by simp)
  exact ⟨y,fun j => h j (mem_univ _),fun i => by simpa [Floating.err] using g i⟩

end
end Three
#print axioms Three.cancel
#print axioms Three.signing
#print axioms Three.degreeThree
#print axioms Three.planeUnit
#print axioms Three.planeLower
#print axioms Three.obstruction
#print axioms Three.arbitrary
