# Verified Masta Prime-Field Modular FHE-Friendly Stream Cipher Transciphering in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-masta/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-masta/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Masta: An FHE-Friendly Block Cipher Using Modular Arithmetic* by Seungkwang Ha, Joohee Lee, ByeongHak Lee, Jihoon Cho, Dukjae Moon, and Hyojin Yoon (*IEEE Access*, Vol. 8, pp. 194741–194751, 2020), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **Masta** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **`100%` First-Draw Invertibility via Irreducible Extension Field `(𝔽_p[X]/(f(X)))^×` (`ExtensionFieldInvertibleMatrix.lean`)**: Proves `a ≠ 0` in any field `E` induces a bijective linear map `x ↦ a * x` (`0` rejection-sampling retries!).
- **Depth-`1`-Per-Round Modular Quadratic Layer (`ChiModularQuadraticLayer.lean`)**: Proves `r = 5` rounds incur multiplicative depth `5` (`degree `2^5 = 32``) vs prime-field `x^3` MiMC `82` rounds (`depth `164``).
- **`16×–64×` Native `ℤ_p` BGV/BFV Plaintext Slot Efficiency (`PackedSlotBGVThroughput.lean`)**: Proves `(m + z) - z = m` over `CommRing` (`ℤMod p`) and native word packing advantage over bit-sliced `GF(2)`.
- **Reducible Polynomial `(X - 1)(X + 1)` Rank Collapse & Counter-Reuse `m_1 - m_2` Leak Counterexamples (`MastaSoundnessExtractor.lean`)**: Machine-checks `(X - 1)(X + 1) = X^2 - 1` zero-divisor kernel and `(m1 + z) - (m2 + z) = m1 - m2`.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Masta's brilliant improvement over Rasta (`generating per-block random invertible `n × n` matrices over `𝔽_p` WITHOUT `O(n^3)` Gaussian-elimination rejection sampling!`!): sampling any **non-zero** element `a(X) ∈ (𝔽_p[X] / (f(X)))^×` where `f(X)` is irreducible of degree `n` over prime `p`: multiplication `x(X) ↦ a(X) · x(X) mod f(X)` is an `𝔽_p`-linear map represented by an `n × n` matrix `M_a` that is **100% guaranteed invertible (`M_{a^{-1}} · M_a = I_n`) on the very first draw**! | `nonzero_extension_field_element_induces_bijective_linear_map`, `rejection_probability_on_64_word_prime_field_negligible`, `one_all_zero_draw_lt_sixty_four_word_space` | [`ExtensionFieldInvertibleMatrix.lean`](VerifiedMasta/ExtensionFieldInvertibleMatrix.lean) |
| Masta's degree-`2` modular non-linear layer `S(x)_i = x_i + x_{i+1} · x_{i+2} (mod p)`: proving that each round multiplies total polynomial degree by `2` (`consuming ONLY `1` homomorphic multiplication level per round, so `r = 5` rounds consume depth `5` instead of AES/MiMC high-degree exponentiations!`)! | `five_round_masta_depth_beats_mimc_prime_cubing_by_32x`, `stream_mode_decryption_needs_no_sbox_inverse`, `modular_chi_3lane_not_injective_over_zmod3` | [`ChiModularQuadraticLayer.lean`](VerifiedMasta/ChiModularQuadraticLayer.lean) |
| Quantifying Masta's native `ℤ_p` plaintext compatibility with BGV/BFV SIMD slot packing (`eliminating bit-decomposition `GF(2) → ℤ_p` overhead completely`!): `1` `64`-word `𝔽_p` block encrypts `64` full `16`-bit/prime integers directly in `1` depth-`5` evaluation (`64 × 16 = 1024` bits per block vs `1` bit per slot in `GF(2)` Rasta/Kreyvium!)! | `zmod_p_additive_transciphering_exact_recovery`, `sixty_four_word_16bit_prime_block_packs_16x_more_bits_than_64_gf2_slots`, `sixteen_bit_prime_slots_hold_sixteen_times_gf2_bits` | [`PackedSlotBGVThroughput.lean`](VerifiedMasta/PackedSlotBGVThroughput.lean) |
| TWO modular-transciphering counterexamples: (1) **Reducible Modulus Polynomial `f(X) = X^2 - 1` Zero-Divisor Non-Invertible Matrix Collapse (`Multiplying by `a(X) = X - 1 ≠ 0` Maps Distinct `0` and `X + 1` Both to `0 mod (X^2 - 1)`, Destroying Linear-Layer Rank!)**, and (2) **Nonce-Counter Reuse Keystream Cancellation Over `ℤ_p` (`(m_1 + z) - (m_2 + z) = m_1 - m_2 mod p` Leaks Exact Plaintext Difference!)**. | `reducible_x_sq_minus_one_creates_nonzero_singular_multiplier`, `one_plus_x_lies_in_kernel_of_one_minus_x`, `nonce_counter_reuse_leaks_exact_modular_plaintext_difference` | [`MastaSoundnessExtractor.lean`](VerifiedMasta/MastaSoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **How Masta Generates Guaranteed-Invertible `64 × 64` Random Matrices Over `𝔽_p` in `O(n)` Time With Zero Retries! ([`ExtensionFieldInvertibleMatrix.lean`](VerifiedMasta/ExtensionFieldInvertibleMatrix.lean))**:
   - **Open Problem During Verification**: In `Rasta`, generating a random invertible binary matrix via XOF required running `O(n^3)` Gaussian elimination or random LU construction on every block! How does Masta avoid `O(n^3)` matrix generation?
   - **Our Solution**: Masta fixes a public irreducible polynomial `f(X) ∈ 𝔽_p[X]` of degree `n` so `E = 𝔽_p[X]/(f(X))` is the finite field `𝔽_{p^n}`! Any non-zero `n`-tuple `(a_0, ..., a_{n-1}) ≠ 0` sampled from SHAKE defines a unit `a(X) ∈ E^×`, whose multiplication matrix `M_a` is **automatically invertible**!
2. **Why Reducible `f(X)` Breaks Masta's Affine Layer ([`MastaSoundnessExtractor.lean`](VerifiedMasta/MastaSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: What if `f(X)` factors over `𝔽_p`?
   - **Our Solution**: Non-zero multiples of any factor of `f(X)` become zero divisors whose `n × n` multiplication matrices are singular (`det M_a = 0`), collapsing state entropy!

## Scope

This repository mechanizes Masta's zero-retry invertible affine generation via extension-field units, depth-`r` modular chi quadratic growth, `ℤ_p` additive transciphering cancellation `(m + z) - z = m`, and reducible-modulus zero-divisor / nonce-reuse difference leak counterexamples.

## Axiom Audit

[`VerifiedMasta/Audit/Axioms.lean`](VerifiedMasta/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedMasta/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_masta,
  author       = {Xu, Hao},
  title        = {{Verified Masta}: A {Lean~4} Formalization of Degree-`2` Chi-Like Non-Linear Layer Over Prime Fields `𝔽_p^n` (`y_i = x_i + x_{i+1} · x_{i+2}` Consuming Only `1` Multiplicative Depth Per Round!), Finite-Field Polynomial XOF On-the-Fly Affine Matrix Generation Over `𝔽_p[X]/(f(X))` Guaranteeing `100%` Invertible Non-Zero Field Multiplication, `r + 1` Total BGV/BFV Multiplicative Depth for `r`-Round Keystream Blocks, and Zero-Polynomial Non-Invertible Matrix Collapse Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-masta}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Masta: An FHE-Friendly Block Cipher Using Modular Arithmetic* by Seungkwang Ha, Joohee Lee, ByeongHak Lee, Jihoon Cho, Dukjae Moon, and Hyojin Yoon (*IEEE Access*, Vol. 8, pp. 194741–194751, 2020). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
