import Mathlib.Tactic

theorem _root_.LeanGolf.compfiles.imo2011_p5 (f : ℤ → ℤ)
    (f_pos : ∀ n, 0 < f n)
    (h : ∀ m n, f (m - n) ∣ f m - f n)
    : ∀ m n, f m ≤ f n → f m ∣ f n := by
  intro m n hmn
  rcases eq_or_lt_of_le hmn with e|e
  · rw [e]
  · let s := f m
    let t := f n
    let a (k : ℕ) := f (m+(k:ℤ)*n)
    have st : s < t := e
    have Z : a 0=s := by simp [a,s]
    have C (k : ℕ) : t ∣ a (k+1)-a k := by
      have e := h (m+((k+1:ℕ):ℤ)*n) (m+(k:ℤ)*n)
      rw [show m+((k+1:ℕ):ℤ)*n-(m+(k:ℤ)*n)=n by push_cast; ring] at e
      exact e
    have D (k : ℕ) : a k ∣ a (k+1)-t := by
      have e := h (m+((k+1:ℕ):ℤ)*n) n
      rw [show m+((k+1:ℕ):ℤ)*n-n=m+(k:ℤ)*n by push_cast; ring] at e
      exact e
    have R (k : ℕ) : t ∣ a k-s := by
      induction k with
      | zero => simp [Z]
      | succ k ih =>
        rw [show a (k+1)-s=(a (k+1)-a k)+(a k-s) by ring]
        exact dvd_add (C k) ih
    have B (x : ℤ) : f x≤f 0 := by
      have d := h x 0
      rw [sub_zero] at d
      have e := dvd_sub (dvd_refl (f x)) d
      rw [show f x-(f x-f 0)=f 0 by ring] at e
      exact Int.le_of_dvd (f_pos 0) e
    have L (k : ℕ) : s≤a k := by
      apply le_of_not_gt
      intro u
      have e : t ∣ s-a k := by simpa only [neg_sub] using dvd_neg.mpr (R k)
      have b := Int.le_of_dvd (sub_pos.mpr u) e
      have c : 0 < a k := f_pos _
      omega
    have G (k : ℕ) (w : s<a k) : a k+t≤a (k+1) := by
      have x := Int.le_of_dvd (sub_pos.mpr w) (R k)
      have d := D k
      have y : t<a (k+1) := by
        apply lt_of_not_ge
        intro u
        have v : a (k+1)=s := by
          apply le_antisymm _ (L (k+1))
          apply le_of_not_gt
          intro q
          have r := Int.le_of_dvd (sub_pos.mpr q) (R (k+1))
          have hs : 0 < s := f_pos m
          omega
        rw [v] at d
        have j : a k ∣ t-s := by simpa only [neg_sub] using dvd_neg.mpr d
        have l := Int.le_of_dvd (sub_pos.mpr st) j
        have hs : 0 < s := f_pos m
        omega
      have j := Int.le_of_dvd (sub_pos.mpr y) d
      omega
    have A : a 1=s := by
      apply le_antisymm _ (L 1)
      apply le_of_not_gt
      intro u
      have W (k : ℕ) : a 1+(k:ℤ)≤a (1+k) := by
        induction k with
        | zero => simp
        | succ k ih =>
          have e := G (1+k) (by omega)
          have ht : 0 < t := f_pos n
          rw [Nat.cast_succ,show 1+(k+1)=1+k+1 by omega]
          omega
      obtain ⟨k,hk⟩ := exists_nat_gt (f 0)
      have q := W k
      have r : a (1+k)≤f 0 := B _
      have hs : 0 < s := f_pos m
      omega
    have d := D 0
    change a 0 ∣ a 1-t at d
    rw [Z,A] at d
    have d' := dvd_sub (dvd_refl s) d
    rwa [show s-(s-t)=t by ring] at d'
