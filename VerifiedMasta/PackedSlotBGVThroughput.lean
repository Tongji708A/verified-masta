import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Ring

namespace VerifiedMasta.PackedSlotBGVThroughput

/-- Additive slot transciphering over `ZMod p`: ciphertext is `m + z` and subtracting
the same mask recovers the plaintext exactly. -/
theorem zmod_p_additive_transciphering_exact_recovery (p : ℕ) (m z : ZMod p) :
    (m + z) - z = m := by
  ring

/-- A 64-word block of 16-bit prime-field slots carries `1024` plaintext bits.
Sixty-four `GF(2)` Rasta slots carry `64` bits, so the ratio is `16`. -/
theorem sixty_four_word_16bit_prime_block_packs_16x_more_bits_than_64_gf2_slots :
    64 * 16 = 1024 ∧ (64 * 16) / (64 * 1) = 16 := by
  decide

/-- The same 64 SIMD lanes hold sixteen times as many plaintext bits when each
lane stores a 16-bit prime-field word instead of one `GF(2)` bit. -/
lemma sixteen_bit_prime_slots_hold_sixteen_times_gf2_bits :
    64 * 16 = 16 * (64 * 1) := by
  decide

end VerifiedMasta.PackedSlotBGVThroughput
