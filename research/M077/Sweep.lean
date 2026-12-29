import Three

open Finset
namespace Sweep
noncomputable section
variable {I J : Type}

lemma axis (A : I → J → ℝ) (D : Finset I) (S : Finset J) (small : #D < #S) :
    ∃ v : J → ℝ, (∃ j ∈ S, v j ≠ 0) ∧
      ∀ i ∈ D, ∑ j ∈ S, A i j * v j = 0 := by
  classical
  let c : ↥S → ↥D → ℝ := fun j i => A i j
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
  rw [Finset.sum_apply (M := fun _ : ↥D => ℝ)] at e
  rw [← sum_coe_sort]
  simpa [v,c,mul_comm] using e



def Both (S : Finset J) (a : J → ℝ) :=
  (∃ j ∈ S, a j < 0) ∧ (∃ j ∈ S, 0 < a j)

lemma balance (S : Finset J) (a : J → ℝ) (h : Both S a) :
    ∃ c : J → ℝ, (∑ j ∈ S, c j) = 0 ∧ ∀ j, (c j < 0 ↔ a j < 0) ∧ (0 < c j ↔ 0 < a j) := by
  classical
  obtain ⟨⟨j,hj,p⟩,⟨k,hk,q⟩⟩ := h
  let x := ∑ l ∈ S, a l
  have aux : ∀ r ∈ S, (a r < 0 ∧ 0 ≤ x) ∨ (0 < a r ∧ x ≤ 0) →
      ∃ c : J → ℝ, (∑ l ∈ S, c l) = 0 ∧ ∀ l, (c l < 0 ↔ a l < 0) ∧ (0 < c l ↔ 0 < a l) := by
    intro r hr f
    refine ⟨fun l => a l - if l = r then x else 0,?_,?_⟩
    · rw [sum_sub_distrib,sum_ite_eq',ite_eq_left hr]; exact sub_self _
    intro l
    by_cases e : l = r
    · subst l
      simp only [ite_true]
      rcases f with g|g <;> constructor <;> constructor <;> intro <;> linarith
    simp [e]
  rcases le_total 0 x with g|g
  · exact aux j hj (.inl ⟨p,g⟩)
  · exact aux k hk (.inr ⟨q,g⟩)

set_option maxHeartbeats 1200000 in
lemma sweep (A : I → J → ℝ) (u : J → ℝ) (B : ℝ) (pos : 0 ≤ B)
    (D : Finset I) (S : Finset J) (r : ℝ)
    (col : ∀ j ∈ S, |u j| + ∑ i ∈ D, |A i j| ≤ B)
    (big : ∀ i ∈ D, B < ∑ j ∈ S, |A i j|)
    (both : ∀ i ∈ D, Both S (A i))
    (left : 0 ≤ r + ∑ j ∈ S, u j) (right : r - ∑ j ∈ S, u j ≤ 0) :
    ∃ y : J → ℝ, (∀ j, |y j| = 1) ∧
      (∀ i ∈ D, Both S (fun j => A i j*y j)) ∧ |r + ∑ j ∈ S, u j*y j| ≤ B := by
  classical
  induction S using Finset.strongInductionOn generalizing D r with
  | _ S ih =>
    by_cases size : ∑ j ∈ S, |u j| ≤ B
    · by_cases z : 0 ≤ r
      · refine ⟨fun _ => -1,by simp,?_,?_⟩
        · intro i hi
          obtain ⟨⟨j,hj,a⟩,⟨k,hk,b⟩⟩ := both i hi
          exact ⟨⟨k,hk,by simpa using b⟩,⟨j,hj,by simpa using a⟩⟩
        · simp only [mul_neg,mul_one,sum_neg_distrib]
          exact abs_le.mpr (by constructor <;> linarith [(abs_le.mp ((abs_sum_le_sum_abs _ _).trans size)).2])
      refine ⟨fun _ => 1,by simp,by simpa using both,?_⟩
      simp only [mul_one]
      exact abs_le.mpr (by constructor <;> linarith [(abs_le.mp ((abs_sum_le_sum_abs _ _).trans size)).2])
    have rank : #D + 1 < #S := by
      have upper : (∑ j ∈ S, |u j|) + (∑ i ∈ D, ∑ j ∈ S, |A i j|) ≤ (#S : ℝ)*B := by
        rw [show (∑ i ∈ D, ∑ j ∈ S, |A i j|) = ∑ j ∈ S, ∑ i ∈ D, |A i j| from sum_comm,← sum_add_distrib]
        simpa using (sum_le_sum col)
      have lower : (#D : ℝ)*B ≤ ∑ i ∈ D, ∑ j ∈ S, |A i j| := by
        simpa using (sum_le_sum (fun i hi => (big i hi).le))
      by_contra! g
      have n : (#S : ℝ) ≤ (#D : ℝ)+1 := by exact_mod_cast g
      linarith [mul_le_mul_of_nonneg_right n pos]
    have ne : S.Nonempty := card_pos.mp (by omega)
    obtain ⟨k,hk⟩ := ne
    have exist : ∀ i, ∃ c : J → ℝ, i ∈ D → (∑ j ∈ S, c j) = 0 ∧
        ∀ j, (c j < 0 ↔ A i j < 0) ∧ (0 < c j ↔ 0 < A i j) := by
      intro i
      by_cases h : i ∈ D
      · obtain ⟨c,g⟩ := balance S _ (both i h)
        exact ⟨c,fun _ => g⟩
      exact ⟨fun _ => 0,fun g => (h g).elim⟩
    choose C hc using exist
    obtain ⟨w,⟨l,hl,wl⟩,e⟩ := axis C D (S.erase k) (by rw [card_erase_of_mem hk]; omega)
    let v := fun j => if j = k then (0 : ℝ) else w j
    have eq : ∀ i ∈ D, ∑ j ∈ S, C i j*v j = 0 := by
      intro i hi
      rw [← add_sum_erase S _ hk]
      simp only [v,ite_true,mul_zero,zero_add]
      rw [← e i hi]
      exact sum_congr rfl fun j hj => by rw [ite_eq_right (mem_erase.mp hj).1]
    let H := fun t : ℝ => r + ∑ j ∈ S, u j * (if v j ≤ t then -1 else 1)
    obtain ⟨m,hm,hmax⟩ := exists_max_image S v ⟨k,hk⟩
    have last : H (v m) ≤ 0 := by
      have q : H (v m) = r - ∑ j ∈ S, u j := by
        unfold H
        rw [sub_eq_add_neg,← sum_neg_distrib]
        exact congrArg (r + ·) (sum_congr rfl fun j hj => by simp [hmax j hj])
      exact q.trans_le right
    obtain ⟨p,hp,first⟩ := exists_min_image (S.filter fun j => H (v j) ≤ 0) v
      ⟨m,mem_filter.mpr ⟨hm,last⟩⟩
    let t := v p
    let T := S.filter (fun j => v j = t)
    have st : T ⊂ S := by
      refine ⟨filter_subset _ _,fun g => ?_⟩
      have x : v k = t := (mem_filter.mp (g hk)).2
      have z : v l = t := (mem_filter.mp (g (mem_erase.mp hl).2)).2
      exact wl (by simpa [v,(mem_erase.mp hl).1] using z.trans x.symm)
    let R := S \ T
    let d := fun j => if v j < t then (-1 : ℝ) else 1
    let b := r + ∑ j ∈ R, u j*d j
    have lo : 0 ≤ r + ∑ j ∈ S, u j*d j := by
      by_cases any : (S.filter fun j => v j < t).Nonempty
      · obtain ⟨a,ha,g⟩ := exists_max_image _ v any
        obtain ⟨aS,lt⟩ := mem_filter.mp ha
        have u0 : 0 < H (v a) := lt_of_not_ge fun h => lt.not_ge (first a (mem_filter.mpr ⟨aS,h⟩))
        apply u0.le.trans
        apply le_of_eq
        refine congrArg (r + ·) (sum_congr rfl fun j hj => ?_)
        have u1 : v j ≤ v a ↔ v j < t := ⟨fun h => h.trans_lt lt,fun h => g j (mem_filter.mpr ⟨hj,h⟩)⟩
        simp only [d,u1]
      apply left.trans
      apply le_of_eq
      refine congrArg (r + ·) (sum_congr rfl fun j hj => ?_)
      have u1 : ¬ v j < t := fun h => any ⟨j,mem_filter.mpr ⟨hj,h⟩⟩
      simp [d,u1]
    have splitSum : ∀ f : J → ℝ, ∑ j ∈ S, f j = (∑ j ∈ R, f j) + ∑ j ∈ T, f j :=
      fun f => (sum_sdiff st.1).symm
    have ltie : 0 ≤ b + ∑ j ∈ T, u j := by
      rw [splitSum] at lo
      have x : ∑ j ∈ T, u j*d j = ∑ j ∈ T, u j :=
        sum_congr rfl fun j hj => by simp [d,(mem_filter.mp hj).2]
      rw [x] at lo
      simpa only [b,add_assoc] using lo
    have rtie : b - ∑ j ∈ T, u j ≤ 0 := by
      have z : H t ≤ 0 := (mem_filter.mp hp).2
      unfold H at z
      rw [splitSum] at z
      have x : ∑ j ∈ T, u j*(if v j ≤ t then -1 else 1) = -(∑ j ∈ T, u j) := by
        rw [← sum_neg_distrib]
        exact sum_congr rfl fun j hj => by simp [(mem_filter.mp hj).2]
      have q : ∑ j ∈ R, u j*(if v j ≤ t then -1 else 1) = ∑ j ∈ R, u j*d j := by
        apply sum_congr rfl
        intro j hj
        obtain ⟨s,n⟩ := mem_sdiff.mp hj
        have ne : v j ≠ t := fun h => n (mem_filter.mpr ⟨s,h⟩)
        simp only [d,le_iff_lt_or_eq,ne,or_false]
      rw [x,q] at z
      simpa only [b,sub_eq_add_neg,add_assoc] using z
    let E := D.filter fun i => ∀ j ∈ R, A i j = 0
    have c : ∀ j ∈ T, |u j| + ∑ i ∈ E, |A i j| ≤ B := by
      intro j hj
      exact le_trans (add_le_add le_rfl (sum_le_sum_of_subset_of_nonneg
        (filter_subset _ _) (fun i _ _ => abs_nonneg _))) (col j (st.1 hj))
    have g : ∀ i ∈ E, B < ∑ j ∈ T, |A i j| := by
      intro i hi
      obtain ⟨p0,q⟩ := mem_filter.mp hi
      have f := big i p0
      rw [splitSum,sum_eq_zero (fun j hj => by rw [q j hj,abs_zero]),zero_add] at f
      exact f
    have o : ∀ i ∈ E, Both T (A i) := by
      intro i hi
      obtain ⟨p0,q⟩ := mem_filter.mp hi
      obtain ⟨⟨j,hj,a⟩,⟨z,hz,f⟩⟩ := both i p0
      exact ⟨⟨j,by by_contra h; exact a.ne (q j (mem_sdiff.mpr ⟨hj,h⟩)),a⟩,
        ⟨z,by by_contra h; exact f.ne' (q z (mem_sdiff.mpr ⟨hz,h⟩)),f⟩⟩
    obtain ⟨y,hy,hyb,hyu⟩ := ih T st E b c g o ltie rtie
    let z := fun j => if j ∈ T then y j else d j
    refine ⟨z,?_,?_,?_⟩
    · intro j
      unfold z d
      split
      · exact hy j
      split <;> simp
    · intro i hi
      by_cases a : i ∈ E
      · obtain ⟨⟨j,hj,f⟩,⟨w',hw',f'⟩⟩ := hyb i a
        exact ⟨⟨j,st.1 hj,by simpa [z,hj] using f⟩,⟨w',st.1 hw',by simpa [z,hw'] using f'⟩⟩
      have n : ¬ ∀ j ∈ R, A i j = 0 := fun h => a (mem_filter.mpr ⟨hi,h⟩)
      push Not at n
      obtain ⟨j,hj,an⟩ := n
      obtain ⟨s,nj⟩ := mem_sdiff.mp hj
      have nv : v j ≠ t := fun h => nj (mem_filter.mpr ⟨s,h⟩)
      obtain ⟨zero,sign⟩ := hc i hi
      let F := fun x => C i x*(v x-t)
      have eq0 : ∑ x ∈ S, F x = 0 := by
        simp only [F,mul_sub,sum_sub_distrib,← sum_mul,zero,eq i hi,zero_mul,sub_zero]
      have cn : C i j ≠ 0 := by
        rcases lt_or_gt_of_ne an with h|h
        · exact ((sign j).1.mpr h).ne
        · exact ((sign j).2.mpr h).ne'
      have fn : F j ≠ 0 := mul_ne_zero cn (sub_ne_zero.mpr nv)
      obtain ⟨x,hx,f⟩ := Three.mixed S F eq0 ⟨j,s,fn⟩
      obtain ⟨x',hx',f'⟩ := Three.mixed S (fun x => -F x)
        (by rw [sum_neg_distrib,eq0,neg_zero]) ⟨j,s,neg_ne_zero.mpr fn⟩
      have rel : ∀ l ∈ S, F l ≠ 0 → (F l < 0 ↔ A i l*z l < 0) ∧ (0 < F l ↔ 0 < A i l*z l) := by
        intro l hl nl
        have nlt : v l ≠ t := by intro h; apply nl; simp [F,h]
        have lt : l ∉ T := fun h => nlt (mem_filter.mp h).2
        rcases lt_or_gt_of_ne nlt with h|h
        · simp [F,z,lt,d,h,mul_neg_iff,mul_pos_iff,not_lt.mpr h.le,
            (sign l).1,(sign l).2,sub_pos,sub_neg]
        · simp [F,z,lt,d,h,not_lt.mpr h.le,mul_neg_iff,(sign l).1,(sign l).2,sub_pos,sub_neg]
      exact ⟨⟨x,hx,(rel x hx f.ne).1.mp f⟩,
        ⟨x',hx',(rel x' hx' (neg_neg_iff_pos.mp f').ne').2.mp (neg_neg_iff_pos.mp f')⟩⟩
    · rw [splitSum]
      have a : ∑ j ∈ R, u j*z j = ∑ j ∈ R, u j*d j :=
        sum_congr rfl fun j hj => by simp [z,(mem_sdiff.mp hj).2]
      have f : ∑ j ∈ T, u j*z j = ∑ j ∈ T, u j*y j :=
        sum_congr rfl fun j hj => by simp [z,hj]
      rw [a,f,← add_assoc]
      exact hyu

variable [Fintype I] [Fintype J]

theorem oneHub (A : I → J → ℝ) (B : ℝ) (pos : 0 ≤ B)
    (col : ∀ j, ∑ i, |A i j| ≤ B) (p : I)
    (tail : ∀ i, i ≠ p → Three.Tail (A i) B) :
    ∃ y : J → ℝ, (∀ j, |y j| = 1) ∧ ∀ i, |∑ j, A i j*y j| ≤ B := by
  classical
  let C := fun i j => if i = p then (0 : ℝ) else Three.core (A i) B j
  have le : ∀ i j, |C i j| ≤ |A i j| := by
    intro i j
    unfold C Three.core
    split
    · simp
    split <;> simp
  have c : ∀ j, ∑ i, |C i j| ≤ B := fun j =>
    (sum_le_sum (fun i _ => le i j)).trans (col j)
  let D := Three.live C B univ
  obtain ⟨w,hw,g⟩ := Three.cancel C B pos c univ
  have start : ∃ x : J → ℝ, (∀ j, |x j| = 1) ∧
      (∀ i ∈ D, Both univ (fun j => C i j*x j)) ∧ 0 ≤ ∑ j, A p j*x j := by
    rcases le_total 0 (∑ j, A p j*w j) with t|t
    · exact ⟨w,hw,g,t⟩
    refine ⟨fun j => -w j,fun j => by simp [hw],?_,by simpa [mul_neg,sum_neg_distrib] using t⟩
    intro i hi
    obtain ⟨⟨j,hj,a⟩,⟨k,hk,b⟩⟩ := g i hi
    exact ⟨⟨k,hk,by simpa using b⟩,⟨j,hj,by simpa using a⟩⟩
  obtain ⟨x,hx,q,t⟩ := start
  let M := fun i j => C i j*x j
  let u := fun j => A p j*x j
  have h : ∀ j ∈ (univ : Finset J), |u j| + ∑ i ∈ D, |M i j| ≤ B := by
    intro j _
    have sub : D ⊆ univ.erase p := by
      intro i hi
      refine mem_erase.mpr ⟨?_,mem_univ _⟩
      intro e
      subst i
      have z : B < ∑ j, |C p j| := (mem_filter.mp hi).2
      simp [C] at z
      exact pos.not_gt z
    simp only [u,M,abs_mul,hx,mul_one]
    apply le_trans _ (col j)
    rw [← add_sum_erase univ (fun i => |A i j|) (mem_univ p)]
    exact add_le_add le_rfl ((sum_le_sum (fun i _ => le i j)).trans
      (sum_le_sum_of_subset_of_nonneg sub (fun _ _ _ => abs_nonneg _)))
  have big : ∀ i ∈ D, B < ∑ j, |M i j| := by
    intro i hi
    simp only [M,abs_mul,hx,mul_one]
    exact (mem_filter.mp hi).2
  obtain ⟨v,hv,m,s⟩ := sweep M u B pos D univ 0 h big q (by simpa [u] using t) (by simpa [u] using t)
  let y := fun j => x j*v j
  have hy : ∀ j, |y j| = 1 := fun j => by simp [y,abs_mul,hx,hv]
  refine ⟨y,hy,fun i => ?_⟩
  by_cases e : i = p
  · simpa only [e,zero_add,u,y,mul_assoc] using s
  by_cases z : (∑ j, |A i j|) ≤ B
  · apply (abs_sum_le_sum_abs _ _).trans
    simp only [abs_mul,hy,mul_one]
    exact z
  have di : i ∈ D := mem_filter.mpr ⟨mem_univ _,by
    simpa [C,e] using Three.retain B (A i) (tail i e) (lt_of_not_ge z)⟩
  obtain ⟨⟨j,_,a⟩,⟨k,_,b⟩⟩ := m i di
  simp only [M,C,e,ite_false,mul_assoc] at a b
  refine abs_le.mpr ⟨?_,Three.boundOne B _ y hy ⟨j,a⟩⟩
  have n := Three.boundOne B (A i) (fun j => -y j) (by intro j; simp [hy])
    ⟨k,by rw [mul_neg]; exact neg_neg_of_pos b⟩
  simp only [mul_neg,sum_neg_distrib] at n
  linarith

theorem komlos (A : I → J → ℝ) (B : ℝ) (pos : 0 ≤ B) (sq : B^2 = 3)
    (sp : ∀ j, #{i | A i j ≠ 0} ≤ 3) (unit : ∀ j, ∑ i, (A i j)^2 ≤ 1)
    (p : I) (rows : ∀ i, i ≠ p → #{j | A i j ≠ 0} ≤ 3) :
    ∃ y : J → ℝ, (∀ j, |y j| = 1) ∧ ∀ i, |∑ j, A i j*y j| ≤ B := by
  have col := fun j => Three.budget B (fun i => A i j) pos sq (sp j) (unit j)
  apply oneHub A B pos col p
  intro i n
  exact Three.short B _ pos (fun j => (single_le_sum (f := fun r => |A r j|)
    (fun _ _ => abs_nonneg _) (mem_univ i)).trans (col j)) (rows i n)

end
end Sweep
#print axioms Sweep.sweep
#print axioms Sweep.oneHub
#print axioms Sweep.komlos
