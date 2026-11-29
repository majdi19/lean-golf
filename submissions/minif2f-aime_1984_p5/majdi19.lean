import Mathlib

theorem LeanGolf.minif2f.aime_1984_p5 (a b : ℝ) (h₀ : 0 < a ∧ 0 < b) (h₁ : Real.logb 8 a + Real.logb 4 (b ^ 2) = 5)
    (h₂ : Real.logb 8 b + Real.logb 4 (a ^ 2) = 7) : a * b = (512) := by
  have ⟨i,j⟩:=h₀
  have e:=log_pow (2:ℝ)
  have f:=e 2
  have g:=e 9
  have e:=e 3
  norm_num[logb]at*;simp[e,f]at*;field_simp at*;apply log_injOn_pos (mul_pos i j);simp;grind[log_mul]
