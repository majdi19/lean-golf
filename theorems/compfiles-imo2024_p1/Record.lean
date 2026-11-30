import Mathlib.Algebra.Order.BigOperators.Group.LocallyFinite
import Mathlib.Tactic

theorem _root_.LeanGolf.compfiles.imo2024_p1 (α : ℝ) :
  α ∈ solutionSet ↔
  ∀ n : ℕ, 0 < n → (n : ℤ) ∣ ∑ i ∈ Finset.Icc 1 n, ⌊i * α⌋ := by
  have S (n : ℕ) : (∑ i ∈ Finset.Icc 1 n,(2*(i:ℤ)))=(n:ℤ)*((n:ℤ)+1) := by
    induction n with
    | zero => decide
    | succ n ih =>
      rw [Finset.sum_Icc_succ_top (by omega),ih,Nat.cast_succ]
      ring
  have D (n : ℕ) : (∑ i ∈ Finset.Icc 1 n,(2*(i:ℤ)-1))=(n:ℤ)^2 := by
    induction n with
    | zero => decide
    | succ n ih =>
      rw [Finset.sum_Icc_succ_top (by omega),ih,Nat.cast_succ]
      ring
  have A (z : ℝ) (m : ℤ) (i : ℕ) :
      ⌊(i:ℝ)*(z+2*m)⌋=⌊(i:ℝ)*z⌋+(2*(i:ℤ))*m := by
    rw [show (i:ℝ)*(z+2*m)=(i:ℝ)*z+(((2*(i:ℤ))*m:ℤ):ℝ) by push_cast; ring,
      Int.floor_add_intCast]
  have T (z : ℝ) (m : ℤ) (n : ℕ) :
      (∑ i ∈ Finset.Icc 1 n,⌊(i:ℝ)*(z+2*m)⌋)=
      (∑ i ∈ Finset.Icc 1 n,⌊(i:ℝ)*z⌋)+(n:ℤ)*((n:ℤ)+1)*m := by
    simp_rw [A,Finset.sum_add_distrib,← Finset.sum_mul,S]
  constructor
  · rintro ⟨m,rfl⟩ n hn
    have e := T 0 m n
    simp only [zero_add,mul_zero,Int.floor_zero,Finset.sum_const_zero] at e
    rw [e]
    exact ⟨((n:ℤ)+1)*m,by ring⟩
  · intro H
    let m := ⌊α/2⌋
    let z := α-2*m
    have P : 0 ≤ z := by dsimp [z,m]; linarith only [Int.floor_le (α/2)]
    have Q : z < 2 := by dsimp [z,m]; linarith only [Int.lt_floor_add_one (α/2)]
    have U : α=z+2*m := by dsimp [z]; ring
    have H' (n : ℕ) (hn : 0 < n) : (n:ℤ) ∣ ∑ i ∈ Finset.Icc 1 n,⌊(i:ℝ)*z⌋ := by
      obtain ⟨q,e⟩ := H n hn
      rw [U,T] at e
      exact ⟨q-((n:ℤ)+1)*m,by nlinarith only [e]⟩
    have Z : z=0 := by
      apply le_antisymm _ P
      apply le_of_not_gt
      intro p
      rcases lt_or_ge z 1 with h|h
      · have E : ∃ n : ℕ, 1≤(n:ℝ)*z := by
          obtain ⟨n,hn⟩ := exists_nat_gt (1/z)
          exact ⟨n,((div_lt_iff₀ p).mp hn).le⟩
        let n := Nat.find E
        have N : 1≤(n:ℝ)*z := Nat.find_spec E
        have G (i : ℕ) (h : i<n) : (i:ℝ)*z<1 := lt_of_not_ge (Nat.find_min E h)
        have n1 : 1 < n := by
          apply lt_of_not_ge
          intro t
          have t' : (n:ℝ)≤1 := by exact_mod_cast t
          nlinarith only [N,h,mul_nonneg p.le (sub_nonneg.mpr t')]
        have v : n-1+1=n := Nat.sub_add_cancel n1.le
        have W : (n:ℝ)*z<2 := by
          have e := G (n-1) (by omega)
          rw [Nat.cast_sub n1.le,Nat.cast_one] at e
          nlinarith only [e,h]
        have f : ⌊(n:ℝ)*z⌋=1 := Int.floor_eq_iff.mpr (by norm_num; exact ⟨N,W⟩)
        have g : (∑ i ∈ Finset.Icc 1 (n-1),⌊(i:ℝ)*z⌋)=0 := by
          apply Finset.sum_eq_zero
          intro i hi
          have e := (Finset.mem_Icc.mp hi).2
          apply Int.floor_eq_iff.mpr
          norm_num
          exact ⟨by positivity,G i (by omega)⟩
        have Y := Finset.sum_Icc_succ_top (a:=1) (b:=n-1) (by omega) (fun i => ⌊(i:ℝ)*z⌋)
        rw [v,g,zero_add,f] at Y
        have d := H' n (by omega)
        rw [Y] at d
        have w := Int.le_of_dvd (by decide : (0:ℤ)<1) d
        omega
      · let d := 2-z
        have dp : 0<d := by dsimp [d]; linarith
        have dq : d≤1 := by dsimp [d]; linarith
        have E : ∃ n : ℕ, 1<(n:ℝ)*d := by
          obtain ⟨n,hn⟩ := exists_nat_gt (1/d)
          exact ⟨n,(div_lt_iff₀ dp).mp hn⟩
        let n := Nat.find E
        have N : 1<(n:ℝ)*d := Nat.find_spec E
        have G (i : ℕ) (h : i<n) : (i:ℝ)*d≤1 := le_of_not_gt (Nat.find_min E h)
        have n1 : 1<n := by
          apply lt_of_not_ge
          intro t
          have t' : (n:ℝ)≤1 := by exact_mod_cast t
          nlinarith only [N,dq,mul_nonneg dp.le (sub_nonneg.mpr t')]
        have v : n-1+1=n := Nat.sub_add_cancel n1.le
        have W : (n:ℝ)*d≤2 := by
          have e := G (n-1) (by omega)
          rw [Nat.cast_sub n1.le,Nat.cast_one] at e
          nlinarith only [e,dq]
        have C (i : ℕ) : (i:ℝ)*z+(i:ℝ)*d=2*i := by dsimp [d]; ring
        have f : ⌊(n:ℝ)*z⌋=2*(n:ℤ)-2 := by
          apply Int.floor_eq_iff.mpr
          push_cast
          constructor <;> linarith only [C n,N,W]
        have g : (∑ i ∈ Finset.Icc 1 (n-1),⌊(i:ℝ)*z⌋)=
            ∑ i ∈ Finset.Icc 1 (n-1),(2*(i:ℤ)-1) := by
          apply Finset.sum_congr rfl
          intro i hi
          have ⟨l,r⟩ := Finset.mem_Icc.mp hi
          have pos : (0:ℝ) < (i:ℝ) := by exact_mod_cast (show 0 < i by omega)
          apply Int.floor_eq_iff.mpr
          push_cast
          constructor <;> linarith only [C i,G i (by omega),mul_pos pos dp]
        have Y := Finset.sum_Icc_succ_top (a:=1) (b:=n-1) (by omega) (fun i => ⌊(i:ℝ)*z⌋)
        have X := Finset.sum_Icc_succ_top (a:=1) (b:=n-1) (by omega) (fun i => 2*(i:ℤ)-1)
        rw [v,g,f] at Y
        rw [v,D n] at X
        have w : (∑ i ∈ Finset.Icc 1 n,⌊(i:ℝ)*z⌋)=(n:ℤ)^2-1 := by linarith only [Y,X]
        have e := H' n (by omega)
        rw [w] at e
        have d' : (n:ℤ) ∣ (n:ℤ)^2 := ⟨n,by ring⟩
        have f' := dvd_sub d' e
        rw [show (n:ℤ)^2-((n:ℤ)^2-1)=1 by ring] at f'
        have u := Int.le_of_dvd (by decide : (0:ℤ)<1) f'
        omega
    exact ⟨m,by rw [U,Z,zero_add]⟩
