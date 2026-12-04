import Mathlib

open BigOperators Real Nat Topology Rat Finset Set

theorem LeanGolf.minif2f.aime_1996_p5
  (a b c r s t : ℂ)
  (hroots : {a, b, c} = (Cubic.mk 1 3 4 (-11)).roots)
  (hroots' : {a + b, b + c, c + a} = (Cubic.mk 1 r s t).roots) :
  t = 23 := by
  have H (x y z p q r : ℂ) (h : (Cubic.mk 1 p q r).roots = {x,y,z}) :
      p = -(x+y+z) ∧ q = x*y+x*z+y*z ∧ r = -(x*y*z) := by
    have he : (Cubic.map (RingHom.id ℂ) (Cubic.mk 1 p q r)).roots = {x,y,z} := h
    exact ⟨by simpa using Cubic.b_eq_three_roots (ha := by norm_num) he,
      by simpa using Cubic.c_eq_three_roots (ha := by norm_num) he,
      by simpa using Cubic.d_eq_three_roots (ha := by norm_num) he⟩
  obtain ⟨B,C,D⟩ := H a b c 3 4 (-11) hroots.symm
  obtain ⟨_,_,T⟩ := H (a+b) (b+c) (c+a) r s t hroots'.symm
  linear_combination T + (a+b+c)*C - 4*B + D
