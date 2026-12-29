import Owner

/-! Sharp signing for columns of support at most two and column ℓ¹ norm at most 2c.
The hypothesis is expressed by singleton and distinct-pair inequalities. -/
namespace Sharp
open Finset Owner
noncomputable section
variable {I J : Type} [Fintype I] [Fintype J] [DecidableEq I] [DecidableEq J]
variable {A : I → J → ℝ} {c : ℝ}

structure OK (A : I → J → ℝ) (c : ℝ) : Prop where
  sp : Floating.sparse A
  one : ∀ i j, |A i j| ≤ 2*c
  two : ∀ i r j, i ≠ r → |A i j| + |A r j| ≤ 2*c

def covers (S : Finset J) (A : I → J → ℝ) := ∀ i j, A i j ≠ 0 → j ∈ S
def free (A : I → J → ℝ) (c : ℝ) (i : I) :=
  ∀ j, A i j ≠ 0 → ∀ r, r ≠ i → |A r j| ≤ c

def solves (A : I → J → ℝ) (c : ℝ) := good A (fun _ => 0) (fun _ => 2*c)

def strong (A : I → J → ℝ) (c : ℝ) :=
  solves A c ∧ ∀ (i : I) (m : ℝ), 0 ≤ m → (∀ j, |A i j| ≤ m) → free A c i →
    good A (fun _ => 0) (fun r => if r = i then m else 2*c)

def below (S : Finset J) (c : ℝ) (I : Type) [Fintype I] [DecidableEq I] :=
  ∀ T : Finset J, T ⊂ S → ∀ B : I → J → ℝ, OK B c → covers T B → strong B c

variable {S : Finset J}

omit [Fintype J] [DecidableEq I] in
lemma eraseOK (h : OK A c) (p : 0 ≤ c) (U : Finset J) :
    OK (fun i j => if j ∈ U then 0 else A i j) c := by
  constructor
  · intro j
    by_cases k : j ∈ U
    · simp [k]
    simpa [k] using h.sp j
  · intro i j
    by_cases k : j ∈ U
    · simp [k] <;> linarith
    simpa [k] using h.one i j
  · intro i r j n
    by_cases k : j ∈ U
    · simp [k] <;> linarith
    simpa [k] using h.two i r j n

/-- Delete the only column touching i, then choose its sign at the other end. -/
lemma leaf (h : OK A c) (p : 0 ≤ c) (cv : covers S A) (ih : below S c I)
    (i : I) (j : J) (a : A i j ≠ 0) (only : ∀ k, k ≠ j → A i k = 0) :
    solves A c := by
  let B := put A j 0
  have eqB : B = fun i l => if l ∈ ({j} : Finset J) then 0 else A i l := by
    funext x l
    simp [B,put]
  have hb : OK B c := by rw [eqB]; exact eraseOK h p {j}
  have cb : covers (S.erase j) B := by
    intro r k nz
    by_cases e : k = j
    · simp [B,put,e] at nz
    exact mem_erase.mpr ⟨e,cv r k (by simpa [B,put,e] using nz)⟩
  have sol := (ih _ (erase_ssubset (cv i j a)) B hb cb).1
  by_cases ex : ∃ r, r ≠ i ∧ A r j ≠ 0
  case neg =>
    apply Owner.singleton j i
    · intro r n; by_contra d; exact ex ⟨r,n,d⟩
    · simpa using h.one i j
    exact sol
  obtain ⟨r,n,b⟩ := ex
  let C := put A j (fun x => if x = i then 0 else A x j)
  have sc : solves C c := by
    apply Owner.singleton j r
    · intro x xr
      by_cases xi : x = i
      · simp [C,put,xi]
      simp [C,put,xi,remote h.sp a n b xi xr]
    · simpa [C,put,n] using h.one r j
    · have e : put C j 0 = B := by
        funext x k
        by_cases d : k = j <;> simp [C,B,put,d]
      rw [e]; exact sol
  obtain ⟨y,hy,g⟩ := sc
  refine ⟨y,hy,fun x => ?_⟩
  by_cases xi : x = i
  · subst x
    unfold load
    rw [sum_eq_single j]
    · simpa [abs_mul,hy] using h.one i j
    · intro k _ ne; rw [only k ne,zero_mul]
    · simp
  · have e : load A y x = load C y x := by
      apply sum_congr rfl
      intro k _
      by_cases d : k = j <;> simp [C,put,d,xi]
    rw [e]; exact g x

/-- At a source the two remote coefficients are at most c. Their sum
at a collision, or their combined column at distinct rows, fits 2c. -/
lemma contraction (h : OK A c) (p : 0 ≤ c) (cv : covers S A) (ih : below S c I)
    (i : I) (fr : free A c i) (m : ℝ) (bound : ∀ j, |A i j| ≤ m)
    (many : ∃ j k, j ≠ k ∧ 0 < |A i j| ∧ 0 < |A i k|) :
    good A (fun _ => 0) (fun r => if r = i then m else 2*c) := by
  obtain ⟨j,k,n,d,f,rank⟩ := peak (A i) 0 many
  have a := abs_pos.mp (d.trans_le f)
  have b := abs_pos.mp d
  obtain ⟨s,hs,e⟩ := oppose _ _ f
  apply liftPair i j k n s hs e (by simpa using bound j)
  let N := fun r => if r = i then |A i k| else 2*c
  have recu : ∀ v : I → ℝ, v i = 0 → (∀ r, |v r| ≤ c) → #{r | v r ≠ 0} ≤ 2 →
      good (put (put A k 0) j v) (fun _ => 0) N := by
    intro v vi l sz
    let B := put (put A k 0) j v
    have ok : OK B c := by
      constructor
      · intro u
        by_cases uj : u = j
        · simpa [B,put,uj] using sz
        by_cases uk : u = k
        · simp [B,put,uk,Ne.symm n]
        simpa [B,put,uk,uj] using h.sp u
      · intro r u
        by_cases uj : u = j
        · simpa [B,put,uj] using (show |v r| ≤ 2*c by linarith [l r])
        by_cases uk : u = k
        · simp [B,put,uk,Ne.symm n]; linarith
        simpa [B,put,uk,uj] using h.one r u
      · intro r x u rx
        by_cases uj : u = j
        · simpa [B,put,uj] using (show |v r| + |v x| ≤ 2*c by linarith [l r,l x])
        by_cases uk : u = k
        · simp [B,put,uk,Ne.symm n]; linarith
        simpa [B,put,uk,uj] using h.two r x u rx
    have cb : covers (S.erase k) B := by
      intro r u nz
      by_cases uj : u = j
      · subst u; exact mem_erase.mpr ⟨n,cv i j a⟩
      by_cases uk : u = k
      · simp [B,put,uk,Ne.symm n] at nz
      exact mem_erase.mpr ⟨uk,cv r u (by simpa [B,put,uk,uj] using nz)⟩
    apply (ih _ (erase_ssubset (cv i k b)) B ok cb).2 i _ d.le
    · intro u
      by_cases uj : u = j
      · simp [B,put,uj,vi]
      by_cases uk : u = k
      · simp [B,put,uk,Ne.symm n]
      simpa [B,put,uj,uk] using rank u uj
    · intro u nz r ri
      by_cases uj : u = j
      · simp [B,put,uj,vi] at nz
      by_cases uk : u = k
      · simp [B,put,uk,Ne.symm n] at nz
      simpa [B,put,uj,uk] using fr u (by simpa [B,put,uj,uk] using nz) r ri
  have first := fr j a
  have second : ∀ r, r ≠ i → |s*A r k| ≤ c := by
    intro r rne
    rw [abs_mul,hs,one_mul]
    exact fr k b r rne
  rw [show (fun r => if r = i then |A i k| else if r = i then m else 2*c) = N by
    funext r; by_cases z : r = i <;> simp [N,z]]
  by_cases clash : ∃ r, r ≠ i ∧ A r j ≠ 0 ∧ A r k ≠ 0
  · obtain ⟨r,ri,rj,rk⟩ := clash
    apply Owner.singleton j r
    · intro x xr
      by_cases xi : x = i
      · simp [merge,put,xi]
      simp [merge,put,xi,remote h.sp a ri rj xi xr,remote h.sp b ri rk xi xr]
    · simp only [merge,put,ite_true,ite_eq_right ri]
      rw [show N r = 2*c by simp [N,ri],add_zero]
      exact (abs_add_le _ _).trans (by linarith [first r ri,second r ri])
    · have eq : put (merge A i j k s) j 0 = put (put A k 0) j 0 := by
        funext x y
        by_cases yj : y = j <;> simp [merge,put,yj]
      rw [eq]
      exact recu 0 rfl (fun x => by simpa using p) (by simp)
  · unfold merge
    apply recu
    · simp
    · intro r
      by_cases ri : r = i
      · simpa [ri] using p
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
      exact (card_union_le X Y).trans (Nat.add_le_add (remCount h.sp a) (remCount h.sp b))


omit [Fintype I] [Fintype J] [DecidableEq J] in
/-- In the absence of a source, following incoming heavy edges on the
finite active set yields a permutation on a nonempty subset. -/
lemma ringSet (D : Finset I) (ne : D.Nonempty)
    (edge : ∀ i ∈ D, ∃ r ∈ D, ∃ j, r ≠ i ∧ A i j ≠ 0 ∧ c < |A r j|) :
    ∃ (T : Finset I) (f : I → I) (e : I → J), T.Nonempty ∧
      T.image f = T ∧ Set.InjOn f (↑T : Set I) ∧
      ∀ i ∈ T, f i ≠ i ∧ A i (e i) ≠ 0 ∧ c < |A (f i) (e i)| := by
  classical
  obtain ⟨x,hx⟩ := ne
  obtain ⟨_,_,j,_⟩ := edge x hx
  have ch : ∀ i : I, ∃ r : I, ∃ l : J, i ∈ D →
      r ∈ D ∧ r ≠ i ∧ A i l ≠ 0 ∧ c < |A r l| := by
    intro i
    by_cases d : i ∈ D
    · obtain ⟨r,rD,l,q⟩ := edge i d
      exact ⟨r,l,fun _ => ⟨rD,q⟩⟩
    · exact ⟨x,j,fun k => (d k).elim⟩
  choose f e h using ch
  let P := fun T : Finset I => T.Nonempty ∧ T.image f ⊆ T
  have m : P D := by
    refine ⟨⟨x,hx⟩,?_⟩
    intro z hz
    obtain ⟨i,hi,rfl⟩ := mem_image.mp hz
    exact (h i hi).1
  obtain ⟨T,ht,minimal⟩ := exists_min_image (D.powerset.filter P) Finset.card
    ⟨D,mem_filter.mpr ⟨mem_powerset.mpr (Subset.refl _),m⟩⟩
  obtain ⟨s,d,g⟩ := mem_filter.mp ht
  have sub := mem_powerset.mp s
  have pp : P (T.image f) := by
    refine ⟨d.image f,?_⟩
    intro v hv
    obtain ⟨z,hz,rfl⟩ := mem_image.mp hv
    exact mem_image_of_mem f (g hz)
  have eq : T.image f = T := eq_of_subset_of_card_le g
    (minimal _ (mem_filter.mpr ⟨mem_powerset.mpr (Subset.trans g sub),pp⟩))
  exact ⟨T,f,e,d,eq,card_image_iff.mp (congrArg Finset.card eq),
    fun i hi => (h i (sub hi)).2⟩

omit [Fintype I] in
/-- If a row is not a reset, its incoming sign is determined at a
strictly smaller heavy magnitude. Ties always permit a reset. -/
lemma propagate (T : Finset I) (f : I → I) (a b r : I → ℝ)
    (h : ∀ i ∈ T, |r i| ≤ 2*c ∧ |a i| ≤ |b i| ∧ |b i| ≤ 2*c ∧
      |a i| + |b (f i)| ≤ 2*c) :
    ∃ y : I → Bool, ∀ i ∈ T, ∀ u : Bool,
      (|a i| + |b i| ≤ 2*c ∨ u = y (f i)) →
      |r i + Hub.val u (a i) + Hub.val (y i) (b i)| ≤ 2*c := by
  induction T using Finset.strongInductionOn with
  | _ T ih =>
    by_cases emp : T.Nonempty
    case neg =>
      exact ⟨fun _ => true,fun i hi => (emp ⟨i,hi⟩).elim⟩
    obtain ⟨x,hx,g⟩ := exists_max_image T (fun i => |b i|) emp
    obtain ⟨z,q⟩ := ih _ (erase_ssubset hx) (fun i hi => h i (mem_erase.mp hi).2)
    have avoid : ∀ i ∈ T, f i = x → |a i| + |b i| ≤ 2*c := by
      intro i hi e
      have k := (h i hi).2.2.2
      rw [e] at k
      linarith [g i hi]
    obtain ⟨p,d,w,_⟩ := h x hx
    have sel : ∃ s : Bool, ∀ u : Bool,
        (|a x| + |b x| ≤ 2*c ∨ u = z (f x)) →
        |r x + Hub.val u (a x) + Hub.val s (b x)| ≤ 2*c := by
      by_cases k : |a x| + |b x| ≤ 2*c
      · obtain ⟨s,hs⟩ := Hub.reset p d k
        exact ⟨s,fun u _ => hs u⟩
      · obtain ⟨s,hs⟩ := Hub.plus (z (f x)) p d w
        exact ⟨s,fun u e => by rw [e.resolve_left k]; exact hs⟩
    obtain ⟨s,hs⟩ := sel
    let y := fun i => if i = x then s else z i
    refine ⟨y,?_⟩
    intro i hi u cond
    have back : |a i| + |b i| ≤ 2*c ∨ u = z (f i) := by
      by_cases eq : f i = x
      · exact .inl (avoid i hi eq)
      simpa [y,eq] using cond
    by_cases n : i = x
    · subst i; simpa [y] using hs u back
    simpa [y,n] using q i (mem_erase.mpr ⟨n,hi⟩) u back

lemma cycle (h : OK A c) (p : 0 ≤ c) (cv : covers S A) (ih : below S c I)
    (T : Finset I) (f : I → I) (e : I → J) (ne : T.Nonempty)
    (eq : T.image f = T) (inj : Set.InjOn f (↑T : Set I))
    (edge : ∀ i ∈ T, f i ≠ i ∧ A i (e i) ≠ 0 ∧ c < |A (f i) (e i)|) :
    solves A c := by
  classical
  have ft : ∀ i ∈ T, f i ∈ T := fun i hi => by rw [← eq]; exact mem_image_of_mem f hi
  have heavy : ∀ i ∈ T, A (f i) (e i) ≠ 0 :=
    fun i hi => abs_pos.mp (p.trans_lt (edge i hi).2.2)
  have ei : Set.InjOn e (↑T : Set I) := by
    intro i hi j hj k
    apply inj hi hj
    by_contra n
    have u := h.two (f i) (f j) (e j) n
    have v := (edge i hi).2.2
    rw [k] at v
    linarith [(edge j hj).2.2]
  let U := T.image e
  let B := fun (i : I) j => if j ∈ U then (0 : ℝ) else A i j
  have sub : S \ U ⊂ S := by
    obtain ⟨i,hi⟩ := ne
    refine ⟨sdiff_subset,fun z => ?_⟩
    exact (mem_sdiff.mp (z (cv i (e i) (edge i hi).2.1))).2 (mem_image_of_mem e hi)
  have cov : covers (S \ U) B := by
    intro i j m
    by_cases k : j ∈ U
    · simp [B,k] at m
    exact mem_sdiff.mpr ⟨cv i j (by simpa [B,k] using m),k⟩
  obtain ⟨y,hy,g⟩ := (ih _ sub B (eraseOK h p U) cov).1
  have bg : ∀ r, |load B y r| ≤ 2*c := fun r => by simpa using g r
  let a := fun i => A (f i) (e (f i))
  let b := fun i => A (f i) (e i)
  let r := fun i => load B y (f i)
  have cond : ∀ i ∈ T, |r i| ≤ 2*c ∧ |a i| ≤ |b i| ∧ |b i| ≤ 2*c ∧
      |a i| + |b (f i)| ≤ 2*c := by
    intro i hi
    have w := h.two (f i) (f (f i)) (e (f i)) (Ne.symm (edge _ (ft i hi)).1)
    refine ⟨bg _,?_,h.one _ _,w⟩
    unfold a b
    linarith [(edge i hi).2.2,(edge (f i) (ft i hi)).2.2]
  obtain ⟨v,hv⟩ := propagate T f a b r cond
  let z := fun j => if k : j ∈ U then Hub.val (v (mem_image.mp (show j ∈ T.image e from k)).choose) 1 else y j
  have ze : ∀ i ∈ T, z (e i) = Hub.val (v i) 1 := by
    intro i hi
    have m : e i ∈ T.image e := mem_image_of_mem e hi
    unfold z
    rw [dite_eq_left m,ei (mem_image.mp m).choose_spec.1 hi (mem_image.mp m).choose_spec.2]
  have outside : ∀ x l, l ∉ U → A x l * z l - B x l * y l = 0 := by
    intro x l n; simp [B,z,n]
  have valEq : ∀ x i, i ∈ T →
      A x (e i)*z (e i) - B x (e i)*y (e i) = Hub.val (v i) (A x (e i)) := by
    intro x i hi
    have m : e i ∈ U := mem_image_of_mem e hi
    rw [ze i hi]
    cases w : v i <;> simp [B,m,Hub.val]
  have far : ∀ i ∈ T, ∀ x, x ≠ i → x ≠ f i → A x (e i) = 0 :=
    fun i hi x xi xf => remote h.sp (edge i hi).2.1 (edge i hi).1 (heavy i hi) xi xf
  refine ⟨z,?_,?_⟩
  · intro j
    unfold z
    split
    · rw [Hub.mag,abs_one]
    exact hy j
  intro x
  rw [add_zero]
  by_cases xt : x ∈ T
  case neg =>
    have d : load A z x = load B y x := by
      apply sum_congr rfl
      intro l _
      by_cases m : l ∈ U
      · obtain ⟨i,hi,rfl⟩ := mem_image.mp m
        have k := far i hi x (by rintro rfl; contradiction)
          (by intro E; exact xt (E.symm ▸ ft i hi))
        simp [B,k,m]
      exact sub_eq_zero.mp (outside x l m)
    rw [d]; exact bg x
  have xm : x ∈ T.image f := by rw [eq]; exact xt
  obtain ⟨i,hi,rfl⟩ := mem_image.mp xm
  have fi := ft i hi
  have n : e (f i) ≠ e i := fun k => (edge i hi).1 (ei fi hi k)
  have d : load A z (f i) - load B y (f i) =
      Hub.val (v (f i)) (a i) + Hub.val (v i) (b i) := by
    unfold load
    rw [← sum_sub_distrib]
    have ss : ({e (f i),e i} : Finset J) ⊆ univ := subset_univ _
    rw [← sum_subset ss, sum_insert (by simp [n]),sum_singleton,valEq _ _ fi,valEq _ _ hi]
    · intro l _ miss
      by_cases m : l ∈ U
      · obtain ⟨j,hj,rfl⟩ := mem_image.mp m
        have k := far j hj (f i)
          (by intro a'; apply miss; rw [a']; simp)
          (by intro a'; have w := inj hi hj a'; apply miss; rw [w]; simp)
        simp [B,k,m]
      exact outside _ _ m
  have d' : load A z (f i) = r i + Hub.val (v (f i)) (a i) + Hub.val (v i) (b i) := by
    unfold r
    linarith
  rw [d']
  exact hv i hi _ (.inr rfl)

theorem inductionStep (h : OK A c) (p : 0 ≤ c) (cv : covers S A) (ih : below S c I) :
    strong A c := by
  classical
  have basic : solves A c := by
    let D := univ.filter (fun i => ∃ j, A i j ≠ 0)
    by_cases empty : D.Nonempty
    case neg =>
      have z : ∀ i j, A i j = 0 := by
        intro i j
        by_contra g
        exact empty ⟨i,mem_filter.mpr ⟨mem_univ _,j,g⟩⟩
      exact ⟨fun _ => 1,fun _ => abs_one,fun i => by simp [load,z] <;> linarith⟩
    by_cases src : ∃ i ∈ D, free A c i
    · obtain ⟨i,hi,fr⟩ := src
      obtain ⟨j,a⟩ := (mem_filter.mp hi).2
      by_cases pair : ∃ k, k ≠ j ∧ A i k ≠ 0
      · obtain ⟨k,n,b⟩ := pair
        have g := contraction h p cv ih i fr (2*c) (h.one i)
          ⟨j,k,Ne.symm n,abs_pos.mpr a,abs_pos.mpr b⟩
        simpa [solves] using g
      exact leaf h p cv ih i j a (fun k n => by by_contra g; exact pair ⟨k,n,g⟩)
    · have edge : ∀ i ∈ D, ∃ r ∈ D, ∃ j, r ≠ i ∧ A i j ≠ 0 ∧ c < |A r j| := by
        intro i hi
        have fail : ¬ free A c i := fun g => src ⟨i,hi,g⟩
        unfold free at fail
        push Not at fail
        obtain ⟨j,a,r,n,d⟩ := fail
        exact ⟨r,mem_filter.mpr ⟨mem_univ _,j,abs_pos.mp (p.trans_lt d)⟩,j,n,a,d⟩
      obtain ⟨T,f,e,ne,eq,inj,E⟩ := ringSet D empty edge
      exact cycle h p cv ih T f e ne eq inj E
  refine ⟨basic,?_⟩
  intro i m pm bound fr
  by_cases many : ∃ j k, j ≠ k ∧ 0 < |A i j| ∧ 0 < |A i k|
  · exact contraction h p cv ih i fr m bound many
  obtain ⟨y,hy,g⟩ := basic
  refine ⟨y,hy,?_⟩
  intro r
  by_cases n : r = i
  case neg => simpa [n] using g r
  subst r
  simp only [ite_true,add_zero]
  by_cases nz : ∃ j, A i j ≠ 0
  · obtain ⟨j,a⟩ := nz
    unfold load
    rw [sum_eq_single j]
    · rw [abs_mul,hy,mul_one]; exact bound j
    · intro k _ ne
      have z : A i k = 0 := by
        by_contra b
        exact many ⟨k,j,ne,abs_pos.mpr b,abs_pos.mpr a⟩
      rw [z,zero_mul]
    · simp
  · push Not at nz
    simpa [load,nz] using pm

omit [DecidableEq I] [DecidableEq J] in
theorem l1 (h : OK A c) (p : 0 ≤ c) :
    ∃ y : J → ℝ, (∀ j, y j = 1 ∨ y j = -1) ∧ ∀ i, |∑ j, A i j*y j| ≤ 2*c := by
  classical
  have all : ∀ S : Finset J, ∀ B : I → J → ℝ, OK B c → covers S B → strong B c := by
    intro S
    induction S using Finset.strongInductionOn with
    | _ S ih =>
      intro B ok cv
      exact inductionStep ok p cv ih
  obtain ⟨y,hy,g⟩ := (all univ A h (by intro i j _; exact mem_univ _)).1
  refine ⟨y,?_,fun i => by simpa [load] using g i⟩
  intro j
  have e := hy j
  rcases le_total 0 (y j) with q|q
  · left; rwa [abs_of_nonneg q] at e
  · right; rw [abs_of_nonpos q] at e; linarith

omit [DecidableEq I] [DecidableEq J] in
theorem komlos (A : I → J → ℝ)
    (sp : ∀ j, #{i | A i j ≠ 0} ≤ 2)
    (unit : ∀ j, ∑ i, (A i j)^2 ≤ 1) (B : ℝ) (pos : 0 ≤ B) (sq : B^2 = 2) :
    ∃ y : J → ℝ, (∀ j, y j = 1 ∨ y j = -1) ∧ ∀ i, |∑ j, A i j*y j| ≤ B := by
  classical
  have be : 2*(B/2) = B := by ring
  have h : OK A (B/2) := by
    refine ⟨sp,?_,?_⟩
    · intro i j
      have b := unitOne (A := A) unit i j
      nlinarith
    · intro i r j n
      have z : ∑ x ∈ ({i,r} : Finset I), (A x j)^2 ≤ 1 :=
        (sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun _ _ _ => sq_nonneg _)).trans (unit j)
      rw [sum_insert (by simp [n]),sum_singleton] at z
      rw [be]
      exact Hub.column pos sq z
  simpa [be] using l1 h (by linarith)

end
end Sharp
#print axioms Sharp.contraction
#print axioms Sharp.cycle
#print axioms Sharp.l1
#print axioms Sharp.komlos
