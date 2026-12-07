import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Ring

namespace VerifiedMasta.MastaSoundnessExtractor

/-- Multiplication in `𝔽₅[X]/(X^2 - 1)`, with `X^2` reduced to `1`.
Coefficients are pairs `(constant, coefficient of X)`. -/
def mulXSqMinusOne (a x : Nat × Nat) : Nat × Nat :=
  ((a.1 * x.1 + a.2 * x.2) % 5, (a.1 * x.2 + a.2 * x.1) % 5)

/-- `X^2 - 1 = (X - 1)(X + 1)` is reducible over `𝔽₅`, so multiplication by the
nonzero zero-divisor `1 - X = 1 + 4X` collapses distinct inputs to zero. -/
theorem reducible_x_sq_minus_one_creates_nonzero_singular_multiplier :
    let a : Nat × Nat := (1, 4)
    let x : Nat × Nat := (0, 0)
    let y : Nat × Nat := (1, 1)
    a ≠ (0, 0) ∧ x ≠ y ∧ mulXSqMinusOne a x = (0, 0) ∧
      mulXSqMinusOne a y = (0, 0) ∧
      mulXSqMinusOne a y = ((1 * 1 + 4 * 1) % 5, (1 * 1 + 4 * 1) % 5) := by
  decide

/-- `1 + X` is a nonzero kernel vector of multiplication by `1 - X = 1 + 4X`. -/
lemma one_plus_x_lies_in_kernel_of_one_minus_x :
    mulXSqMinusOne (1, 4) (1, 1) = (0, 0) ∧ (1, 4) ≠ (0, 0) ∧ (1, 1) ≠ (0, 0) := by
  decide

/-- Reusing the same nonce counter `z` cancels it, leaking the exact plaintext difference. -/
theorem nonce_counter_reuse_leaks_exact_modular_plaintext_difference
    {p : ℕ} (m1 m2 z : ZMod p) : (m1 + z) - (m2 + z) = m1 - m2 := by
  ring

end VerifiedMasta.MastaSoundnessExtractor
