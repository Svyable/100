import Four
import Mathlib.Algebra.BigOperators.Fin
open Finset
namespace Corner
noncomputable section
abbrev Slot := Fin 4
abbrev Port (R : ℕ) := Fin R × Slot
def nxt (k : Slot) : Slot := k+1
def step {R : ℕ} (p : Port R) : Port R := (p.1,nxt p.2)
def fee (x y : Bool) : ℤ := if x = y then 1 else -1
def spin (x : Bool) : ℝ := if x then 1 else -1

/-- Every row has a cyclic list of four signed ports. At a corner the
first port repeats at the end, with zero weight. -/
structure Mesh (R C : ℕ) where
  addr : Port R → Fin C
  flip : Port R → Bool
  weight : Port R → ℕ
  index : Port R → Slot
  back : Fin C → Slot → Fin R
  cap : Fin C → Slot → ℕ
  mate : Port R → Port R

variable {R C : ℕ}
namespace Mesh
variable (G : Mesh R C)
def localOk (p : Port R) : Prop :=
  (G.weight p = 0 ∨
    (G.back (G.addr p) (G.index p) = p.1 ∧
     G.cap (G.addr p) (G.index p) = G.weight p ∧
     ∀ k : Slot, k = p.2 ∨ G.weight (p.1,k) = 0 ∨ G.addr (p.1,k) ≠ G.addr p)) ∧
  G.mate (G.mate p) = p ∧
  ((G.mate p = p ∧ G.addr p = G.addr (step p) ∧ G.flip p = G.flip (step p)) ∨
    (G.addr p = G.addr (step (G.mate p)) ∧ G.addr (step p) = G.addr (G.mate p) ∧
     (G.flip p ^^ G.flip (step p)) ≠ (G.flip (G.mate p) ^^ G.flip (step (G.mate p)))))
def total (f : Slot → ℕ) := f 0 + f 1 + f 2 + f 3
lemma tot (f : Slot → ℕ) : total f = ∑ k, f k := by
  simp [total,Fin.sum_univ_succ,add_assoc]

structure Cert (D N : ℕ) : Prop where
  pos : 0 < D
  ports : ∀ p, G.localOk p
  defect : ∃ p, G.mate p = p
  budget : ∀ j, total (fun k => (G.cap j k)^2) ≤ D^2
  floor : ∀ i, N ≤ total (fun k => G.weight (i,k))

def signAt (s : Fin C → Bool) (p : Port R) := G.flip p ^^ s (G.addr p)
def score (s : Fin C → Bool) (p : Port R) := fee (G.signAt s p) (G.signAt s (step p))

lemma cancelFee (a b c d x y : Bool) (h : (a ^^ b) ≠ (c ^^ d)) :
    fee (a ^^ x) (b ^^ y) + fee (c ^^ y) (d ^^ x) = 0 := by
  revert a b c d x y
  decide

lemma cycleFee (a b c d : Bool) (h : 0 < fee a b + fee b c + fee c d + fee d a) :
    a = b ∧ b = c ∧ c = d := by
  revert a b c d
  decide

variable {D N : ℕ}
lemma aligned (h : G.Cert D N) (s : Fin C → Bool) :
    ∃ i, ∀ k : Slot, G.signAt s (i,k) = G.signAt s (i,0) := by
  have pair : ∀ p, G.score s p + G.score s (G.mate p) =
      if G.mate p = p then 2 else 0 := by
    intro p
    rcases (h.ports p).2.2 with ⟨a,b,c⟩|⟨a,b,c⟩
    · rw [a,ite_eq_left rfl]
      simp [score,signAt,b,c,fee]
    · have n : G.mate p ≠ p := by intro e; rw [e] at c; exact c rfl
      rw [ite_eq_right n]
      unfold score signAt
      rw [← a,← b]
      exact cancelFee _ _ _ _ _ _ c
  let e : Equiv.Perm (Port R) := ⟨G.mate,G.mate,fun p => (h.ports p).2.1,fun p => (h.ports p).2.1⟩
  have perm : ∑ p, G.score s (G.mate p) = ∑ p, G.score s p := Equiv.sum_comp e _
  have pos : 0 < ∑ p, (G.score s p + G.score s (G.mate p)) := by
    obtain ⟨p,g⟩ := h.defect
    apply sum_pos' _ ⟨p,mem_univ _,by rw [pair,ite_eq_left g]; decide⟩
    intro r _
    rw [pair]
    split <;> decide
  rw [sum_add_distrib,perm,Fintype.sum_prod_type] at pos
  have someRow : ∃ i, 0 < ∑ k, G.score s (i,k) := by
    by_contra! bad
    have low := sum_nonpos (s := univ) (fun i _ => bad i)
    linarith
  obtain ⟨i,g⟩ := someRow
  let v := fun k => G.signAt s (i,k)
  have a : 0 < fee (v 0) (v 1) + fee (v 1) (v 2) + fee (v 2) (v 3) + fee (v 3) (v 0) := by
    simp only [Fin.sum_univ_succ,Fin.sum_univ_zero,add_zero] at g
    rw [add_assoc,add_assoc]
    exact g
  obtain ⟨u,w,z⟩ := cycleFee _ _ _ _ a
  refine ⟨i,fun k => ?_⟩
  change v k = v 0
  have t : k = 0 ∨ k = 1 ∨ k = 2 ∨ k = 3 := by revert k; decide
  rcases t with rfl|rfl|rfl|rfl <;> simp only [u,w,z]

def entry (D : ℕ) (p : Port R) := spin (G.flip p) * (G.weight p : ℝ) / D
def A (D : ℕ) (i : Fin R) (j : Fin C) :=
  ∑ k, if G.addr (i,k) = j then G.entry D (i,k) else 0

lemma column (h : G.Cert D N) (j : Fin C) :
    #{i | G.A D i j ≠ 0} ≤ 4 ∧ ∑ i, (G.A D i j)^2 ≤ 1 := by
  let S := univ.filter fun i => G.A D i j ≠ 0
  have info : ∀ i, ∃ k : Slot, i ∈ S →
      G.back j k = i ∧ (G.A D i j)^2 = (G.cap j k : ℝ)^2 / (D : ℝ)^2 := by
    intro i
    by_cases q : i ∈ S
    case neg => exact ⟨0,fun e => (q e).elim⟩
    have t : ∃ l : Slot, G.addr (i,l) = j ∧ G.weight (i,l) ≠ 0 := by
      by_contra! g
      apply (mem_filter.mp q).2
      apply sum_eq_zero
      intro l _
      split
      next a => simp [entry,g l a]
      next => rfl
    obtain ⟨l,a,b⟩ := t
    obtain ⟨x,y,z⟩ := (h.ports (i,l)).1.resolve_left b
    rw [a] at x y
    refine ⟨G.index (i,l),fun _ => ⟨x,?_⟩⟩
    unfold A
    rw [sum_eq_single_of_mem l (mem_univ _),ite_eq_left a,y]
    · unfold entry spin
      split <;> simp [div_pow]
    intro r _ n
    rcases (z r).resolve_left n with t|t
    · simp [entry,t]
    · simp [a] at t
      simp [t]
  choose f hf using info
  have inj : Set.InjOn f (↑S : Set (Fin R)) := by
    intro i hi l hl g
    exact (hf i hi).1.symm.trans ((congrArg (G.back j) g).trans (hf l hl).1)
  constructor
  · change #S ≤ 4
    rw [← card_image_iff.mpr inj]
    simpa [Slot] using card_le_univ (S.image f)
  have cap := h.budget j
  rw [tot] at cap
  have bd : ∑ k, (G.cap j k : ℝ)^2 ≤ (D : ℝ)^2 := by exact_mod_cast cap
  have p : 0 < (D : ℝ) := by exact_mod_cast h.pos
  calc
    _ = ∑ i ∈ S, (G.A D i j)^2 := by
      symm
      apply sum_subset (subset_univ _)
      intro i hi n
      have z : G.A D i j = 0 := by by_contra u; exact n (mem_filter.mpr ⟨hi,u⟩)
      rw [z]; norm_num
    _ = ∑ k ∈ S.image f, (G.cap j k : ℝ)^2 / (D : ℝ)^2 := by
      rw [sum_image inj]
      exact sum_congr rfl fun i hi => (hf i hi).2
    _ ≤ ∑ k, (G.cap j k : ℝ)^2 / (D : ℝ)^2 :=
      sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun _ _ _ => div_nonneg (sq_nonneg _) (sq_nonneg _))
    _ ≤ 1 := by simp_rw [div_eq_mul_inv]; rw [← sum_mul,← div_eq_mul_inv]; exact (div_le_one (sq_pos_of_pos p)).mpr bd

lemma lower (h : G.Cert D N) {R' : ℝ} (u : Works R') : (N : ℝ) / D ≤ R' := by
  obtain ⟨s,g⟩ := u (Fin R) (Fin C) (G.A D) (fun j => (G.column h j).1) (fun j => (G.column h j).2)
  obtain ⟨i,q⟩ := G.aligned h s
  let b := G.signAt s (i,0)
  have e : ∑ j, (if s j then G.A D i j else -G.A D i j) =
      (-spin b) * (∑ k, (G.weight (i,k) : ℝ)) / D := by
    calc
      _ = ∑ j, ∑ k, if G.addr (i,k) = j then G.entry D (i,k) * spin (s j) else 0 := by
        apply sum_congr rfl
        intro j _
        cases t : s j <;> simp [A,spin,← sum_neg_distrib]
        apply sum_congr rfl
        intro k _
        split <;> simp
      _ = ∑ k, G.entry D (i,k)*spin (s (G.addr (i,k))) := by
        rw [sum_comm]
        simp
      _ = _ := by
        rw [mul_sum,div_eq_mul_inv,sum_mul]
        apply sum_congr rfl
        intro k _
        have z : G.signAt s (i,k) = b := q k
        rw [← z]
        unfold entry signAt spin
        cases G.flip (i,k) <;> cases s (G.addr (i,k)) <;> simp <;> ring
  have d := g i
  rw [e,abs_div,abs_mul,abs_neg,show |spin b| = 1 by cases b <;> simp [spin],one_mul,
    abs_of_nonneg (sum_nonneg fun _ _ => Nat.cast_nonneg _),abs_of_nonneg (Nat.cast_nonneg D)] at d
  have r := h.floor i
  rw [tot] at r
  exact le_trans (div_le_div_of_nonneg_right (by exact_mod_cast r) (Nat.cast_nonneg _)) d
end Mesh
end
end Corner
#print axioms Corner.Mesh.lower
