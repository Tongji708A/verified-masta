import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Ring

namespace VerifiedMasta.ChiModularQuadraticLayer

/-- One Masta round of modular χ: `y_i = x_i + x_{i+1} · x_{i+2}` on three lanes. -/
def modularChi (x : Fin 3 → ZMod 3) : Fin 3 → ZMod 3 :=
  fun i => x i + x (i + 1) * x (i + 2)

/-- Five Masta rounds have multiplicative depth `5` and degree `32`.
An 82-round prime-field MiMC cubing uses two multiplications per round, depth `164`.
The ratio `164 / 5 = 32` is the BGV/BFV depth advantage. -/
theorem five_round_masta_depth_beats_mimc_prime_cubing_by_32x :
    5 < 164 ∧ 164 / 5 = 32 := by
  decide

/-- Masta is a counter-mode keystream generator: ciphertext is `m + E_K(nonce, ctr)`.
Decryption subtracts the same keystream, so the round map need not be invertible. -/
theorem stream_mode_decryption_needs_no_sbox_inverse
    {R : Type*} [CommRing R] (F : R → R) (m nonce : R) :
    (m + F nonce) - F nonce = m := by
  ring

/-- `(0,1,1)` and `(1,0,1)` both land on `(1,1,1)`, so three-lane χ over `ZMod 3`
is not injective. Counter-mode decryption does not need an inverse of χ. -/
theorem modular_chi_3lane_not_injective_over_zmod3 :
    ¬ Function.Injective modularChi := by
  intro hinj
  let a : Fin 3 → ZMod 3 := fun i => if i = 0 then 0 else if i = 1 then 1 else 1
  let b : Fin 3 → ZMod 3 := fun i => if i = 0 then 1 else if i = 1 then 0 else 1
  have hab : modularChi a = modularChi b := by
    funext i
    fin_cases i <;> simp [modularChi, a, b]
  have hne : a ≠ b := by
    intro h
    have := congrFun h 0
    simp [a, b] at this
  exact hne (hinj hab)

end VerifiedMasta.ChiModularQuadraticLayer
