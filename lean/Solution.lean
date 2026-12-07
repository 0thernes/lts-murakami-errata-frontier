module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander Stephen Donahue

public import LtsMurakami

/-!
# Verified Solution (`Solution.lean`)

Zero-`sorry`, zero-Mathlib, zero-`Classical.choice` proofs discharging EVERY challenge target
in `Challenge.lean`.
-/

@[expose] public section

namespace LtsMurakami.Solution

open LtsMurakami.MurakamiUshijima
open LtsMurakami.GL2TraceFibers
open LtsMurakami.MatchingFPCSeparation
open LtsMurakami.AuditStaticSoundness
open LtsMurakami.LedgerEscrowGame

theorem target_link1_murakami_ushijima_master :
    (∀ a b c d e f : Int, muDisc a b c d e f = detClearedStar a b c d e f) ∧
    (detClearedLTS 1 1 1 (-1) 2 2 = 0 ∧ detClearedStar 1 1 1 (-1) 2 2 = -64) ∧
    (detClearedStar 1 1 1 2 (-3) (-5) = 0 ∧
      ∀ t : Int, t ≠ 0 → muPolyVal 1 1 1 2 (-3) (-5) t ≠ 0) ∧
    (∀ t : QuadRing (-3), t ≠ QuadRing.zero (-3) →
      muSymmetricPolyEis (QuadRing.omega (-3)) t ≠ QuadRing.zero (-3)) ∧
    (∀ x : Int, detClearedStar x x x x x x = -(x ^ 8 * (x + 1) ^ 6 * (3 * x * x - 2 * x + 3))) :=
  ⟨murakami_ushijima_universal_discriminant_int,
   ⟨lts_mo326021_witness_impeachment.1, lts_mo326021_witness_impeachment.2.1⟩,
   ⟨repaired_affine_counterexample_pure_int.1, repaired_affine_counterexample_pure_int.2.2.2.2⟩,
   eisenstein_no_nonzero_root,
   regular_tetrahedron_det_factorization⟩

theorem target_link2_gl2_trace_and_finite_field_bridge :
    (∀ p t : Nat, IsPrimeNat p → t < p →
      gl2TraceCount p t = if t = 0 then p * p * p - p * p else p * p * p - p * p - p) ∧
    (gl2TraceCount 2 0 = 4 ∧ gl2TraceCount 2 1 = 2) ∧
    (muF3SingularCount = 56 ∧ muF3BoundaryCount = 0 ∧
      muModBoundary 7 1 1 1 2 2 2 = true ∧ muModBoundary 11 1 1 1 2 2 7 = true) :=
  ⟨gl2TraceCount_exact,
   ⟨gl2_char2_complete.2.1, gl2_char2_complete.2.2.1⟩,
   ⟨mu_finite_field_boundary_emergence.1,
    mu_finite_field_boundary_emergence.2.1,
    mu_finite_field_boundary_emergence.2.2.2.1,
    mu_finite_field_boundary_emergence.2.2.2.2.2.2.1⟩⟩

theorem target_link3_matching_fpc_separation :
    (∀ n : Nat, Nonempty (PerfectMatching (completeGraph n)) ↔ n % 2 = 0) ∧
    (¬ ∃ φ : FOFormula 0, ∀ (n : Nat) (G : FinGraph n),
        φ.eval G Fin.elim0 ↔ Nonempty (PerfectMatching G)) ∧
    (∀ n : Nat, cliqueCountingSentence n = true ↔ Nonempty (PerfectMatching (completeGraph n))) :=
  ⟨completeGraph_perfectMatching_iff_even,
   no_fo_sentence_expresses_perfect_matching,
   counting_decides_clique_matching⟩

theorem target_link4_auditstatic_zerodays_and_repair :
    (ltsTrivialCheck (ltsSplitChars exploitCharQuotePayload) = false ∧
     repairedTrivialCheck (repairedSplitChars exploitCharQuotePayload) = true) ∧
    (ltsArrowIffCheck (ltsSplitChars exploitMultilineArrowIffPayload) = false ∧
     repairedArrowIffCheck (repairedSplitChars exploitMultilineArrowIffPayload) = true) ∧
    (ltsTrivialCheck (ltsSplitChars exploitParensTruePayload) = false ∧
     repairedTrivialCheck (repairedSplitChars exploitParensTruePayload) = true) ∧
    (ltsTrivialCheck (ltsSplitChars exploitGuillemetCommentPayload) = false ∧
     repairedTrivialCheck (repairedSplitChars exploitGuillemetCommentPayload) = true) ∧
    (∀ (fuel : Nat) (c : Char) (rest acc : List Char), c ≠ '\'' → c ≠ '\\' → c ≠ '\n' →
      repairedSplitFuel (fuel + 1) .normal ('\'' :: c :: '\'' :: rest) acc =
        repairedSplitFuel fuel .normal rest ('\'' :: '\'' :: acc)) :=
  ⟨lts_auditstatic_four_zeroday_bypasses.1,
   lts_auditstatic_four_zeroday_bypasses.2.1,
   lts_auditstatic_four_zeroday_bypasses.2.2.1,
   lts_auditstatic_four_zeroday_bypasses.2.2.2,
   repaired_char_lit_preserves_normal_mode⟩

theorem target_link5_ledger_sybil_drain_and_conservation :
    (∀ P A B : Nat, 4 ≤ P → A ≠ B →
      ltsCoalitionDrainOnTarget P ltsMaxReductionsPerTarget A B = 3 * (P / 2) ∧
      P < ltsCoalitionDrainOnTarget P ltsMaxReductionsPerTarget A B) ∧
    (∀ (pol : ConservationPolicy) (events : List RefutationEvent),
      repairedCampaignGain pol events ≤ 0) :=
  ⟨lts_sybil_triple_drain_exceeds_target,
   repaired_campaign_sybil_proof⟩

end LtsMurakami.Solution
