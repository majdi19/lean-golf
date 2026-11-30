import Mathlib

theorem LeanGolf.minif2f.imo_1963_p5 :
  Real.cos (π / 7) - Real.cos (2 * π / 7) + Real.cos (3 * π / 7) = 1 / 2 := by
  let t := Real.pi/7
  have h : 0 < Real.sin t := Real.sin_pos_of_pos_of_lt_pi (by dsimp [t]; positivity)
    (by dsimp [t]; linarith [Real.pi_pos])
  have A (x : ℝ) : 2*Real.sin t*Real.cos x=Real.sin (x+t)-Real.sin (x-t) := by
    rw [Real.sin_add,Real.sin_sub]
    ring
  have B : Real.sin (t*4)=Real.sin (t*3) := by
    rw [show t*4=Real.pi-t*3 by dsimp [t]; ring,Real.sin_pi_sub]
  have e := A t
  have f := A (t*2)
  have g := A (t*3)
  rw [show t+t=t*2 by ring,sub_self,Real.sin_zero] at e
  rw [show t*2+t=t*3 by ring,show t*2-t=t by ring] at f
  rw [show t*3+t=t*4 by ring,show t*3-t=t*2 by ring,B] at g
  rw [show 2*Real.pi/7=t*2 by dsimp [t]; ring,show 3*Real.pi/7=t*3 by dsimp [t]; ring]
  exact mul_left_cancel₀ (show 2*Real.sin t ≠ 0 by positivity) (by linarith only [e,f,g])
