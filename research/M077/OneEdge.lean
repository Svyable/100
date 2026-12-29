import Repair

/-!
Two disjoint paths each have edges indexed from 0 at the outside to n
at the inside. Edge i has weight lo i at its outer end and hi i at its
inner end. Add a single column (c,c) between the two inner endpoints.
Every coefficient is positive. With 2*c^2 = 1 the budget 2*c is √2.
-/
open Finset
namespace OneEdge
open Repair
noncomputable section

def gap (c : ℝ) : ℕ → ℝ
  | 0 => c/4
  | i+1 => gap c i / 3

def lo (c : ℝ) (i : ℕ) := c - 2 * gap c i
def hi (c : ℝ) (i : ℕ) := c + gap c i

variable {c : ℝ} {n : ℕ}
lemma gapBound (hc : 0 < c) (i : ℕ) : 0 < gap c i ∧ 4 * gap c i ≤ c := by
  induction i with
  | zero => rw [gap]; constructor <;> linarith
  | succ i ih => rw [gap]; constructor <;> linarith

theorem weights (hc : 0 < c) (i : ℕ) :
    0 < lo c i ∧ lo c i ≤ 2*c ∧ 0 < hi c i ∧ hi c i ≤ 2*c ∧
    2*c < hi c i + lo c (i+1) ∧ 2*c < hi c i + c := by
  have a := gapBound hc i
  unfold lo hi
  rw [gap]
  refine ⟨?_,?_,?_,?_,?_,?_⟩ <;> linarith

theorem norm (hc : 0 < c) (unit : 2*c^2 = 1) (i : ℕ) :
    (lo c i)^2 + (hi c i)^2 ≤ 1 ∧ c^2+c^2 = 1 ∧ (2*c)^2 = 2 := by
  obtain ⟨p,q⟩ := gapBound hc i
  unfold lo hi
  refine ⟨?_,?_,?_⟩ <;> nlinarith [mul_nonneg p.le (show 0 ≤ 2*c-5*gap c i by linarith)]

lemma force {a b : ℝ} (ha : 0 < a) (ma : a ≤ 2*c) (hb : 0 < b) (mb : b ≤ 2*c)
    (k : 2*c < a+b) (s t : Bool) :
    |signed s a + signed t b| ≤ 2*c ↔ s ≠ t := by
  cases s <;> cases t <;> simp only [signed,Bool.false_eq_true,↓reduceIte,abs_le] <;>
    constructor <;> intro h <;> first | contradiction | (exfalso; linarith) | (constructor <;> linarith) | decide

def internal (c : ℝ) (n : ℕ) (s : ℕ → Bool) :=
  |signed (s 0) (lo c 0)| ≤ 2*c ∧
  ∀ i < n, |signed (s i) (hi c i) + signed (s (i+1)) (lo c (i+1))| ≤ 2*c

def before (c : ℝ) (n : ℕ) (s : ℕ → Bool) :=
  internal c n s ∧ |signed (s n) (hi c n)| ≤ 2*c

def after (c : ℝ) (n : ℕ) (s t : ℕ → Bool) (u : Bool) :=
  internal c n s ∧ internal c n t ∧
  |signed (s n) (hi c n) + signed u c| ≤ 2*c ∧
  |signed (t n) (hi c n) + signed u c| ≤ 2*c

def alt : ℕ → Bool
  | 0 => true
  | i+1 => !(alt i)

def opp (s : ℕ → Bool) (i : ℕ) := !(s i)

lemma single {a : ℝ} (p : 0 < a) (q : a ≤ 2*c) (s : Bool) : |signed s a| ≤ 2*c := by
  cases s <;> simpa [signed,abs_of_pos p] using q

lemma path (hc : 0 < c) (n : ℕ) (s : ℕ → Bool) :
    internal c n s ↔ ∀ i < n, s i ≠ s (i+1) := by
  have w := weights hc 0
  unfold internal
  rw [and_iff_right (single w.1 w.2.1 _)]
  apply forall_congr'
  intro i
  apply forall_congr'
  intro _
  obtain ⟨_,_,h,a,k,_⟩ := weights hc i
  obtain ⟨l,b,_⟩ := weights hc (i+1)
  exact force h a l b k _ _

lemma ends (hc : 0 < c) (n : ℕ) (s u : Bool) :
    |signed s (hi c n) + signed u c| ≤ 2*c ↔ s ≠ u := by
  obtain ⟨_,_,p,q,_,k⟩ := weights hc n
  exact force p q hc (by linarith) k s u

theorem start (hc : 0 < c) (n : ℕ) :
    before c n alt ∧ before c n (opp alt) := by
  obtain ⟨_,_,p,q,_⟩ := weights hc n
  have a : internal c n alt := (path hc n _).mpr (fun i _ => by rw [alt]; cases alt i <;> decide)
  have b : internal c n (opp alt) := (path hc n _).mpr (fun i _ => by
    unfold opp; rw [alt]; cases alt i <;> decide)
  exact ⟨⟨a,single p q _⟩,⟨b,single p q _⟩⟩

lemma same (hc : 0 < c) {s t : ℕ → Bool} {u : Bool} (h : after c n s t u) :
    ∀ i ≤ n, s i = t i := by
  have p := (path hc n s).mp h.1
  have q := (path hc n t).mp h.2.1
  have a := (ends hc n _ _).mp h.2.2.1
  have b := (ends hc n _ _).mp h.2.2.2
  have eq : s n = t n := by cases u <;> simp_all
  intro i l
  induction l using Nat.decreasingInduction with
  | self => exact eq
  | of_succ i k ih =>
    have r := p i k
    have d := q i k
    rw [ih] at r
    cases v : t (i+1) <;> simp_all

def changes (n : ℕ) (s t : ℕ → Bool) : ℕ :=
  ∑ i ∈ range (n+1), ((if s i = alt i then 0 else 1) + (if t i = opp alt i then 0 else 1))

theorem cost (hc : 0 < c) (n : ℕ) :
    before c n alt ∧ before c n (opp alt) ∧
    (∃ s t u, after c n s t u) ∧
    ∀ s t u, after c n s t u → changes n s t = n+1 := by
  obtain ⟨p,q⟩ := start hc n
  have k := (ends hc n (alt n) (!(alt n))).mpr (by cases alt n <;> decide)
  refine ⟨p,q,⟨alt,alt,!(alt n),p.1,p.1,k,k⟩,?_⟩
  intro s t u h
  calc
    _ = ∑ _i ∈ range (n+1), (1 : ℕ) := by
      apply sum_congr rfl
      intro i hi
      rw [same hc h i (Nat.le_of_lt_succ (mem_range.mp hi))]
      unfold opp
      cases t i <;> cases alt i <;> decide
    _ = _ := by simp

end
end OneEdge
#print axioms OneEdge.norm
#print axioms OneEdge.cost
