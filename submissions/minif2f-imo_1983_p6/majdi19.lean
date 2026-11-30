import Mathlib
import Aesop

theorem LeanGolf.minif2f.imo_1983_p6
  (T : Affine.Triangle ℝ (EuclideanSpace ℝ (Fin 2))) :
  let a := dist (T.points 1) (T.points 2)
  let b := dist (T.points 0) (T.points 2)
  let c := dist (T.points 0) (T.points 1)
  0 ≤ a^2 * b * (a - b) + b^2 * c * (b - c) + c^2 * a * (c - a) ∧
  (0 = a^2 * b * (a - b) + b^2 * c * (b - c) + c^2 * a * (c - a) ↔
  (a = b ∧ a = c)) := by
  let f (a b c : ℝ) := a^2*b*(a-b)+b^2*c*(b-c)+c^2*a*(c-a)
  have K (A B C : ℝ) (hc : 0 < C) (hcb : C≤B) (hba : B≤A) (hA : A≤B+C) :
      (0≤f A B C ∧ (f A B C=0 → A=B ∧ A=C)) ∧
      (0≤f A C B ∧ (f A C B=0 → A=B ∧ A=C)) := by
    let x := B-C
    let y := A-B
    let z := B+C-A
    have hx : 0≤x := sub_nonneg.mpr hcb
    have hy : 0≤y := sub_nonneg.mpr hba
    have hz : 0≤z := sub_nonneg.mpr hA
    let Q := y^2*(y+z)^2+x^2*z^2
    have B₁ : 0≤f A B C-Q := by
      rw [show f A B C-Q = 2*x^3*y+x^3*z+6*x^2*y^2+5*x^2*y*z+6*x*y^3+
        6*x*y^2*z+x*y*z^2+y^4+y^3*z by dsimp [f,Q,x,y,z]; ring]
      positivity
    have B₂ : 0≤f A C B-Q := by
      rw [show f A C B-Q = x^3*z+2*x^2*y*z+2*x*y^3+3*x*y^2*z+x*y*z^2+y^4+y^3*z
        by dsimp [f,Q,x,y,z]; ring]
      positivity
    have R (u : ℝ) (h : 0≤u-Q) : 0≤u ∧ (u=0 → A=B ∧ A=C) := by
      have q : 0≤Q := by dsimp only [Q]; positivity
      refine ⟨by linarith,?_⟩
      intro eu
      have yz : y+z=C := by dsimp [y,z]; ring
      have ey : y=0 := by
        by_contra he
        have p : 0<y^2*(y+z)^2 := mul_pos (sq_pos_of_ne_zero he) (sq_pos_of_pos (yz.symm ▸ hc))
        dsimp only [Q] at h
        nlinarith only [h,eu,p,mul_nonneg (sq_nonneg x) (sq_nonneg z)]
      have ez : z=C := by linarith only [ey,yz]
      have ex : x=0 := by
        by_contra he
        have p : 0<x^2*z^2 := mul_pos (sq_pos_of_ne_zero he) (sq_pos_of_pos (ez.symm ▸ hc))
        dsimp only [Q] at h
        nlinarith only [h,eu,p,mul_nonneg (sq_nonneg y) (sq_nonneg (y+z))]
      dsimp [x,y] at ey ex
      exact ⟨by linarith,by linarith⟩
    exact ⟨R _ B₁,R _ B₂⟩
  have L (a b c : ℝ) (hb : 0 < b) (hc : 0 < c) (hb₁ : b≤a) (hc₁ : c≤a) (h : a≤b+c) :
      0≤f a b c ∧ (f a b c=0 → a=b ∧ a=c) := by
    rcases le_total c b with e|e
    · exact (K a b c hc e hb₁ h).1
    · have p := (K a c b hb e hc₁ (by linarith)).2
      exact ⟨p.1,fun z => ⟨(p.2 z).2,(p.2 z).1⟩⟩
  have C (a b c : ℝ) : f a b c=f b c a := by dsimp [f]; ring
  let a := dist (T.points 1) (T.points 2)
  let b := dist (T.points 0) (T.points 2)
  let c := dist (T.points 0) (T.points 1)
  have pa : 0 < a := dist_pos.mpr (fun e => (by decide : (1:Fin 3)≠2) (T.independent.injective e))
  have pb : 0 < b := dist_pos.mpr (fun e => (by decide : (0:Fin 3)≠2) (T.independent.injective e))
  have pc : 0 < c := dist_pos.mpr (fun e => (by decide : (0:Fin 3)≠1) (T.independent.injective e))
  have ta : a≤b+c := by
    calc
      a ≤ dist (T.points 1) (T.points 0)+b := dist_triangle (T.points 1) (T.points 0) (T.points 2)
      _ = c+b := by rw [dist_comm (T.points 1) (T.points 0)] <;> rfl
      _ = b+c := add_comm c b
  have tb : b≤c+a := by
    exact dist_triangle (T.points 0) (T.points 1) (T.points 2)
  have tc : c≤a+b := by
    calc
      c ≤ b+dist (T.points 2) (T.points 1) := dist_triangle (T.points 0) (T.points 2) (T.points 1)
      _ = b+a := by rw [dist_comm (T.points 2) (T.points 1)] <;> rfl
      _ = a+b := add_comm b a
  change 0≤f a b c ∧ (0=f a b c ↔ a=b ∧ a=c)
  have F : 0≤f a b c ∧ (f a b c=0 → a=b ∧ a=c) := by
    have J (p : a≤c) (q : b≤c) : 0≤f a b c ∧ (f a b c=0 → a=b ∧ a=c) := by
      have l := L c a b pa pb p q tc
      rw [C c a b] at l
      exact ⟨l.1,fun h => ⟨(l.2 h).1.symm.trans (l.2 h).2,(l.2 h).1.symm⟩⟩
    rcases le_total b a with h|h
    · rcases le_total c a with e|e
      · exact L a b c pb pc h e ta
      · exact J e (h.trans e)
    · rcases le_total c b with e|e
      · have l := L b c a pc pa e h tb
        rw [← C a b c] at l
        exact ⟨l.1,fun z => ⟨(l.2 z).2.symm,(l.2 z).2.symm.trans (l.2 z).1⟩⟩
      · exact J (h.trans e) e
  exact ⟨F.1,⟨fun h => F.2 h.symm,by rintro ⟨h,j⟩; simp [f,←h,←j]⟩⟩
