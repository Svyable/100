import Mesh

namespace Corner
def readFin (n a : ℕ) : Fin (n+1) := ⟨a % (n+1),Nat.mod_lt _ (Nat.succ_pos _)⟩
def decode (r c : ℕ) (a b : ℕ → ℕ) : Mesh (r+1) (c+1) :=
  let w := fun p : Port (r+1) => a (p.1.val*4+p.2.val)
  { addr := fun p => readFin c (w p % 1048576)
    flip := fun p => (w p >>> 20) % 2 == 1
    index := fun p => readFin 3 (w p >>> 21)
    weight := fun p => (w p >>> 23) % 16777216
    mate := fun p => (readFin r (w p >>> 49),readFin 3 (w p >>> 47))
    back := fun j k => readFin r (b (j.val*4+k.val) % 1048576)
    cap := fun j k => b (j.val*4+k.val) >>> 20 }

def scan (f : ℕ → Bool) : ℕ → ℕ → Bool
  | 0,i => f i
  | n+1,i => scan f n (2*i) && scan f n (2*i+1)

lemma scan_ok (f : ℕ → Bool) (n i : ℕ) (h : scan f n i = true) :
    ∀ j, i*2^n ≤ j → j < (i+1)*2^n → f j = true := by
  induction n generalizing i with
  | zero =>
    simp only [pow_zero,mul_one] 
    intro j a b
    have e : j = i := by omega
    subst j
    exact h
  | succ n ih =>
    rw [scan,Bool.and_eq_true] at h
    intro j a b
    by_cases q : j < (2*i+1)*2^n
    · apply ih _ h.1 j _ q
      rw [pow_succ] at a
      rw [show 2*i*2^n = i*(2^n*2) by ring]; exact a
    · apply ih _ h.2 j (by omega)
      rw [pow_succ] at b
      rw [show (2*i+1+1)*2^n = (i+1)*(2^n*2) by ring]; exact b

variable {r c : ℕ} (G : Mesh (r+1) (c+1))
instance localDec (p : Port (r+1)) : Decidable (G.localOk p) := by
  unfold Mesh.localOk
  infer_instance

def valid (D N i : ℕ) : Bool :=
  let x := readFin r i
  let y := readFin c i
  decide (N ≤ Mesh.total (fun k => G.weight (x,k))) &&
  decide (Mesh.total (fun k => (G.cap y k)^2) ≤ D^2) &&
  decide (G.localOk (x,0)) && decide (G.localOk (x,1)) &&
  decide (G.localOk (x,2)) && decide (G.localOk (x,3))

theorem checked (D N n : ℕ) (pos : 0 < D) (hr : r < 2^n) (hc : c < 2^n)
    (defect : G.mate (0,3) = (0,3))
    (h : scan (valid G D N) n 0 = true) : G.Cert D N := by
  have all := scan_ok _ _ _ h
  simp only [zero_mul,zero_add,one_mul,Nat.zero_le,true_implies,valid,
    Bool.and_eq_true,decide_eq_true_eq] at all
  have self : ∀ {m : ℕ} (x : Fin (m+1)), readFin m x.val = x :=
    fun x => Fin.ext (Nat.mod_eq_of_lt x.isLt)
  constructor
  · exact pos
  · rintro ⟨i,k⟩
    have e := all i.val (by omega)
    rw [self i] at e
    have t : k = 0 ∨ k = 1 ∨ k = 2 ∨ k = 3 := by revert k; decide
    rcases t with rfl|rfl|rfl|rfl
    · exact e.1.1.1.2
    · exact e.1.1.2
    · exact e.1.2
    · exact e.2
  · exact ⟨_,defect⟩
  · intro j
    have e := all j.val (by omega)
    rw [self j] at e
    exact e.1.1.1.1.2
  · intro i
    have e := all i.val (by omega)
    rw [self i] at e
    exact e.1.1.1.1.1
end Corner
