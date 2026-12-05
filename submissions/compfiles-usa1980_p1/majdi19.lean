import Mathlib.Analysis.Normed.Field.Basic
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.LinearCombination.Lemmas
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

theorem _root_.LeanGolf.compfiles.usa1980_p1 {A a B b C h k x₁ x₂ x₃ : ℝ} (hh : 0 < h)
    (h1 : x₁ = h * A + k) (h2 : a = h * x₁ + k)
    (h3 : x₂ = h * B + k) (h4 : b = h * x₂ + k)
    (h5 : x₃ = h * C + k) (hne : x₁ ≠ x₂) :
    x₃ = solution A a B b C := by
  have ne : A - B ≠ 0 := by
    intro e
    apply hne
    rw [h1, h3, sub_eq_zero.mp e]
  have ea : a = h^2*A+(h+1)*k := by rw [h2, h1]; ring
  have eb : b = h^2*B+(h+1)*k := by rw [h4, h3]; ring
  have rat : (a-b)/(A-B) = h^2 := by
    apply (div_eq_iff ne).2
    rw [ea, eb]
    ring
  have num : b*A-a*B = k*((A-B)*(h+1)) := by
    rw [eb, ea]
    ring
  have den : (A-B)*(h+1) ≠ 0 := mul_ne_zero ne (by linarith)
  rw [solution, rat, Real.sqrt_sq hh.le, num, mul_div_cancel_right₀ _ den, h5, mul_comm C h]
