import Mathlib

open BigOperators Real Nat Topology Rat

theorem LeanGolf.minif2f.amc12_2001_p21
  (a b c d : ℕ)
  (h₀ : a * b * c * d = Nat.factorial 8)
  (h₁ : a * b + a + b = 524)
  (h₂ : b * c + b + c = 146)
  (h₃ : c * d + c + d = 104) :
  ↑a - ↑d = (10 : ℤ) := by
  have H₁ : (a + 1) * (b + 1) = 525 := by nlinarith only [h₁]
  have H₂ : (b + 1) * (c + 1) = 147 := by nlinarith only [h₂]
  have H₃ : (c + 1) * (d + 1) = 105 := by nlinarith only [h₃]
  have B₁ : b + 1 ∣ 525 := ⟨a + 1, by simpa [mul_comm] using H₁.symm⟩
  have B₂ : b + 1 ∣ 147 := ⟨c + 1, H₂.symm⟩
  have C₁ : c + 1 ∣ 147 := ⟨b + 1, by simpa [mul_comm] using H₂.symm⟩
  have C₂ : c + 1 ∣ 105 := ⟨d + 1, H₃.symm⟩
  have B : b + 1 ∣ 21 := Nat.dvd_gcd B₁ B₂
  have C : c + 1 ∣ 21 := Nat.dvd_gcd C₁ C₂
  have D (k : ℕ) (hk : k + 1 ∣ 21) : k = 0 ∨ k = 2 ∨ k = 6 ∨ k = 20 := by
    have hm : k + 1 ∈ Nat.divisors 21 := Nat.mem_divisors.mpr ⟨hk, by decide⟩
    rw [show Nat.divisors 21 = {1, 3, 7, 21} by decide] at hm
    simp at hm
    omega
  rcases D b B with rfl | rfl | rfl | rfl <;>
    rcases D c C with rfl | rfl | rfl | rfl <;>
    norm_num at H₂ <;> norm_num at H₁ H₃
  · have ea : a = 74 := by omega
    have ed : d = 4 := by omega
    norm_num [ea, ed, Nat.factorial] at h₀
  · have ea : a = 24 := by omega
    have ed : d = 14 := by omega
    norm_num [ea, ed]
