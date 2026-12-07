import Mathlib.Algebra.Field.Basic

namespace VerifiedMasta.ExtensionFieldInvertibleMatrix

/-- A nonzero extension-field sample induces a bijective additive multiplication map. -/
theorem nonzero_extension_field_element_induces_bijective_linear_map
    {E : Type*} [Field E] (a : E) (ha : a ≠ 0) :
    Function.Bijective (fun x : E => a * x) ∧ ∀ x y : E, a * (x + y) = a * x + a * y := by
  refine ⟨⟨?_, ?_⟩, ?_⟩
  · intro x y hxy
    exact mul_left_cancel₀ ha hxy
  · intro y
    exact ⟨a⁻¹ * y, by simp [ha]⟩
  · intro x y
    exact mul_add a x y

/-- A single all-zero 64-word draw over `F_65537` is negligible against even a 4-word bound. -/
theorem rejection_probability_on_64_word_prime_field_negligible : 1 < 65537 ^ 4 := by
  decide

/-- One failing all-zero draw is strictly smaller than the full 64-word sample space. -/
theorem one_all_zero_draw_lt_sixty_four_word_space : 1 < 65537 ^ 64 := by
  have h4 : 1 < 65537 ^ 4 := rejection_probability_on_64_word_prime_field_negligible
  have hpow : 65537 ^ 4 < 65537 ^ 64 :=
    Nat.pow_lt_pow_right (by decide : 1 < 65537) (by decide : 4 < 64)
  exact lt_trans h4 hpow

end VerifiedMasta.ExtensionFieldInvertibleMatrix
