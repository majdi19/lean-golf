import Mathlib.FieldTheory.Finite.Basic

theorem LeanGolf.fermat_little {p : ℕ} [Fact p.Prime] {a : ZMod p} (ha : a ≠ 0) : a ^ (p - 1) = 1 := by
  have h := pow_card_eq_one (x := Units.mk0 a ha)
  rw [ZMod.card_units p] at h
  simpa using congrArg Units.val h
