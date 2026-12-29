import Theta
namespace Hub
variable {R : Type*} [CommRing R] [LinearOrder R] [IsStrictOrderedRing R]
abbrev Row (R : Type*) := R × R
abbrev Loaded (R : Type*) := R × Row R
def val (s : Bool) (a : R) : R := if s then a else -a
def fits (B : R) (x : Loaded R) (s t : Bool) :=
  |x.1 + val s x.2.1 + val t x.2.2| ≤ B

def run (B : R) : List (Loaded R) → Bool → Bool → Prop
  | [], s,t => s = t
  | x::xs,s,t => ∃ u, fits B x s u ∧ run B xs u t

def closed (B : R) (xs : List (Loaded R)) := ∃ s, run B xs s s
def safe (B : R) (xs : List (Loaded R)) := ∀ x ∈ xs, |x.1| ≤ B
def universal (B : R) (w : List (Row R)) :=
  ∀ xs : List (Loaded R), xs.map Prod.snd = w → safe B xs → closed B xs

variable {B a b r : R} {s t : Bool} {xs ys : List (Loaded R)} {w : List (Row R)}

omit [IsStrictOrderedRing R] in
lemma append : run B (xs ++ ys) s t ↔ ∃ u, run B xs s u ∧ run B ys u t := by
  induction xs generalizing s with
  | nil => simp [run]
  | cons x xs ih =>
    simp only [List.cons_append,run,ih]
    exact ⟨fun ⟨i,h,j,p,q⟩ => ⟨j,⟨i,h,p⟩,q⟩,fun ⟨j,⟨i,h,p⟩,q⟩ => ⟨i,h,j,p,q⟩⟩

omit [IsStrictOrderedRing R] in
lemma rotate (h : closed B (xs ++ ys)) : closed B (ys ++ xs) := by
  obtain ⟨i,k⟩ := h
  obtain ⟨j,p,q⟩ := append.mp k
  exact ⟨j,append.mpr ⟨i,q,p⟩⟩

omit [IsStrictOrderedRing R] in
lemma mag (s : Bool) (a : R) : |val s a| = |a| := by cases s <;> simp [val]

lemma plus (s : Bool) (hr : |r| ≤ B) (ha : |a| ≤ |b|) (hb : |b| ≤ B) :
    ∃ t, |r + val s a + val t b| ≤ B := by
  have p := abs_add_le r (val s a)
  rw [mag] at p
  have d := abs_le.mp (show |r + val s a| ≤ B + |b| by linarith)
  rcases le_total 0 (r + val s a) with k|k <;> rcases le_total 0 b with h|h
  · refine ⟨false,abs_le.mpr ?_⟩; change -B ≤ r + val s a + -b ∧ r + val s a + -b ≤ B; rw [abs_of_nonneg h] at hb d; constructor <;> linarith
  · refine ⟨true,abs_le.mpr ?_⟩; change -B ≤ r + val s a + b ∧ r + val s a + b ≤ B; rw [abs_of_nonpos h] at hb d; constructor <;> linarith
  · refine ⟨true,abs_le.mpr ?_⟩; change -B ≤ r + val s a + b ∧ r + val s a + b ≤ B; rw [abs_of_nonneg h] at hb d; constructor <;> linarith
  · refine ⟨false,abs_le.mpr ?_⟩; change -B ≤ r + val s a + -b ∧ r + val s a + -b ≤ B; rw [abs_of_nonpos h] at hb d; constructor <;> linarith

lemma reset (hr : |r| ≤ B) (ha : |a| ≤ |b|) (h : |a| + |b| ≤ B) :
    ∃ t, ∀ s, |r + val s a + val t b| ≤ B := by
  have hb : |b| ≤ B - |a| := by linarith
  have e : |r + b| ≤ B - |a| ∨ |r + -b| ≤ B - |a| := by
    rw [abs_le] at hr
    rw [abs_le,abs_le]
    rcases le_total 0 r with k|k <;> rcases le_total 0 b with j|j
    · rw [abs_of_nonneg j] at ha hb; right; constructor <;> linarith
    · rw [abs_of_nonpos j] at ha hb; left; constructor <;> linarith
    · rw [abs_of_nonneg j] at ha hb; left; constructor <;> linarith
    · rw [abs_of_nonpos j] at ha hb; right; constructor <;> linarith
  have q : ∃ t, |r + val t b| ≤ B - |a| := by
    rcases e with k|k
    · exact ⟨true,k⟩
    · exact ⟨false,k⟩
  obtain ⟨t,k⟩ := q
  refine ⟨t,fun s => ?_⟩
  rw [add_right_comm]
  apply (abs_add_le _ _).trans
  rw [mag]
  linarith

def F (x : Row R) := |x.1| ≤ |x.2|
def G (x : Row R) := |x.2| ≤ |x.1|
def bounds (B : R) (x : Row R) := |x.1| ≤ B ∧ |x.2| ≤ B

lemma forward (h : ∀ x ∈ xs, F x.2 ∧ bounds B x.2 ∧ |x.1| ≤ B) (s : Bool) :
    ∃ t, run B xs s t := by
  induction xs generalizing s with
  | nil => exact ⟨s,rfl⟩
  | cons x xs ih =>
    obtain ⟨f,b,k⟩ := h x (by simp)
    obtain ⟨u,p⟩ := plus s k f b.2
    obtain ⟨t,q⟩ := ih (fun y hy => h y (by simp [hy])) u
    exact ⟨t,u,p,q⟩

lemma backward (h : ∀ x ∈ xs, G x.2 ∧ bounds B x.2 ∧ |x.1| ≤ B) (t : Bool) :
    ∃ s, run B xs s t := by
  induction xs with
  | nil => exact ⟨t,rfl⟩
  | cons x xs ih =>
    obtain ⟨f,b,k⟩ := h x (by simp)
    obtain ⟨u,q⟩ := ih (fun y hy => h y (by simp [hy]))
    obtain ⟨s,p⟩ := plus u k f b.1
    exact ⟨s,u,by unfold fits; rwa [add_right_comm],q⟩

def light (B : R) (x : Row R) := |x.1| + |x.2| ≤ B

theorem sufficesCycle (hb : ∀ x ∈ w, bounds B x)
    (hl : ∃ x ∈ w, light B x)
    (direction : (∀ x ∈ w, F x) ∨ (∀ x ∈ w, G x)) : universal B w := by
  intro xs he hs
  subst w
  obtain ⟨x,hx,l⟩ := hl
  obtain ⟨y,hy,rfl⟩ := List.mem_map.mp hx
  obtain ⟨p,q,rfl⟩ := List.append_of_mem hy
  apply rotate (xs := y :: q) (ys := p)
  have m : ∀ z ∈ q ++ p, z.2 ∈ (p ++ y :: q).map Prod.snd ∧ |z.1| ≤ B := by
    intro z hz
    have h : z ∈ p ++ y :: q := by simp only [List.mem_append,List.mem_cons] at *; tauto
    exact ⟨List.mem_map_of_mem h,hs z h⟩
  have k := hs y hy
  have j := List.mem_map_of_mem (f := Prod.snd) hy
  rcases direction with d|d
  · obtain ⟨u,h⟩ := reset k (d _ j) l
    obtain ⟨t,g⟩ := forward (xs := q ++ p) (fun z hz =>
      ⟨d _ (m z hz).1,hb _ (m z hz).1,(m z hz).2⟩) u
    exact ⟨t,u,h t,g⟩
  · have l' : |y.2.2| + |y.2.1| ≤ B := by rw [add_comm]; exact l
    obtain ⟨u,h⟩ := reset k (d _ j) l'
    obtain ⟨s,g⟩ := backward (xs := q ++ p) (fun z hz =>
      ⟨d _ (m z hz).1,hb _ (m z hz).1,(m z hz).2⟩) u
    exact ⟨u,s,by unfold fits; rw [add_right_comm]; exact h s,g⟩

def live (x : Row R) := 0 < |x.1| ∧ 0 < |x.2|

lemma block (hB : 0 ≤ B) (h : |b| < |a|) :
    ∃ r, |r| ≤ B ∧ ∀ t, ¬ |r + a + val t b| ≤ B := by
  rcases le_total 0 a with k|k
  · rw [abs_of_nonneg k] at h
    refine ⟨B,(abs_of_nonneg hB).le,fun t g => ?_⟩
    linarith [(abs_le.mp g).2,(abs_le.mp (mag t b).le).1]
  · rw [abs_of_nonpos k] at h
    refine ⟨-B,by simp [abs_of_nonneg hB],fun t g => ?_⟩
    linarith [(abs_le.mp g).1,(abs_le.mp (mag t b).le).2]

lemma trap (hB : 0 ≤ B) (h : ∀ x ∈ w, live x) (k : ∃ x ∈ w, |x.2| < |x.1|)
    (s : Bool) : ∃ xs : List (Loaded R), xs.map Prod.snd = w ∧ safe B xs ∧
      ∀ t, ¬ run B xs s t := by
  induction w generalizing s with
  | nil => simp at k
  | cons x w ih =>
    by_cases d : |x.2| < |x.1|
    · obtain ⟨r,e,g⟩ := block (b := x.2) (a := val s x.1) hB (by rw [mag]; exact d)
      refine ⟨(r,x)::w.map (fun y => (0,y)),by simp [Function.comp_def],?_,?_⟩
      · intro y hy
        rcases List.mem_cons.mp hy with rfl|l
        · exact e
        · obtain ⟨z,_,rfl⟩ := List.mem_map.mp l
          simpa using hB
      · rintro t ⟨u,f,_⟩
        exact g u f
    · have kw : ∃ y ∈ w, |y.2| < |y.1| := by
        obtain ⟨y,m,l⟩ := k
        exact ⟨y,(List.mem_cons.mp m).resolve_left (by rintro rfl; exact d l),l⟩
      have nz : val s x.1 ≠ 0 := by
        have p := (h x (by simp)).1
        rw [← mag s x.1] at p
        exact abs_pos.mp p
      have choose : ∃ u, val s x.1 + val u x.2 ≠ 0 := by
        by_cases a : val s x.1 + x.2 = 0
        · exact ⟨false,show val s x.1 + -x.2 ≠ 0 from by intro b; apply nz; linarith⟩
        · exact ⟨true,a⟩
      obtain ⟨u,hu⟩ := choose
      obtain ⟨r,e,g⟩ := block (a := val s x.1 + val u x.2) (b := 0) hB
        (by rw [abs_zero]; exact abs_pos.mpr hu)
      obtain ⟨ys,f,j,l⟩ := ih (fun y hy => h y (by simp [hy])) kw (!u)
      refine ⟨(r,x)::ys,by simp [f],List.forall_mem_cons.mpr ⟨e,j⟩,?_⟩
      rintro t ⟨v,i,o⟩
      by_cases uv : v = u
      · subst v
        apply g true
        change |r + (val s x.1 + val u x.2) + 0| ≤ B
        rw [add_zero,← add_assoc]
        exact i
      · have eq : v = !u := by cases u <;> cases v <;> simp_all
        exact l t (eq ▸ o)

theorem necessary (hB : 0 ≤ B) (h : ∀ x ∈ w, live x) (u : universal B w) :
    (∀ x ∈ w, F x) ∨ (∀ x ∈ w, G x) := by
  by_contra bad
  unfold F G at bad
  push Not at bad
  obtain ⟨⟨y,hy,dy⟩,⟨x,hx,dx⟩⟩ := bad
  obtain ⟨p,q,rfl⟩ := List.append_of_mem hx
  have k : y ∈ q ++ p := by
    simp only [List.mem_append,List.mem_cons] at hy ⊢
    rcases hy with a|e|b
    · exact .inr a
    · subst y; linarith
    · exact .inl b
  have l : ∀ z ∈ q ++ p, live z := by
    intro z hz
    apply h
    simp only [List.mem_append,List.mem_cons] at hz ⊢
    tauto
  obtain ⟨r,e,g⟩ := block (a := x.2) (b := x.1) hB dx
  obtain ⟨ys,f,j,o⟩ := trap hB l ⟨y,k,dy⟩ false
  let a := ys.take q.length
  let b := ys.drop q.length
  have fa : a.map Prod.snd = q := by simp [a,List.map_take,f]
  have fb : b.map Prod.snd = p := by simp [b,List.map_drop,f]
  have ab : a ++ b = ys := List.take_append_drop _ _
  have safe' : safe B (b ++ (r,x)::a) := by
    intro z hz
    rw [← ab] at j
    simp only [List.mem_append,List.mem_cons] at hz
    rcases hz with m|rfl|m
    · exact j z (List.mem_append_right _ m)
    · exact e
    · exact j z (List.mem_append_left _ m)
  have c := rotate (u _ (by simp [fa,fb]) safe')
  rw [List.cons_append,ab] at c
  obtain ⟨s,t,i,v⟩ := c
  cases t
  · exact o s v
  · apply g s
    rw [add_right_comm]
    exact i

theorem exactExtension (hB : 0 ≤ B) (h : ∀ x ∈ w, live x)
    (hb : ∀ x ∈ w, bounds B x) (hl : ∃ x ∈ w, light B x) :
    universal B w ↔ (∀ x ∈ w, F x) ∨ (∀ x ∈ w, G x) :=
  ⟨necessary hB h, sufficesCycle hb hl⟩

/-- The sum of all column magnitudes is also the sum of all row magnitudes. -/
def excess (B : R) : List (Row R) → R
  | [] => 0
  | x::xs => (|x.1| + |x.2| - B) + excess B xs

lemma existsLight (ne : w ≠ []) (e : excess B w ≤ 0) : ∃ x ∈ w, light B x := by
  induction w with
  | nil => contradiction
  | cons x w ih =>
    by_cases k : light B x
    · exact ⟨x,by simp,k⟩
    unfold light at k
    rw [excess] at e
    have a : excess B w < 0 := by linarith
    obtain ⟨y,m,p⟩ := ih (by intro f; rw [f,excess] at a; exact lt_irrefl _ a) a.le
    exact ⟨y,List.mem_cons_of_mem _ m,p⟩

/-- The previous row's second entry and this row's first entry form a column. -/
def unitChain : R → List (Row R) → R → Prop
  | a,[],b => a = b
  | a,x::xs,b => a^2 + x.1^2 ≤ 1 ∧ unitChain x.2 xs b

def unitCycle (w : List (Row R)) := ∃ a, unitChain a w a

lemma column (hB : 0 ≤ B) (sq : B^2 = 2) (h : a^2 + b^2 ≤ 1) :
    |a| + |b| ≤ B := by
  have k : (|a| + |b|)^2 ≤ B^2 := by
    nlinarith [sq_abs a, sq_abs b, sq_nonneg (|a| - |b|)]
  by_contra! bad
  nlinarith

lemma account (hB : 0 ≤ B) (sq : B^2 = 2) (u : unitChain a w b) :
    excess B w + |a| ≤ |b| ∧ (|b| ≤ B → |a| ≤ B ∧ ∀ x ∈ w, bounds B x) := by
  induction w generalizing a with
  | nil =>
    change a = b at u
    simp [excess,u]
  | cons x w ih =>
    obtain ⟨m,n⟩ := u
    obtain ⟨k,l⟩ := ih n
    have j := column hB sq m
    refine ⟨by rw [excess]; linarith,fun f => ?_⟩
    obtain ⟨d,e⟩ := l f
    exact ⟨by linarith [abs_nonneg x.1],List.forall_mem_cons.mpr
      ⟨⟨by linarith [abs_nonneg a],d⟩,e⟩⟩

def oriented (w : List (Row R)) := (∀ x ∈ w, F x) ∨ (∀ x ∈ w, G x)

theorem extendUnit (hB : 0 ≤ B) (sq : B^2 = 2) (u : unitCycle w) (o : oriented w) :
    universal B w := by
  obtain ⟨a,u⟩ := u
  by_cases n : w = []
  · intro xs e _
    have z : xs = [] := by simpa [n] using e
    subst xs
    exact ⟨false,rfl⟩
  obtain ⟨k,l⟩ := account hB sq u
  have ha : |a| ≤ B := by
    cases w with
    | nil => contradiction
    | cons x xs =>
      have d := column hB sq (show a^2 + x.1^2 ≤ 1 from u.1)
      linarith [abs_nonneg x.1]
  exact sufficesCycle (l ha).2 (existsLight n (by linarith)) o

theorem unitIff (hB : 0 ≤ B) (sq : B^2 = 2) (u : unitCycle w) (h : ∀ x ∈ w, live x) :
    universal B w ↔ oriented w := ⟨necessary hB h,extendUnit hB sq u⟩

variable {ι : Type*}
abbrev Layer (ι R : Type*) := List (ι × Row R)
def load (f : ι → R) (l : Layer ι R) : List (Loaded R) :=
  l.map fun z => (f z.1,z.2)

/-- The sign shared at a join acts on both entries of the same column. -/
def applySigns (f g : ι → R) : Layer ι R → Bool → Bool → Prop
  | [],s,t => s = t
  | (i,a,b)::l,s,t => ∃ u, g i = f i + val s a + val u b ∧ applySigns f g l u t

def step (f g : ι → R) (l : Layer ι R) :=
  (∃ s, applySigns f g l s s) ∧ ∀ i ∉ l.map Prod.fst, g i = f i

def bounded (B : R) (f : ι → R) := ∀ i, |f i| ≤ B

omit [IsStrictOrderedRing R] in
lemma realize {f : ι → R} {l : Layer ι R} (hf : bounded B f)
    (nd : (l.map Prod.fst).Nodup) (k : run B (load f l) s t) :
    ∃ g, bounded B g ∧ applySigns f g l s t ∧ ∀ i ∉ l.map Prod.fst, g i = f i := by
  classical
  induction l generalizing s with
  | nil => exact ⟨f,hf,k,fun _ _ => rfl⟩
  | cons z l ih =>
    obtain ⟨i,a,b⟩ := z
    obtain ⟨u,m,n⟩ := k
    obtain ⟨d,e⟩ := List.nodup_cons.mp nd
    obtain ⟨g,hg,q,j⟩ := ih e n
    let y := f i + val s a + val u b
    let g' := fun v => if v = i then y else g v
    have same : ∀ v ∈ l.map Prod.fst, g' v = g v := by
      intro v hv
      exact ite_eq_right (by rintro rfl; exact d hv)
    have transfer : ∀ (p : Layer ι R) (c : Bool), (∀ v ∈ p.map Prod.fst, g' v = g v) →
        applySigns f g p c t → applySigns f g' p c t := by
      intro p
      induction p with
      | nil => exact fun _ _ a => a
      | cons z p hp =>
        obtain ⟨v,a',b'⟩ := z
        rintro c E ⟨w,A,C⟩
        exact ⟨w,(E v (by simp)).trans A,hp w (fun x hx => E x (by simp [hx])) C⟩
    refine ⟨g',?_,⟨u,ite_eq_left rfl,transfer l u same q⟩,?_⟩
    · intro v
      by_cases vi : v = i
      · subst v; rw [show g' i = y from ite_eq_left rfl]; exact m
      · rw [show g' v = g v from ite_eq_right vi]; exact hg v
    · intro v hv
      simp only [List.map_cons,List.mem_cons,not_or] at hv
      exact (show g' v = g v from ite_eq_right hv.1).trans (j v hv.2)

def good (l : Layer ι R) := (l.map Prod.fst).Nodup ∧
  unitCycle (l.map Prod.snd) ∧ oriented (l.map Prod.snd)

def extend (B : R) (f : ι → R) : List (Layer ι R) → (ι → R) → Prop
  | [],g => f = g
  | l::ls,g => ∃ h, step f h l ∧ bounded B h ∧ extend B h ls g

theorem network (hB : 0 ≤ B) (sq : B^2 = 2) {f : ι → R} (hf : bounded B f)
    (ls : List (Layer ι R)) (h : ∀ l ∈ ls, good l) :
    ∃ g, extend B f ls g ∧ bounded B g := by
  induction ls generalizing f with
  | nil => exact ⟨f,rfl,hf⟩
  | cons l ls ih =>
    obtain ⟨d,u,o⟩ := h l (by simp)
    have p : safe B (load f l) := by
      intro x hx
      obtain ⟨z,_,rfl⟩ := List.mem_map.mp hx
      exact hf _
    obtain ⟨s,k⟩ := extendUnit hB sq u o (load f l) (by simp [load,Function.comp_def]) p
    obtain ⟨g,hg,q,j⟩ := realize hf d k
    obtain ⟨v,e,b⟩ := ih hg (fun y hy => h y (by simp [hy]))
    exact ⟨v,⟨g,⟨⟨s,q⟩,j⟩,hg,e⟩,b⟩

/-- A previously signed two-hub system can seed arbitrary further layers.
The original internal rows are kept separate from the new layers. -/
theorem fromTheta (hB : 0 ≤ B) (sq : B^2 = 2)
    {ps : List (List (TwoHub.V R))}
    (hp : ∀ es ∈ ps, es ≠ [] ∧ ∀ e ∈ es, e.1^2 + e.2^2 ≤ 1)
    (i j : ι) (ne : i ≠ j)
    (ls : List (Layer ι R)) (h : ∀ l ∈ ls, good l) :
    ∃ v f g, TwoHub.Net B ps v ∧ TwoHub.Box B v ∧ f i = v.1 ∧ f j = v.2 ∧
      (∀ k, k ≠ i → k ≠ j → f k = 0) ∧ extend B f ls g ∧ bounded B g := by
  classical
  obtain ⟨v,k,a,b⟩ := TwoHub.euclidean hB sq hp
  let f := fun x => if x = i then v.1 else if x = j then v.2 else 0
  have hf : bounded B f := by
    intro x
    unfold f
    split
    · exact a
    split
    · exact b
    simpa using hB
  obtain ⟨g,e,d⟩ := network hB sq hf ls h
  exact ⟨v,f,g,k,⟨a,b⟩,by simp [f],by simp [f,Ne.symm ne],
    fun x p q => by simp [f,p,q],e,d⟩

/-- A mixed pair can be signed from zero but cannot fit all prior loads. -/
theorem mixed (hB : 0 ≤ B) (p : 0 < a) (q : a < b) (k : a + b ≤ B) :
    closed B [(0,a,b),(0,b,a)] ∧ ¬ universal B [(a,b),(b,a)] := by
  constructor
  · refine ⟨true,true,?_,true,?_,rfl⟩
    · simpa [fits,val,abs_of_pos (show 0 < a+b by linarith)] using k
    · simpa [fits,val,add_comm b a,abs_of_pos (show 0 < a+b by linarith)] using k
  · intro u
    have m : ∀ x ∈ [(a,b),(b,a)], live x := by
      simp [live,p.ne',(p.trans q).ne']
    rcases necessary hB m u with d|d
    · have t := d (b,a) (by simp)
      simp [F,abs_of_pos p,abs_of_pos (p.trans q),not_le.mpr q] at t
    · have t := d (a,b) (by simp)
      simp [G,abs_of_pos p,abs_of_pos (p.trans q),not_le.mpr q] at t

end Hub
#print axioms Hub.necessary
#print axioms Hub.exactExtension
#print axioms Hub.unitIff
#print axioms Hub.network
#print axioms Hub.fromTheta
#print axioms Hub.mixed
