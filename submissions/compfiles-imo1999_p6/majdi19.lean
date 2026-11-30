import Mathlib.Tactic

theorem _root_.LeanGolf.compfiles.imo1999_p6 (f : ℝ → ℝ) :
    f ∈ SolutionSet ↔
    ∀ x y, f (x - f y) = f (f y) + x * f y + f x - 1 := by
  constructor
  · intro h
    change f=(fun x : ℝ => 1-x^2/2) at h
    rw [h]
    intro x y
    ring
  · intro H
    let A (x : ℝ) := f x+x^2/2-f 0
    let k := (1-f 0)/2
    have H₀ := H 0 0
    have h₀ : f 0 ≠ 0 := by
      intro e
      simp [e] at H₀
    have T (y x : ℝ) : A (x-f y)=A x-k := by
      have e := H x y
      have j := H (f y) y
      rw [sub_self] at j
      dsimp [A,k]
      nlinarith only [e,j]
    have U (y x : ℝ) : A (x+f y)=A x+k := by
      have e := T y (x+f y)
      rw [add_sub_cancel_right] at e
      linarith only [e]
    have O (x : ℝ) : A (x+1)=A x+k := by
      simp only [zero_sub,zero_mul,add_zero] at H₀
      rw [show x+1=x+f (f 0)+f 0-f (-f 0) by linarith only [H₀],
        T (-f 0),U 0,U (f 0)]
      ring
    have E (x : ℝ) : A (x*f 0)=0 := by
      have e := H x 0
      rw [show x*f 0=0+f (x-f 0)-f x-f (f 0)+1 by linarith only [e],
        O,T (f 0),T x,U (x-f 0)]
      dsimp [A]
      ring
    have Z (x : ℝ) : A x=0 := by
      have e := E (x/f 0)
      rwa [div_mul_cancel₀ _ h₀] at e
    have j := U 0 0
    rw [Z,Z] at j
    have h : f 0=1 := by dsimp [k] at j; linarith only [j]
    change f = fun x : ℝ => 1-x^2/2
    apply funext
    intro x
    have z := Z x
    dsimp [A] at z
    linarith only [z,h]
