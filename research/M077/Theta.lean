import Mathlib.Tactic.Abel
import Mathlib.Tactic.Linarith
import Mathlib.Algebra.Order.Ring.Basic
import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.Algebra.Group.Prod
variable {R : Type*} [CommRing R] [LinearOrder R] [IsStrictOrderedRing R]

namespace TwoHub
abbrev V (R : Type*) := R × R
variable {B : R} {x y z : V R}
def Box (B : R) (x : V R) := |x.1| ≤ B ∧ |x.2| ≤ B
def Small (B : R) (x : V R) := |x.1| + |x.2| ≤ B
def Pick (x u : V R) := u = x ∨ u = -x

lemma cancel {a b : R} (ha : |a| ≤ B) (hb : |b| ≤ B) :
    |a+b| ≤ B ∨ |a + -b| ≤ B := by
  rw [abs_le] at ha hb
  rw [abs_le, abs_le]
  rcases le_total 0 a with h|h <;> rcases le_total 0 b with k|k
  · right; constructor <;> linarith
  · left; constructor <;> linarith
  · left; constructor <;> linarith
  · right; constructor <;> linarith

lemma Small.box (h : Small B x) : Box B x := by
  unfold Small at h
  constructor <;> linarith [abs_nonneg x.1, abs_nonneg x.2]

lemma both {a b : R} (h : |a| + |b| ≤ B) : |a+b| ≤ B ∧ |a + -b| ≤ B :=
  ⟨(abs_add_le a b).trans h, (abs_add_le a (-b)).trans (by rwa [abs_neg])⟩

theorem pair (hx : Small B x) (hy : Small B y) : Box B (x+y) ∨ Box B (x + -y) := by
  obtain ⟨a,b⟩ := hx.box
  obtain ⟨c,d⟩ := hy.box
  by_cases h : |x.1| + |y.1| ≤ B
  · rcases cancel b d with k|k
    · exact .inl ⟨(both h).1,k⟩
    · exact .inr ⟨(both h).2,k⟩
  · have e : |x.2| + |y.2| ≤ B := by unfold Small at hx hy; linarith
    rcases cancel a c with k|k
    · exact .inl ⟨k,(both e).1⟩
    · exact .inr ⟨k,(both e).2⟩

def p (x : V R) := x.1 + x.2
def q (x : V R) := x.1 - x.2

lemma rotate : Small B x ↔ |p x| ≤ B ∧ |q x| ≤ B := by
  unfold Small p q
  rw [abs_le, abs_le]
  rcases le_total 0 x.1 with h|h <;> rcases le_total 0 x.2 with k|k <;>
    (first | rw [abs_of_nonneg h] | rw [abs_of_nonpos h]) <;> (first | rw [abs_of_nonneg k] | rw [abs_of_nonpos k]) <;>
    constructor <;> intro H <;> repeat' first | constructor | linarith

def Sector (t : Bool) (x : V R) :=
  0 ≤ p x ∧ (if t then 0 ≤ q x else q x ≤ 0)

lemma orient (x : V R) : ∃ t u, Pick x u ∧ Sector t u := by
  rcases le_total 0 (p x) with h|h
  · rcases le_total 0 (q x) with k|k
    · exact ⟨true,x,.inl rfl,h,k⟩
    · exact ⟨false,x,.inl rfl,h,k⟩
  · have a : 0 ≤ p (-x) := by change 0 ≤ -x.1 + -x.2; unfold p at h; linarith
    rcases le_total 0 (q (-x)) with k|k
    · exact ⟨true,-x,.inr rfl,a,k⟩
    · exact ⟨false,-x,.inr rfl,a,k⟩

omit [IsStrictOrderedRing R] in
lemma Pick.small {u : V R} (hu : Pick x u) (hx : Small B x) : Small B u := by
  rcases hu with rfl|rfl
  · exact hx
  · simpa [Small] using hx

lemma merge {t : Bool} (hx : Small B x) (hy : Small B y)
    (a : Sector t x) (b : Sector t y) : Small B (x-y) := by
  have hp : p (x-y) = p x - p y := by unfold p; simp only [Prod.fst_sub, Prod.snd_sub]; abel
  have hq : q (x-y) = q x - q y := by unfold q; simp only [Prod.fst_sub, Prod.snd_sub]; abel
  rw [rotate, hp, hq, abs_le, abs_le]
  rw [rotate, abs_le, abs_le] at hx hy
  cases t <;> simp [Sector] at a b <;> constructor <;> constructor <;> linarith

def Stable (B : R) (P : V R → Prop) :=
  ∀ {x y : V R}, Small B x → Small B y → ∃ u v, Pick x u ∧ Pick y v ∧ P (u+v)

variable {P : V R → Prop}
omit [LinearOrder R] [IsStrictOrderedRing R] in
lemma Pick.flip {u : V R} (h : Pick x u) : Pick x (-u) := by
  rcases h with rfl|rfl
  · exact .inr rfl
  · exact .inl (neg_neg _)

def Triple (P : V R → Prop) (x y z : V R) :=
  ∃ u v w, Pick x u ∧ Pick y v ∧ Pick z w ∧ P (u+v+w)

omit [IsStrictOrderedRing R] in
lemma reducePair {u v : V R} (h : Stable B P) (hz : Small B z)
    (a : Pick x u) (b : Pick y v) (c : Small B (u-v)) : Triple P x y z := by
  obtain ⟨r,w,hr,hw,e⟩ := h c hz
  rcases hr with rfl|rfl
  · exact ⟨u,-v,w,a,b.flip,hw,by rwa [← sub_eq_add_neg]⟩
  · exact ⟨-u,v,w,a.flip,b,hw,by rwa [show -u+v = -(u-v) by abel]⟩

theorem insertSmall (h : Stable B P) (hz : Small B z) :
    Stable B (fun r => ∃ w, Pick z w ∧ P (r+w)) := by
  intro x y hx hy
  obtain ⟨i,u,a,hu⟩ := orient x
  obtain ⟨j,v,b,hv⟩ := orient y
  obtain ⟨k,w,c,hw⟩ := orient z
  have e : Triple P x y z := by
    by_cases ij : i = j
    · subst j
      exact reducePair h hz a b (merge (a.small hx) (b.small hy) hu hv)
    by_cases ik : i = k
    · subst k
      obtain ⟨l,m,n,A,C,D,E⟩ := reducePair h hy a c (merge (a.small hx) (c.small hz) hu hw)
      exact ⟨l,n,m,A,D,C,by rwa [add_right_comm]⟩
    have jk : j = k := by cases i <;> cases j <;> cases k <;> simp_all
    subst k
    obtain ⟨l,m,n,A,C,D,E⟩ := reducePair h hx b c (merge (b.small hy) (c.small hz) hv hw)
    exact ⟨n,l,m,D,A,C,by rwa [add_assoc, add_comm]⟩
  obtain ⟨l,m,n,A,C,D,E⟩ := e
  exact ⟨l,m,A,C,n,D,E⟩

/-- Each nonempty path is encoded in order, with each column oriented
from its left endpoint to its right endpoint. The output records only
the two endpoint loads. Each join checks its own internal row. -/
inductive Walk (B : R) : List (V R) → V R → Prop
  | one {e u} : Pick e u → Walk B [e] u
  | join {e es u v} : Pick e u → Walk B es v → |u.2 + v.1| ≤ B →
      Walk B (e :: es) (u.1,v.2)

omit [IsStrictOrderedRing R] in
lemma Walk.neg {es : List (V R)} (h : Walk B es x) : Walk B es (-x) := by
  induction h with
  | one a => exact .one a.flip
  | @join e es u v a _ c ih =>
    exact Walk.join a.flip ih (by
      change |-u.2 + -v.1| ≤ B
      rwa [← neg_add, abs_neg])

def Loose (B : R) (es : List (V R)) :=
  ∀ r, Box B r → ∃ w, Walk B es w ∧ Box B (r+w)

lemma chooseLeft {r : V R} (hr : Box B r) (hx : Small B x) :
    ∃ u, Pick x u ∧ |r.1+u.1| ≤ B ∧ |u.2| ≤ B := by
  rcases cancel hr.1 hx.box.1 with a|a
  · exact ⟨x,.inl rfl,a,hx.box.2⟩
  · exact ⟨-x,.inr rfl,a,by simpa using hx.box.2⟩

theorem path {es : List (V R)} (h : ∀ e ∈ es, Small B e) (hne : es ≠ []) :
    (∃ v, Walk B es v ∧ Small B v) ∨ Loose B es := by
  induction es with
  | nil => contradiction
  | cons e es ih =>
    have he := h e (by simp)
    by_cases hem : es = []
    · subst es
      exact .inl ⟨e,.one (.inl rfl),he⟩
    rcases ih (fun u hu => h u (List.mem_cons_of_mem _ hu)) hem with ⟨v,hv,hs⟩|hl
    · by_cases k : |e.2| + |v.1| ≤ B
      · right
        intro r hr
        obtain ⟨u,a,b,_⟩ := chooseLeft hr he
        have ku : |u.2| + |v.1| ≤ B := by rcases a with rfl|rfl <;> simpa using k
        rcases cancel hr.2 hs.box.2 with c|c
        · exact ⟨_,.join a hv (both ku).1,b,c⟩
        · exact ⟨_,.join a hv.neg (both ku).2,b,c⟩
      · have s : |e.1| + |v.2| ≤ B := by unfold Small at he hs; linarith
        left
        rcases cancel he.box.2 hs.box.1 with c|c
        · exact ⟨_,Walk.join (show Pick e e from .inl rfl) hv c,s⟩
        · exact ⟨_,Walk.join (show Pick e e from .inl rfl) hv.neg c,by
            change |e.1| + |-v.2| ≤ B
            rwa [abs_neg]⟩
    · right
      intro r hr
      obtain ⟨u,a,b,d⟩ := chooseLeft hr he
      obtain ⟨w,hw,c,f⟩ := hl (u.2,r.2) ⟨d,hr.2⟩
      exact ⟨_,.join a hw c,b,f⟩

/-- Paths share the two hubs and no internal rows. -/
inductive Net (B : R) : List (List (V R)) → V R → Prop
  | nil : Net B [] 0
  | cons {es ps u v} : Walk B es u → Net B ps v → Net B (es :: ps) (u+v)

def Valid (B : R) (ps : List (List (V R))) :=
  ∀ es ∈ ps, es ≠ [] ∧ ∀ e ∈ es, Small B e

theorem reserve {ps : List (List (V R))} (h : Valid B ps) :
    Stable B (fun r => ∃ v, Net B ps v ∧ Box B (r+v)) := by
  induction ps with
  | nil =>
    intro x y hx hy
    rcases pair hx hy with k|k
    · exact ⟨x,y,.inl rfl,.inl rfl,0,.nil,by rwa [add_zero]⟩
    · exact ⟨x,-y,.inl rfl,.inr rfl,0,.nil,by rwa [add_zero]⟩
  | cons es ps ih =>
    have f : Stable B (fun r => ∃ v, Net B ps v ∧ Box B (r+v)) := ih (fun l hl => h l (List.mem_cons_of_mem _ hl))
    obtain ⟨a,b⟩ := h es (by simp)
    intro x y hx hy
    rcases path b a with ⟨z,hz,sz⟩|hl
    · obtain ⟨u,v,c,d,w,k,t,g,j⟩ := insertSmall (P := fun r => ∃ v, Net B ps v ∧ Box B (r+v)) f sz hx hy
      have hw : Walk B es w := by rcases k with rfl|rfl; exact hz; exact hz.neg
      exact ⟨u,v,c,d,_,.cons hw g,by rwa [← add_assoc]⟩
    · obtain ⟨u,v,c,d,t,g,j⟩ := f hx hy
      obtain ⟨w,hw,k⟩ := hl _ j
      exact ⟨u,v,c,d,_,.cons hw g,by rwa [add_comm w t, ← add_assoc]⟩

theorem theta {ps : List (List (V R))} (hb : 0 ≤ B) (h : Valid B ps) :
    ∃ v, Net B ps v ∧ Box B v := by
  have s : Small B 0 := by simpa [Small] using hb
  obtain ⟨u,v,a,b,t,g,j⟩ := reserve h s s
  have hu : u = 0 := by simpa [Pick] using a
  have hv : v = 0 := by simpa [Pick] using b
  exact ⟨t,g,by simpa [hu,hv] using j⟩

/-- With unit Euclidean columns, take the nonnegative square root of two. -/
theorem euclidean {ps : List (List (V R))} (hb : 0 ≤ B) (sq : B^2 = 2)
    (h : ∀ es ∈ ps, es ≠ [] ∧ ∀ e ∈ es, e.1^2 + e.2^2 ≤ 1) :
    ∃ v, Net B ps v ∧ Box B v := by
  apply theta hb
  intro es hes
  obtain ⟨a,b⟩ := h es hes
  refine ⟨a, fun e he => ?_⟩
  unfold Small
  have c := b e he
  have d : (|e.1| + |e.2|)^2 ≤ B^2 := by
    nlinarith [sq_abs e.1, sq_abs e.2, sq_nonneg (|e.1| - |e.2|)]
  by_contra! bad
  nlinarith

/-- Two parallel columns (a,a) and (a,-a) force a load of 2a.
Taking a = 1/√2 gives equality for unit Euclidean columns. -/
theorem sharp {a : R} {v : V R} (h : Net B [[(a,a)],[(a,-a)]] v)
    (k : Box B v) : a+a ≤ B := by
  cases h with
  | cons hu ht =>
    cases ht with
    | cons hw hn =>
      cases hn
      cases hu with
      | join _ impossible _ => cases impossible
      | one su =>
        cases hw with
        | join _ impossible _ => cases impossible
        | one sw =>
          rcases su with rfl|rfl <;> rcases sw with rfl|rfl <;>
            simp only [Box, add_zero, Prod.fst_add, Prod.snd_add, Prod.fst_neg,
              Prod.snd_neg, abs_le] at k <;> linarith

end TwoHub
#print axioms TwoHub.reserve
#print axioms TwoHub.theta
#print axioms TwoHub.euclidean
#print axioms TwoHub.sharp
