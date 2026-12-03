import Mathlib

open BigOperators Real Nat Topology Rat

theorem LeanGolf.minif2f.amc12a_2009_p15 (n : ℕ) (h₀ : 0 < n)
  (h₁ : (∑ k ∈ Finset.Icc 1 n, ↑k * Complex.I ^ k) = 48 + 49 * Complex.I) : n = 97 := by
  have identity (m : ℕ) :
      (∑ k ∈ Finset.Icc 1 m, (k : ℂ) * Complex.I ^ k) * (1 - Complex.I) ^ 2 =
      Complex.I - (m + 1 : ℂ) * Complex.I ^ (m + 1) + m * Complex.I ^ (m + 2) := by
    induction m with
    | zero => simp
    | succ m ih =>
      rw [Finset.sum_Icc_succ_top (by omega), add_mul, ih]
      simp only [Nat.cast_succ, pow_succ, Nat.reduceAdd]
      ring
  have H := identity n
  rw [h₁] at H
  have P : Complex.I ^ n = Complex.I ^ (n % 4) := calc
    _ = Complex.I ^ (n % 4 + 4 * (n / 4)) := by rw [Nat.mod_add_div]
    _ = _ := by rw [pow_add, pow_mul, Complex.I_pow_four, one_pow, mul_one]
  rw [show n + 2 = n + 1 + 1 by omega, pow_succ Complex.I (n + 1), pow_succ Complex.I n, P] at H
  have M : n % 4 = 0 ∨ n % 4 = 1 ∨ n % 4 = 2 ∨ n % 4 = 3 := by omega
  rcases M with e | e | e | e <;> rw [e] at H <;>
    have R := congrArg Complex.re H <;> have J := congrArg Complex.im H <;>
    norm_num [pow_succ, pow_two, Complex.mul_re, Complex.mul_im] at R J <;>
    first | linarith | exact_mod_cast (show (n : ℝ) = 97 by linarith)
