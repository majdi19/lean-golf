import Mathlib.Data.Set.Card

noncomputable section

namespace Imo1966P1

variable {U : Type*} [DecidableEq U]

abbrev solution : ℕ := 6

theorem _root_.LeanGolf.compfiles.imo1966_p1 (A B C : Finset U)
    (h1 : (A ∪ B ∪ C).card = 25)
    (h2 : (B \ A).card = 2 * (C \ A).card)
    (h3 : ((A \ B) \ C).card = 1 + (A ∩ (B ∪ C)).card)
    (h4 : ((A \ B) \ C).card = ((B \ A) \ C).card + ((C \ A) \ B).card) :
    ((B \ A) \ C).card = solution := by
  have dif (X Y Z : Finset U) : (X \ (Y ∪ Z)) = (X \ Y) \ Z := by
    ext x
    simp only [Finset.mem_sdiff, Finset.mem_union]
    tauto
  have inter : (B \ A) ∩ C = (C \ A) ∩ B := by
    ext x
    simp only [Finset.mem_inter, Finset.mem_sdiff]
    tauto
  have unionCard (X Y : Finset U) : (X ∪ Y).card = X.card + (Y \ X).card := by
    have L := Finset.card_union_add_card_inter X Y
    have R := Finset.card_sdiff_add_card_inter Y X
    rw [Finset.inter_comm Y X] at R
    omega
  have T := Finset.card_sdiff_add_card_inter A (B ∪ C)
  rw [dif] at T
  have N := Finset.card_sdiff_add_card_inter B A
  have L := Finset.card_sdiff_add_card_inter (B \ A) C
  have R := Finset.card_sdiff_add_card_inter (C \ A) B
  rw [inter] at L
  rw [unionCard (A ∪ B) C, unionCard A B, dif] at h1
  change ((B \ A) \ C).card = 6
  omega
