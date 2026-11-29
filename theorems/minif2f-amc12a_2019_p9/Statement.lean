import Mathlib

open BigOperators Real Nat Topology Rat

theorem LeanGolf.minif2f.amc12a_2019_p9 (a : ℕ → ℚ) (h₀ : a 1 = 1) (h₁ : a 2 = 3 / 7)
    (h₂ : ∀ n ≥ 3, a n = a (n - 2 : ℕ) * a (n - 1 : ℕ) / (2 * a (n - 2 : ℕ) - a (n - 1 : ℕ))) :
    ↑(a 2019).den + (a 2019).num = (8078) := by
  sorry
