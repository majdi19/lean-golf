import Mathlib

theorem LeanGolf.minif2f.aime_1988_p3 (x : ℝ) (h₀ : 1 < x)
    (h₁ : Real.logb 2 (Real.logb 8 x) = Real.logb 8 (Real.logb 2 x)) : Real.logb 2 x ^ 2 = (27) := by
  have e:=log_pow (2:ℝ) 3
  have g:=log_pow (3:ℝ) 3
  have t:=logb_pos one_lt_two h₀
  norm_num at e g
  rw[show logb 8 x=logb 2 x/3 by grind[logb],logb,logb.eq_1 8,log_div t.ne' (by simp),e]at h₁
  field_simp at h₁;apply log_injOn_pos (pow_pos t 2) (by simp);simp;linarith
