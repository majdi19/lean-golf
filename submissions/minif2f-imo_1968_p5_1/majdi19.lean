import Mathlib

theorem LeanGolf.minif2f.imo_1968_p5_1
  (a : ℝ)
  (f : ℝ → ℝ)
  (h₀ : 0 < a)
  (h₁ : ∀ x, f (x + a) = 1 / 2 + Real.sqrt (f x - (f x)^2)) :
  ∃ b > 0, ∀ x, f (x + b) = f x := by
  have N (x : ℝ) : 1/2 ≤ f x := by
    have e := h₁ (x-a)
    rw [show x-a+a=x by ring] at e
    linarith [Real.sqrt_nonneg (f (x-a)-(f (x-a))^2)]
  have L (x : ℝ) : f x ≤ 1 := by
    have e := h₁ (x-a)
    rw [show x-a+a=x by ring] at e
    have u : Real.sqrt (f (x-a)-(f (x-a))^2) ≤ 1/2 := by
      apply (Real.sqrt_le_iff).2
      constructor
      · norm_num
      · nlinarith [sq_nonneg (f (x-a)-1/2)]
    linarith
  have Q (x : ℝ) : (f (x+a)-1/2)^2=f x-(f x)^2 := by
    have P := mul_nonneg (show 0≤f x by linarith [N x]) (show 0≤1-f x by linarith [L x])
    rw [show f (x+a)-1/2=Real.sqrt (f x-(f x)^2) by linarith only [h₁ x],
      Real.sq_sqrt (by nlinarith only [P])]
  refine ⟨a+a,by linarith,fun x => ?_⟩
  have E : (f (x+a+a)-1/2)^2=(f x-1/2)^2 := by nlinarith only [Q x,Q (x+a)]
  rw [← add_assoc]
  nlinarith only [E,N x,N (x+a+a)]
