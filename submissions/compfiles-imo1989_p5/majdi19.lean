import Mathlib.Algebra.IsPrimePow
import Mathlib.Data.Nat.ModEq
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Tactic

namespace Imo1989P5

theorem _root_.LeanGolf.compfiles.imo1989_p5 (n : ℕ) : ∃ m, ∀ j < n, ¬IsPrimePow (m + j) := by
  let F := Nat.factorial (n + 1)
  refine ⟨F ^ 2 + 2, fun j hj h => ?_⟩
  let u := j + 2
  obtain ⟨v, hv⟩ := Nat.dvd_factorial (m := u) (n := n + 1) (by dsimp [u]; omega) (by dsimp [u]; omega)
  have fv : F = u * v := hv
  have vp : 0 < v := Nat.pos_of_ne_zero (fun e => by
    have p : 0 < F := Nat.factorial_pos _
    rw [fv, e, Nat.mul_zero] at p
    omega)
  let w := u * v ^ 2 + 1
  have hprod : F ^ 2 + 2 + j = u * w := by rw [fv]; dsimp [u, w]; ring
  have cp : u.Coprime w := by
    dsimp [w]
    rw [Nat.coprime_mul_left_add_right]
    simp
  have ua : u ≠ 1 := by dsimp [u]; omega
  have wa : w ≠ 1 := by
    have p : 0 < u * v ^ 2 := Nat.mul_pos (by dsimp [u]; omega) (pow_pos vp _)
    dsimp [w]
    omega
  obtain ⟨q, hq, hqu⟩ := Nat.exists_prime_and_dvd ua
  obtain ⟨r, hr, hrw⟩ := Nat.exists_prime_and_dvd wa
  rw [hprod] at h
  obtain ⟨p, k, hp, hk, e⟩ := (isPrimePow_nat_iff _).mp h
  have eqQ : q = p := Nat.prime_dvd_prime_iff_eq hq hp |>.mp (hq.dvd_of_dvd_pow
    (e.symm ▸ hqu.trans (dvd_mul_right u w)))
  have eqR : r = p := Nat.prime_dvd_prime_iff_eq hr hp |>.mp (hr.dvd_of_dvd_pow
    (e.symm ▸ hrw.trans (dvd_mul_left w u)))
  exact hp.ne_one (Nat.eq_one_of_dvd_coprimes cp (eqQ ▸ hqu) (eqR ▸ hrw))
