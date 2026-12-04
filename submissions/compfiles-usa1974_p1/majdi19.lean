import Mathlib.Data.Int.Basic
import Mathlib.Algebra.Polynomial.Div

open Int

open Polynomial

namespace Usa1974P1

theorem _root_.LeanGolf.compfiles.usa1974_p1 {P : Polynomial ℤ} (a b c : ℤ) (h_neq : a ≠ b ∧ b ≠ c ∧ c ≠ a) :
  ¬(P.eval a = b ∧ P.eval b = c ∧ P.eval c = a) := by
  rintro ⟨ha, hb, hc⟩
  have H (x y : ℤ) (h : x ∣ y) : x.natAbs ∣ y.natAbs := by
    obtain ⟨k, rfl⟩ := h
    exact ⟨k.natAbs, Int.natAbs_mul _ _⟩
  have i : (a - b).natAbs ∣ (b - c).natAbs := H _ _ (by
    simpa only [ha, hb] using Polynomial.sub_dvd_eval_sub a b P)
  have j : (b - c).natAbs ∣ (c - a).natAbs := H _ _ (by
    simpa only [hb, hc] using Polynomial.sub_dvd_eval_sub b c P)
  have k : (c - a).natAbs ∣ (a - b).natAbs := H _ _ (by
    simpa only [hc, ha] using Polynomial.sub_dvd_eval_sub c a P)
  rcases Int.natAbs_eq_natAbs_iff.mp (Nat.dvd_antisymm i (j.trans k)) with e | e <;>
    rcases Int.natAbs_eq_natAbs_iff.mp (Nat.dvd_antisymm j (k.trans i)) with f | f <;>
    omega
