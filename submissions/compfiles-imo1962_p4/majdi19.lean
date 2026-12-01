import Mathlib.Analysis.SpecialFunctions.Trigonometric.Complex

theorem _root_.LeanGolf.compfiles.imo1962_p4 {x : ℝ} : ProblemEquation x ↔ x ∈ solutionSet := by
  change (Real.cos x)^2+(Real.cos (2*x))^2+(Real.cos (3*x))^2=1 ↔
    ∃ k : ℤ,x=(2*(k:ℝ)+1)*Real.pi/4 ∨ x=(2*(k:ℝ)+1)*Real.pi/6
  have C (u : ℝ) : Real.cos u=0 ↔ ∃ k : ℤ,u=Real.pi/2+(k:ℝ)*Real.pi := by
    rw [← Real.sin_pi_div_two_sub,Real.sin_eq_zero_iff]
    constructor <;> rintro ⟨k,h⟩ <;> refine ⟨-k,?_⟩ <;> push_cast <;> linarith only [h]
  have C₂ : Real.cos (2*x)=2*(Real.cos x)^2-1 := by
    rw [show 2*x=x+x by ring,Real.cos_add]
    nlinarith [Real.sin_sq_add_cos_sq x]
  have C₃ : Real.cos (3*x)=4*(Real.cos x)^3-3*Real.cos x := by
    rw [show 3*x=2*x+x by ring,Real.cos_add,C₂,Real.sin_two_mul]
    nlinarith only [congrArg (fun u : ℝ => u*Real.cos x) (Real.sin_sq_add_cos_sq x)]
  have D : (Real.cos x)^2+(Real.cos (2*x))^2+(Real.cos (3*x))^2-1=
      2*Real.cos x*Real.cos (2*x)*Real.cos (3*x) := by
    rw [C₂,C₃]
    ring
  have E : (Real.cos x)^2+(Real.cos (2*x))^2+(Real.cos (3*x))^2=1 ↔
      Real.cos (2*x)=0 ∨ Real.cos (3*x)=0 := by
    constructor
    · intro h
      rw [h,sub_self] at D
      rcases mul_eq_zero.mp D.symm with e|e
      · rcases mul_eq_zero.mp e with e|e
        · have j := (mul_eq_zero.mp e).resolve_left (by norm_num : (2:ℝ)≠0)
          exact Or.inr (by rw [C₃,j] <;> norm_num)
        · exact Or.inl e
      · exact Or.inr e
    · rintro (h|h)
      · rw [h] at D
        rw [h]
        linarith only [D]
      · rw [h] at D
        rw [h]
        linarith only [D]
  rw [E,C,C]
  constructor
  · rintro (⟨k,h⟩|⟨k,h⟩)
    · exact ⟨k,Or.inl (by linarith only [h,show (2*(k:ℝ)+1)*Real.pi/4=((k:ℝ)*Real.pi+Real.pi/2)/2 by ring])⟩
    · exact ⟨k,Or.inr (by linarith only [h,show (2*(k:ℝ)+1)*Real.pi/6=((k:ℝ)*Real.pi+Real.pi/2)/3 by ring])⟩
  · rintro ⟨k,h|h⟩
    · exact Or.inl ⟨k,by rw [h]; ring⟩
    · exact Or.inr ⟨k,by rw [h]; ring⟩
