import Mathlib

theorem LeanGolf.minif2f.imo_1966_p4 (n : ℕ) (x : ℝ) (h₀ : ∀ t : ℕ, t ≤ n → ∀ k : ℤ, x ≠ k * π / 2 ^ t)
    (h₁ : 0 < n) :
    ∑ i ∈ Finset.Icc 1 n, 1 / Real.sin (2 ^ i * x) = 1 / Real.tan x - 1 / Real.tan (2 ^ n * x) := by
  have I (u : ℝ) (h : Real.sin (2*u)≠0) :
      1/Real.sin (2*u)=1/Real.tan u-1/Real.tan (2*u) := by
    have p : Real.sin u≠0 := by intro e; apply h; simp [Real.sin_two_mul,e]
    rw [Real.tan_eq_sin_div_cos,Real.tan_eq_sin_div_cos,one_div_div,one_div_div]
    field_simp [h,p]
    rw [Real.sin_two_mul,Real.cos_two_mul]
    nlinarith only [congrArg (fun z : ℝ => z*Real.sin u) (Real.sin_sq_add_cos_sq u)]
  have N (i : ℕ) (h : i≤n) : Real.sin (2^i*x)≠0 := by
    intro e
    obtain ⟨k,j⟩ := Real.sin_eq_zero_iff.mp e
    apply h₀ i h k
    apply (eq_div_iff (by positivity)).2
    simpa [mul_comm] using j.symm
  have W (k : ℕ) (h : k≤n) :
      (∑ i ∈ Finset.Icc 1 k, 1/Real.sin (2^i*x))=1/Real.tan x-1/Real.tan (2^k*x) := by
    induction k with
    | zero => simp
    | succ k ih =>
      rw [Finset.sum_Icc_succ_top (by omega),ih (by omega)]
      have e : 2^(k+1)*x=2*(2^k*x) := by rw [pow_succ]; ring
      rw [e,I _ (e ▸ N (k+1) h)]
      ring
  exact W n le_rfl
