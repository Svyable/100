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
  have hb : OK B c := by simpa [B,put] using eraseOK h p {j}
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
        · simp [B,put,uk,Ne.symm n] <;> linarith
        simpa [B,put,uk,uj] using h.one r u
      · intro r x u rx
        by_cases uj : u = j
        · simpa [B,put,uj] using (show |v r| + |v x| ≤ 2*c by linarith [l r,l x])
        by_cases uk : u = k
        · simp [B,put,uk,Ne.symm n] <;> linarith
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


end
end Sharp
