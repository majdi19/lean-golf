import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Linarith

theorem LeanGolf.am_gm (x y : ℝ) (hx : 0 ≤ x) (hy : 0 ≤ y) : Real.sqrt (x * y) ≤ (x + y) / 2 := by grind [Real.sqrt_le_iff,sq_nonneg (x-y)]
