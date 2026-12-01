import Mathlib.Tactic

theorem _root_.LeanGolf.compfiles.imo2000_p2 (a b c : ℝ) (ha : 0 < a) (hb : 0 < b) (hc : 0 < c)
    (habc : a * b * c = 1) :
    (a - 1 + 1 / b) * (b - 1 + 1 / c) * (c - 1 + 1 / a) ≤ 1 := by
  let x := a*b
  let y := b
  have X : 0 < x := mul_pos ha hb
  have C : c=1/x := (eq_div_iff X.ne').2 (by simpa [x,mul_comm] using habc)
  have A : a=x/y := (eq_div_iff hb.ne').2 rfl
  rw [C,A]
  change (x/y-1+1/y)*(y-1+1/(1/x))*(1/x-1+1/(x/y)) ≤ 1
  have E : (x/y-1+1/y)*(y-1+1/(1/x))*(1/x-1+1/(x/y)) =
      (x+1-y)*(y+x-1)*(1+y-x)/(x*y) := by
    have Y : 0 < y := hb
    field_simp [X.ne',Y.ne']
    ring
  rw [E,div_le_iff₀ (mul_pos X hb),one_mul]
  by_contra hn
  have P : 0 < (x+1-y)*(y+x-1)*(1+y-x) := by linarith [mul_pos X hb]
  have U : 0 ≤ x+1-y := by
    apply le_of_not_gt
    intro u
    exact (not_lt_of_ge (mul_nonpos_of_nonpos_of_nonneg (mul_nonpos_of_nonpos_of_nonneg u.le (by linarith)) (by linarith))) P
  have V : 0 ≤ y+x-1 := by
    apply le_of_not_gt
    intro v
    exact (not_lt_of_ge (mul_nonpos_of_nonpos_of_nonneg (mul_nonpos_of_nonneg_of_nonpos (by linarith) v.le) (by linarith))) P
  have W : 0 ≤ 1+y-x := by
    apply le_of_not_gt
    intro w
    exact (not_lt_of_ge (mul_nonpos_of_nonneg_of_nonpos (mul_nonneg (by linarith) (by linarith)) w.le)) P
  nlinarith only [P,lt_of_not_ge hn,mul_nonneg U (sq_nonneg ((y+x-1)-(1+y-x))),
    mul_nonneg V (sq_nonneg ((1+y-x)-(x+1-y))),mul_nonneg W (sq_nonneg ((x+1-y)-(y+x-1)))]
