import Mathlib.Tactic

theorem _root_.LeanGolf.compfiles.imo2018_p2 (n : ℕ) :
    n ∈ solution_set ↔ 3 ≤ n ∧ ∃ a : ZMod n → ℝ, P a := by
  change (3 ≤ n ∧ 3∣n) ↔ 3 ≤ n ∧ ∃ a : ZMod n → ℝ, P a
  constructor
  · rintro ⟨hn,h⟩
    let g := ZMod.castHom h (ZMod 3)
    let a (i : ZMod n) : ℝ := if g i=0 then 2 else -1
    refine ⟨hn,a,fun i => ?_⟩
    have A : g (i+1)=g i+1 := by rw [map_add,map_one]
    have B : g (i+2)=g i+2 := by rw [map_add,map_ofNat]
    have C : ∀ j : ZMod 3, j=0∨j=1∨j=2 := by decide
    dsimp [a]
    rw [A,B]
    rcases C (g i) with e|e|e <;> rw [e] <;>
      simp only [zero_add,show (1:ZMod 3)+1=2 by decide,show (1:ZMod 3)+2=0 by decide,
        show (2:ZMod 3)+1=0 by decide,show (2:ZMod 3)+2=1 by decide,
        if_pos rfl,if_neg (show (1:ZMod 3)≠0 by decide),if_neg (show (2:ZMod 3)≠0 by decide)] <;> norm_num
  · rintro ⟨hn,a,H⟩
    refine ⟨hn,?_⟩
    exact letI : NeZero n := ⟨by omega⟩
      by
        classical
        have R (i : ZMod n) : a (i+2)=a i*a (i+1)+1 := (H i).symm
        have E (i : ZMod n) : i+1+1=i+2 := by ring
        have F (i : ZMod n) : i+2+1=i+3 := by ring
        have S (i : ZMod n) : a (i+3)=a (i+1)*a (i+2)+1 := by
          have e := R (i+1)
          rwa [E,show i+1+2=i+3 by ring] at e
        have N (i : ZMod n) : ¬(0 < a i ∧ 0 < a (i+1)) := by
          rintro ⟨p,q⟩
          let U := Finset.univ.filter (fun j => 1 ≤ a j ∧ 1 ≤ a (j+1))
          have a₂ : 1 ≤ a (i+2) := by linarith only [R i,mul_pos p q]
          have a₃ : 1 ≤ a (i+3) := by
            linarith only [S i,mul_nonneg q.le (show 0 ≤ a (i+2) by linarith)]
          have z : i+2∈U := Finset.mem_filter.mpr ⟨Finset.mem_univ _,a₂,by rwa [F]⟩
          obtain ⟨j,hj,hmax⟩ := Finset.exists_max_image U a ⟨i+2,z⟩
          obtain ⟨j₀,j₁⟩ := (Finset.mem_filter.mp hj).2
          have J : a j < a (j+2) := by
            nlinarith only [R j,mul_nonneg (show 0 ≤ a j by linarith) (sub_nonneg.mpr j₁)]
          have K : 1 ≤ a (j+3) := by
            linarith only [S j,mul_nonneg (show 0 ≤ a (j+1) by linarith) (show 0 ≤ a (j+2) by linarith)]
          have w : j+2∈U := Finset.mem_filter.mpr ⟨Finset.mem_univ _,j₀.trans J.le,by rwa [F]⟩
          exact J.not_ge (hmax _ w)
        have X : ∃ i : ZMod n, 1 ≤ a i := by
          by_contra h
          have L (i : ZMod n) : a i<1 := lt_of_not_ge (fun e => h ⟨i,e⟩)
          let U := Finset.univ.filter (fun j => a j≤0)
          have V : U.Nonempty := by
            rcases le_total (a 0) 0 with e|e
            · exact ⟨0,Finset.mem_filter.mpr ⟨Finset.mem_univ _,e⟩⟩
            · rcases eq_or_lt_of_le e with e|e
              · exact ⟨0,Finset.mem_filter.mpr ⟨Finset.mem_univ _,e.ge⟩⟩
              · exact ⟨1,Finset.mem_filter.mpr ⟨Finset.mem_univ _,le_of_not_gt (fun p => N 0 ⟨e,by simpa using p⟩)⟩⟩
          obtain ⟨j,hj,hmax⟩ := Finset.exists_max_image U a V
          have j₀ := (Finset.mem_filter.mp hj).2
          have j₁ : 0 < a (j+1) := by
            apply lt_of_not_ge
            intro e
            linarith only [R j,L (j+2),mul_nonneg_of_nonpos_of_nonpos j₀ e]
          have j₂ : a (j+2)≤0 := le_of_not_gt (fun e => N (j+1) ⟨j₁,by rwa [E]⟩)
          have J : a j < a (j+2) := by
            nlinarith only [R j,mul_nonneg (neg_nonneg.mpr j₀) (sub_nonneg.mpr (L (j+1)).le)]
          exact J.not_ge (hmax _ (Finset.mem_filter.mpr ⟨Finset.mem_univ _,j₂⟩))
        have B (i : ZMod n) (p : 1 ≤ a i) : a (i+1)≤0 ∧ a (i+2)≤0 ∧ 1 ≤ a (i+3) := by
          have q : a (i+1)≤0 := le_of_not_gt (fun e => N i ⟨by linarith,e⟩)
          have r : a (i+2)≤0 := by
            apply le_of_not_gt
            intro e
            have L : -1 < a (i+1) := by
              nlinarith only [R i,e,mul_nonneg (sub_nonneg.mpr p) (neg_nonneg.mpr q)]
            have M : a (i+2)≤1 := by
              linarith only [R i,mul_nonpos_of_nonneg_of_nonpos (show 0 ≤ a i by linarith) q]
            have k : 0 < a (i+3) := by
              nlinarith only [S i,L,mul_nonneg (neg_nonneg.mpr q) (sub_nonneg.mpr M)]
            exact N (i+2) ⟨e,by rwa [F]⟩
          exact ⟨q,r,by linarith only [S i,mul_nonneg_of_nonpos_of_nonpos q r]⟩
        obtain ⟨i,hi⟩ := X
        have J (k : ℕ) : 1 ≤ a (i+((3*k:ℕ):ZMod n)) := by
          induction k with
          | zero => simpa using hi
          | succ k ih => simpa [Nat.mul_succ,Nat.cast_add,add_assoc] using (B _ ih).2.2
        let j := i+((3*(n/3):ℕ):ZMod n)
        have K := B j (J (n/3))
        rw [Nat.dvd_iff_mod_eq_zero]
        rcases (show n%3=0∨n%3=1∨n%3=2 by omega) with e|e|e
        · exact e
        · have p : 3*(n/3)+1=n := by omega
          have q : j+1=i := by
            dsimp [j]
            rw [add_assoc,← Nat.cast_one,← Nat.cast_add,p,ZMod.natCast_self,add_zero]
          rw [q] at K
          linarith only [hi,K.1]
        · have p : 3*(n/3)+2=n := by omega
          have q : j+2=i := by
            dsimp [j]
            change i+((3*(n/3):ℕ):ZMod n)+((2:ℕ):ZMod n)=i
            rw [add_assoc,← Nat.cast_add,p,ZMod.natCast_self,add_zero]
          rw [q] at K
          linarith only [hi,K.2.1]
