import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

theorem LeanGolf.sum_cubes (n : ℕ) :
    (Finset.range (n + 1)).sum (fun i => i ^ 3) = ((Finset.range (n + 1)).sum id) ^ 2 := by
  have T (n:ℕ) : 2*(Finset.range (n+1)).sum id=n*(n+1) := by
    induction n <;> simp_all [Finset.sum_range_succ,Nat.mul_add] <;> ring
  induction n with
  | zero => rfl
  | succ n h =>
    rw [Finset.sum_range_succ _ (n+1),h,Finset.sum_range_succ _ (n+1)]
    change _+(n+1)^3=(_+(n+1))^2
    nlinarith only [congrArg (·*(n+1)) (T n)]
