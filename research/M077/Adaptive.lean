import OneEdge

open Finset Repair
namespace OneEdge
noncomputable section
variable {c : ℝ} {n : ℕ}

def delta (s t : Bool) : ℕ := if s = t then 0 else 1

lemma adjacent {s t u v : Bool} (h : s ≠ t) (k : u ≠ v) :
    delta s u = delta t v := by
  revert h k
  cases s <;> cases t <;> cases u <;> cases v <;> decide

lemma constantFlip (hc : 0 < c) {s t : ℕ → Bool}
    (a : internal c n s) (b : internal c n t) :
    ∀ i ≤ n, delta (s i) (t i) = delta (s n) (t n) := by
  intro i k
  induction k using Nat.decreasingInduction with
  | self => rfl
  | of_succ i h ih => exact (adjacent ((path hc n _).mp a i h)
      ((path hc n _).mp b i h)).trans ih

/-- The new column has entries (c,c) if pos, and (c,-c) otherwise. -/
def joined (c : ℝ) (n : ℕ) (pos : Bool) (s t : ℕ → Bool) (u : Bool) :=
  internal c n s ∧ internal c n t ∧
  |signed (s n) (hi c n) + signed u c| ≤ 2*c ∧
  |signed (t n) (hi c n) + signed (if pos then u else !u) c| ≤ 2*c

def edits (n : ℕ) (s t p q : ℕ → Bool) : ℕ :=
  ∑ i ∈ range (n+1), (delta (s i) (p i) + delta (t i) (q i))

lemma endCost (s t p q u : Bool) (h : p ≠ u)
    (k : q ≠ (if s != t then u else !u)) :
    delta s p + delta t q = 1 := by
  revert h k
  cases s <;> cases t <;> cases p <;> cases q <;> cases u <;> decide

/-- The old signing is arbitrary. Only after it is given do we choose
the relative polarity of a single new column. -/
theorem adaptive (hc : 0 < c) (n : ℕ) (s t : ℕ → Bool)
    (a : before c n s) (b : before c n t) :
    ∃ pos : Bool, (∃ p q u, joined c n pos p q u) ∧
      ∀ p q u, joined c n pos p q u → edits n s t p q = n+1 := by
  refine ⟨s n != t n,?_,?_⟩
  · have z : internal c n (opp t) := by
      apply (path hc n _).mpr
      intro i h
      have k := (path hc n _).mp b.1 i h
      simpa [opp] using k
    refine ⟨s,opp t,!(s n),a.1,z,(ends hc n _ _).mpr ?_,(ends hc n _ _).mpr ?_⟩
    · cases s n <;> decide
    · unfold opp; cases s n <;> cases t n <;> decide
  · rintro p q u ⟨r,v,h,k⟩
    have d := endCost (s n) (t n) (p n) (q n) u
      ((ends hc n _ _).mp h) ((ends hc n _ _).mp k)
    calc
      _ = ∑ _i ∈ range (n+1), (1 : ℕ) := by
        apply sum_congr rfl
        intro i hi
        have le := Nat.le_of_lt_succ (mem_range.mp hi)
        rw [constantFlip hc a.1 r i le,constantFlip hc b.1 v i le,d]
      _ = _ := by simp
end
end OneEdge
#print axioms OneEdge.adaptive
