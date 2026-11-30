import Mathlib

theorem LeanGolf.minif2f.imo_1982_p1
  (f : ℕ → ℕ)
  (h₀ : ∀ m n, (0 < m ∧ 0 < n) → f (m + n) - f m - f n = (0 : ℤ) ∨ f (m + n) - f m - f n = (1 : ℤ))
  (h₁ : f 2 = 0)
  (h₂ : 0 < f 3)
  (h₃ : f 9999 = 3333) :
  f 1982 = 660 := by
  have S (m n : ℕ) (a : m > 0) (b : n > 0) : f m+f n ≤ f (m+n) := by
    rcases h₀ m n ⟨a,b⟩ with h|h <;> omega
  have T : f 3 = 1 := by
    have a := h₀ 1 1 (by decide)
    have b := h₀ 1 2 (by decide)
    norm_num at a b
    rcases a with a|a <;> rcases b with b|b <;> omega
  have L (n : ℕ) : n ≤ f (3*n) := by
    induction n with
    | zero => omega
    | succ n ih =>
      rcases Nat.eq_zero_or_pos n with e|e
      · simp [e,T]
      · have h := S (3*n) 3 (by omega) (by decide)
        rw [show 3*(n+1)=3*n+3 by omega]
        omega
  have A := L 660
  have B := S 1980 2 (by decide) (by decide)
  have C := L 1351
  have D := S 5946 4053 (by decide) (by decide)
  have E := S 1982 1982 (by decide) (by decide)
  have F := S 3964 1982 (by decide) (by decide)
  change 660 ≤ f 1980 at A
  change f 1980 + f 2 ≤ f 1982 at B
  change 1351 ≤ f 4053 at C
  change f 5946 + f 4053 ≤ f 9999 at D
  change f 1982+f 1982 ≤ f 3964 at E
  change f 3964+f 1982 ≤ f 5946 at F
  omega
