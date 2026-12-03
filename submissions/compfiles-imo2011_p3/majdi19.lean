import Mathlib
import Mathlib.Tactic.Linarith

theorem _root_.LeanGolf.compfiles.imo2011_p3 (f : ℝ → ℝ) (hf : ∀ x y, f (x + y) ≤ y * f x + f (f x)) :
    ∀ x ≤ 0, f x = 0 := by
  let T := min (f 0-1) (f 0-f (f 0)-1)
  have N (t : ℝ) (ht : t≤T) : 0≤f t := by
    have A : t≤f 0-1 := ht.trans (min_le_left _ _)
    have B : t≤f 0-f (f 0)-1 := ht.trans (min_le_right _ _)
    apply le_of_not_gt
    intro e
    have C := hf t (f t-t)
    rw [show t+(f t-t)=f t by ring] at C
    have D : f t≤t := by
      apply le_of_not_gt
      intro p
      nlinarith only [C,mul_neg_of_pos_of_neg (sub_pos.mpr p) e]
    have E := hf t (-t)
    have F := hf 0 (f t)
    simp only [add_neg_cancel,zero_add] at E F
    nlinarith only [E,F,D,B,mul_nonneg (show 0≤f 0-t-1 by linarith) (neg_nonneg.mpr e.le)]
  have P (x : ℝ) : f x≤0 := by
    apply le_of_not_gt
    intro e
    let U := x+(-f (f x)-1)/f x
    let t := min T U
    have A := N t (min_le_left _ _)
    have B : t≤U := min_le_right _ _
    have B' : t-x≤(-f (f x)-1)/f x := by linarith only [B, show U=x+(-f (f x)-1)/f x from rfl]
    have D := hf x (t-x)
    rw [show x+(t-x)=t by ring] at D
    linarith only [A,D,(le_div_iff₀ e).mp B']
  have z : f T=0 := le_antisymm (P T) (N T le_rfl)
  have A := hf T 0
  simp [z] at A
  have Z : f 0=0 := le_antisymm (P 0) A
  intro x hx
  apply le_antisymm (P x)
  apply le_of_not_gt
  intro e
  have p : x<0 := lt_of_le_of_ne hx (fun h => e.ne (h ▸ Z))
  have E := hf x (-x)
  rw [add_neg_cancel,Z] at E
  exact (not_lt_of_ge E) (by linarith only [P (f x),mul_neg_of_pos_of_neg (neg_pos.mpr p) e])
