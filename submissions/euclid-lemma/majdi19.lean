import Mathlib.Data.Nat.Prime.Basic

theorem LeanGolf.euclid_lemma {p m n : ℕ} (pp : p.Prime) : p ∣ m * n ↔ p ∣ m ∨ p ∣ n := by rw [← not_iff_not,not_or]; simp only [← pp.coprime_iff_not_dvd,Nat.coprime_mul_iff_right]
