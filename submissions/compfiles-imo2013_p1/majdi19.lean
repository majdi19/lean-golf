import Mathlib.Data.PNat.Basic
import Mathlib.Algebra.BigOperators.Pi
import Mathlib.Tactic

theorem _root_.LeanGolf.compfiles.imo2013_p1 (n : ℕ+) (k : ℕ) :
    ∃ m : ℕ → ℕ+,
      (1 : ℚ) + (2 ^ k - 1) / n = ∏ i ∈ Finset.range k, (1 + 1 / (m i : ℚ)) := by
  induction k generalizing n with
  | zero => exact ⟨fun _ => 1,by simp⟩
  | succ k ih =>
    have J (m : ℕ → ℕ+) (t : ℕ+) :
        (∏ i ∈ Finset.range (k+1), (1+(1:ℚ)/((if i=k then t else m i : ℕ+) : ℚ))) =
        (∏ i ∈ Finset.range k,(1+1/(m i:ℚ)))*(1+1/(t:ℚ)) := by
      have E : (∏ i ∈ Finset.range k,(1+(1:ℚ)/((if i=k then t else m i : ℕ+) : ℚ))) =
          ∏ i ∈ Finset.range k,(1+1/(m i:ℚ)) := by
        apply Finset.prod_congr rfl
        intro i hi
        simp [ne_of_lt (Finset.mem_range.mp hi)]
      rw [Finset.prod_range_succ,E,if_pos rfl]
    have hp : 0 < n.val := n.2
    have P : 0 < (n:ℚ) := by exact_mod_cast hp
    rcases (show n.val%2=0∨n.val%2=1 by omega) with even|odd
    · let u : ℕ+ := ⟨n.val/2,by omega⟩
      let t : ℕ+ := ⟨n.val+2*2^k-2,by have := pow_pos (by decide : 0<(2:ℕ)) k; omega⟩
      obtain ⟨m,H⟩ := ih u
      refine ⟨fun i => if i=k then t else m i,?_⟩
      rw [J,← H,pow_succ]
      have U : (n:ℚ)=2*(u:ℚ) := by
        change (n.val:ℚ)=2*((n.val/2:ℕ):ℚ)
        exact_mod_cast (show n.val=2*(n.val/2) by omega)
      have T : (t:ℚ)=(n:ℚ)+2*(2:ℚ)^k-2 := by
        change ((n.val+2*2^k-2:ℕ):ℚ)=(n.val:ℚ)+2*(2:ℚ)^k-2
        rw [Nat.cast_sub (by omega)]
        push_cast
        ring
      have Q : 0<(u:ℚ) := by exact_mod_cast u.2
      have R : 0<(t:ℚ) := by exact_mod_cast t.2
      field_simp [P.ne',Q.ne',R.ne']
      rw [T,U]
      ring
    · let u : ℕ+ := ⟨n.val/2+1,by omega⟩
      obtain ⟨m,H⟩ := ih u
      refine ⟨fun i => if i=k then n else m i,?_⟩
      rw [J,← H,pow_succ]
      have U : (n:ℚ)+1=2*(u:ℚ) := by
        change (n.val:ℚ)+1=2*((n.val/2+1:ℕ):ℚ)
        exact_mod_cast (show n.val+1=2*(n.val/2+1) by omega)
      have Q : 0<(u:ℚ) := by exact_mod_cast u.2
      field_simp [P.ne',Q.ne']
      nlinarith only [U,congrArg (fun x : ℚ => x*(2:ℚ)^k) U]
