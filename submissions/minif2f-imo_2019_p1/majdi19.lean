import Mathlib

theorem LeanGolf.minif2f.imo_2019_p1
  (f : ℤ → ℤ) :
  ((∀ a b, f (2 * a) + (2 * f b) = f (f (a + b))) ↔ (∀ z, f z = 0 \/ ∃ c, ∀ z, f z = 2 * z + c)) := by
  constructor
  · intro H
    have D (a : ℤ) : f (2*a)=2*f a-f 0 := by
      have p := H a 0
      have q := H 0 a
      simp at p q
      linarith
    have A (a b : ℤ) : f (a+b)=f a+f b-f 0 := by
      have p := H a b
      have q := H 0 (a+b)
      simp at q
      linarith [D a]
    let k := f 1-f 0
    have L (n : ℤ) : f n=k*n+f 0 := by
      induction n using Int.induction_on with
      | zero => simp
      | succ n ih =>
        rw [A]
        dsimp [k] at *
        nlinarith
      | pred n ih =>
        have e := A (-(n:ℤ)-1) 1
        rw [sub_add_cancel] at e
        dsimp [k] at *
        nlinarith
    have J : k*(k-2)=0 := by
      have p := H 0 0
      have q := H 0 1
      simp at p q
      rw [L (f 0)] at p
      have e : f 1=k+f 0 := by simp [k]
      rw [L (f 1),e] at q
      nlinarith only [p,q]
    rcases mul_eq_zero.mp J with e|e
    · have eq (n : ℤ) : f n=f 0 := by simp [L n,e]
      have p := H 0 0
      simp only [mul_zero,add_zero,eq (f 0)] at p
      exact fun z => Or.inl (by rw [eq]; omega)
    · have j : k=2 := by omega
      exact fun _ => Or.inr ⟨f 0,fun z => by rw [L,j]⟩
  · intro H a b
    rcases em (∃ c, ∀ z, f z=2*z+c) with h|h
    · obtain ⟨c,h⟩ := h
      simp [h]; ring
    · have e (z : ℤ) : f z=0 := (H z).resolve_right h
      simp [e]
