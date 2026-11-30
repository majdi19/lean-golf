import Mathlib

theorem LeanGolf.minif2f.imo_1973_p3 :
  IsLeast {a^2 + b^2 | (a : ℝ) (b : ℝ) (_ : ∃ x, x^4 + a * x^3 + b * x^2 + a * x + 1 = 0)} (4 / 5) := by
  refine ⟨⟨-4/5,-2/5,⟨1,by norm_num⟩,by norm_num⟩,?_⟩
  rintro _ ⟨a,b,⟨x,h⟩,rfl⟩
  have hn : x ≠ 0 := by rintro rfl; norm_num at h
  let t := x + 1/x
  have E : t^2+a*t+b=2 := by
    dsimp [t]
    field_simp
    linarith only [h]
  have T : 4 ≤ t^2 := by
    have F : t^2-4=(x-1/x)^2 := by dsimp [t]; field_simp; ring
    linarith only [F,sq_nonneg (x-1/x)]
  have A : (t^2-2)^2 ≤ (a^2+b^2)*(t^2+1) := by nlinarith only [sq_nonneg (a-b*t), congrArg (fun y => (y-t^2)^2) E]
  have B : (4/5)*(t^2+1) ≤ (t^2-2)^2 := by nlinarith only [mul_nonneg (sub_nonneg.mpr T) (by nlinarith only [T] : 0 ≤ t^2-4/5)]
  exact le_of_mul_le_mul_right (B.trans A) (by positivity)
