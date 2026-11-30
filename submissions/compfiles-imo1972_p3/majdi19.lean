import Mathlib.Tactic
import Mathlib.Data.Nat.Choose.Basic

theorem _root_.LeanGolf.compfiles.imo1972_p3 (m n : ℕ) :
    m ! * n ! * (m + n)! ∣ (2 * m)! * (2 * n)! := by
  let S (a b : ℕ) : ℚ := ((2*a).factorial:ℚ)*((2*b).factorial:ℚ)/((a.factorial :ℚ)*(b.factorial :ℚ)*((a+b).factorial:ℚ))
  have F (a b : ℕ) : S a (b+1)=2*(2*(b:ℚ)+1)/(a+b+1)*S a b := by
    dsimp [S]
    rw [show 2*(b+1)=2*b+1+1 by omega,Nat.factorial_succ (2*b+1),Nat.factorial_succ (2*b),
      Nat.factorial_succ b,show a+(b+1)=a+b+1 by omega,Nat.factorial_succ (a+b)]
    push_cast
    have h : 0 < (b:ℚ)+1 := by positivity
    have i : 0 < (a:ℚ)+(b:ℚ)+1 := by positivity
    field_simp [h.ne',i.ne'] <;> ring
  have Y (a b : ℕ) : S a b=S b a := by
    dsimp [S]
    rw [Nat.add_comm a b,mul_comm ((2*a).factorial:ℚ),mul_comm (a.factorial :ℚ)]
  have R (a b : ℕ) : S a (b+1)+S (a+1) b=4*S a b := by
    rw [F a b,Y (a+1) b,F b a,← Y a b,add_comm (b:ℚ) (a:ℚ)]
    have e : 0 < (a:ℚ)+(b:ℚ)+1 := by positivity
    field_simp [e.ne'] <;> ring
  have I (b : ℕ) : ∀ a, ∃ z : ℤ, S a b=(z:ℚ) := by
    induction b with
    | zero =>
      intro a
      refine ⟨(2*a).choose a,?_⟩
      have E : (2*a).choose a*a.factorial *a.factorial =(2*a).factorial := by
        simpa [two_mul] using Nat.add_choose_mul_factorial_mul_factorial a a
      dsimp [S]
      simp only [mul_zero,Nat.factorial_zero,Nat.cast_one,mul_one,add_zero,Int.cast_natCast]
      apply (div_eq_iff (by positivity)).2
      exact_mod_cast (show (2*a).factorial =(2*a).choose a*(a.factorial *a.factorial ) by simpa [mul_assoc] using E.symm)
    | succ b ih =>
      intro a
      obtain ⟨u,h⟩ := ih a
      obtain ⟨v,j⟩ := ih (a+1)
      refine ⟨4*u-v,?_⟩
      have e := R a b
      rw [h,j] at e
      push_cast
      linarith only [e]
  obtain ⟨z,h⟩ := I n m
  have p : 0 ≤ S m n := by dsimp [S]; positivity
  have q : 0 ≤ z := by rw [h] at p; exact_mod_cast p
  refine ⟨z.toNat,?_⟩
  have e : (z.toNat:ℚ)=(z:ℚ) := by exact_mod_cast Int.toNat_of_nonneg q
  rw [← e] at h
  dsimp [S] at h
  have H := (div_eq_iff (by positivity)).mp h
  exact_mod_cast (by simpa [mul_assoc,mul_left_comm,mul_comm] using H :
    ((2*m).factorial:ℚ)*((2*n).factorial:ℚ)=(m.factorial :ℚ)*(n.factorial :ℚ)*((m+n).factorial:ℚ)*z.toNat)
