import Mathlib.Analysis.MeanInequalities

theorem LeanGolf.compfiles.imo2020_p2 (a b c d : ℝ) (hd0 : 0 < d) (hdc : d ≤ c) (hcb : c ≤ b) (hba : b ≤ a)
    (h1 : a + b + c + d = 1) : (a + 2 * b + 3 * c + 4 * d) * a ^ a * b ^ b * c ^ c * d ^ d < 1 := by
  have hd := hd0.le
  have hc := hd.trans hdc
  have hb := hc.trans hcb
  have ha := hb.trans hba
  have G := Real.geom_mean_le_arith_mean4_weighted ha hb hc hd ha hb hc hd h1
  let x := a-b
  let y := b-c
  let z := c-d
  let w := d
  have hx : 0 ≤ x := sub_nonneg.mpr hba
  have hy : 0 ≤ y := sub_nonneg.mpr hcb
  have hz : 0 ≤ z := sub_nonneg.mpr hdc
  have hw : 0 < w := hd0
  let P := x^2*(y+z)+x*(4*y^2+14*y*z+18*w*y+12*z^2+34*w*z+24*w^2)
    +y*(2*y^2+12*y*z+16*w*y+21*z^2+62*w*z+44*w^2)
    +z*(9*z^2+42*w*z+60*w^2)+24*w^3
  have Q : 0 < P := by dsimp only [P]; positivity
  have E : (a+b+c+d)^3-(a+2*b+3*c+4*d)*(a^2+b^2+c^2+d^2)=P := by
    dsimp [P,x,y,z,w]
    ring
  rw [h1,one_pow] at E
  have H := mul_le_mul_of_nonneg_left G (show 0 ≤ a+2*b+3*c+4*d by positivity)
  nlinarith only [Q,E,H]
