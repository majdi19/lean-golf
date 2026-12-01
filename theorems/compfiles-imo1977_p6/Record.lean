import Mathlib.Data.PNat.Basic

theorem _root_.LeanGolf.compfiles.imo1977_p6 (f : ℕ+ → ℕ+) (h : ∀ n, f (f n) < f (n + 1)) : ∀ n, f n = n := by
  let g (n : ℕ) := (f ⟨n+1,by omega⟩).val-1
  have E (n : ℕ) : (f ⟨n+1,by omega⟩).val=g n+1 := by
    have p : 1 ≤ (f ⟨n+1,by omega⟩).val := (f ⟨n+1,by omega⟩).2
    exact (Nat.sub_add_cancel p).symm
  have F (n : ℕ) : (⟨g n+1,by omega⟩:ℕ+)=f ⟨n+1,by omega⟩ := Subtype.ext (E n).symm
  have H (n : ℕ) : g (g n) < g (n+1) := by
    have e := h ⟨n+1,by omega⟩
    change (f (f ⟨n+1,by omega⟩)).val < (f ⟨n+1+1,by omega⟩).val at e
    rw [← F n,E,E] at e
    omega
  have B (k : ℕ) : ∀ n ≥ k,k ≤ g n := by
    induction k with
    | zero => intro n hn; omega
    | succ k ih =>
      intro n hn
      have a := ih (n-1) (by omega)
      have b := ih (g (n-1)) a
      have e := H (n-1)
      rw [show n-1+1=n by omega] at e
      omega
  have M : Monotone g := monotone_nat_of_le_succ fun n =>
    (B (g n) _ le_rfl).trans (H n).le
  have N (n : ℕ) : g n=n := by
    apply le_antisymm _ (B n _ le_rfl)
    apply le_of_not_gt
    intro e
    exact (H n).not_ge (M (show n+1 ≤ g n by omega))
  intro n
  have a := E (n.val-1)
  have z : n.val-1+1=n.val := Nat.sub_add_cancel (show 1 ≤ n.val from n.2)
  have b : (⟨n.val-1+1,by omega⟩:ℕ+)=n := Subtype.ext z
  rw [b,N,z] at a
  exact Subtype.ext a
