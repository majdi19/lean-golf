import Mathlib.Tactic

noncomputable section

namespace Imo1979P5

abbrev solution_set : Set ℝ := {0, 1, 4, 9, 16, 25}

theorem _root_.LeanGolf.compfiles.imo1979_p5 (a : ℝ) :
  (∃ x1 x2 x3 x4 x5 : ℝ,
    x1 ≥ 0 ∧ x2 ≥ 0 ∧ x3 ≥ 0 ∧ x4 ≥ 0 ∧ x5 ≥ 0 ∧
    x1 + 2*x2 + 3*x3 + 4*x4 + 5*x5 = a ∧
    x1 + 2^3*x2 + 3^3*x3 + 4^3*x4 + 5^3*x5 = a^2 ∧
    x1 + 2^5*x2 + 3^5*x3 + 4^5*x4 + 5^5*x5 = a^3 ) ↔ a ∈ solution_set := by
  change _ ↔ a = 0 ∨ a = 1 ∨ a = 4 ∨ a = 9 ∨ a = 16 ∨ a = 25
  constructor
  · rintro ⟨x, y, z, u, v, hx, hy, hz, hu, hv, H, J, K⟩
    have E : x*(1-a)^2+2*y*(4-a)^2+3*z*(9-a)^2+4*u*(16-a)^2+5*v*(25-a)^2 = 0 := by
      linear_combination K - 2*a*J + a^2*H
    have M (t c : ℝ) (he : t * (c-a)^2 = 0) : t = 0 ∨ a = c := by
      rcases mul_eq_zero.mp he with ht | ht
      · exact Or.inl ht
      · right
        exact (sub_eq_zero.mp ((pow_eq_zero_iff (by decide)).mp ht)).symm
    have X : x*(1-a)^2 = 0 := by
      have : 0 ≤ x*(1-a)^2 := by positivity
      have : 0 ≤ 2*y*(4-a)^2 := by positivity
      have : 0 ≤ 3*z*(9-a)^2 := by positivity
      have : 0 ≤ 4*u*(16-a)^2 := by positivity
      have : 0 ≤ 5*v*(25-a)^2 := by positivity
      linarith only [E, ‹0 ≤ x*(1-a)^2›, ‹0 ≤ 2*y*(4-a)^2›, ‹0 ≤ 3*z*(9-a)^2›,
        ‹0 ≤ 4*u*(16-a)^2›, ‹0 ≤ 5*v*(25-a)^2›]
    have Y : (2*y)*(4-a)^2 = 0 := by
      have : 0 ≤ 3*z*(9-a)^2+4*u*(16-a)^2+5*v*(25-a)^2 := by positivity
      linarith only [E, X, this, mul_nonneg (mul_nonneg (by norm_num : (0:ℝ) ≤ 2) hy) (sq_nonneg (4-a))]
    have Z : (3*z)*(9-a)^2 = 0 := by
      have : 0 ≤ 4*u*(16-a)^2+5*v*(25-a)^2 := by positivity
      linarith only [E, X, Y, this, mul_nonneg (mul_nonneg (by norm_num : (0:ℝ) ≤ 3) hz) (sq_nonneg (9-a))]
    have U : (4*u)*(16-a)^2 = 0 := by
      have : 0 ≤ 5*v*(25-a)^2 := by positivity
      linarith only [E, X, Y, Z, this, mul_nonneg (mul_nonneg (by norm_num : (0:ℝ) ≤ 4) hu) (sq_nonneg (16-a))]
    have V : (5*v)*(25-a)^2 = 0 := by linarith only [E, X, Y, Z, U]
    by_contra! bad
    rcases bad with ⟨b0,b1,b4,b9,b16,b25⟩
    apply b0
    linarith only [H, (M _ _ X).resolve_right b1, (M _ _ Y).resolve_right b4,
      (M _ _ Z).resolve_right b9, (M _ _ U).resolve_right b16, (M _ _ V).resolve_right b25]
  · rintro (rfl | rfl | rfl | rfl | rfl | rfl)
    · exact ⟨0,0,0,0,0,by norm_num⟩
    · exact ⟨1,0,0,0,0,by norm_num⟩
    · exact ⟨0,2,0,0,0,by norm_num⟩
    · exact ⟨0,0,3,0,0,by norm_num⟩
    · exact ⟨0,0,0,4,0,by norm_num⟩
    · exact ⟨0,0,0,0,5,by norm_num⟩
