import Mathlib
import Mathlib.Tactic.LinearCombination

noncomputable section

namespace Usa1973P4

abbrev solution_set : Set (ℂ × ℂ × ℂ) := { ⟨1, 1, 1⟩ }

theorem _root_.LeanGolf.compfiles.usa1973_p4 (x y z : ℂ) :
    x + y + z = 3 ∧
    x ^ 2 + y ^ 2 + z ^ 2 = 3 ∧
    x ^ 3 + y ^ 3 + z ^ 3 = 3 ↔ ⟨x,y,z⟩ ∈ solution_set := by
  simp only [solution_set, Set.mem_singleton_iff, Prod.mk.injEq]
  constructor
  · rintro ⟨s,p,q⟩
    have h : x*y+y*z+z*x=3 := by linear_combination ((x+y+z+3)*s-p)/2
    have t : x*y*z=1 := by
      linear_combination (q-((x+y+z)^2+3*(x+y+z)+9-3*(x*y+y*z+z*x))*s+9*h)/3
    have H (a b c : ℂ) (S : a+b+c=3) (P : a*b+b*c+c*a=3) (T : a*b*c=1) : a=1 := by
      have e : (a-1)^3=0 := by linear_combination a^2*S-a*P+T
      exact sub_eq_zero.mp ((pow_eq_zero_iff (by decide)).mp e)
    refine ⟨H x y z s h t, H y z x ?_ ?_ ?_, H z x y ?_ ?_ ?_⟩ <;>
      first | linear_combination s | linear_combination h | linear_combination t
  · rintro ⟨rfl,rfl,rfl⟩
    norm_num
