-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander Stephen Donahue

import LtsMurakami
import Solution
import PalomarSolution

-- Link 1: Murakami-Ushijima Hyperbolic Tetrahedron Gram-Discriminant Frontier
#print axioms LtsMurakami.MurakamiUshijima.muPolyVal_eq_factored
#print axioms LtsMurakami.MurakamiUshijima.muPolyVal_zero
#print axioms LtsMurakami.MurakamiUshijima.murakami_ushijima_universal_discriminant_int
#print axioms LtsMurakami.MurakamiUshijima.lts_mo326021_witness_impeachment
#print axioms LtsMurakami.MurakamiUshijima.repaired_affine_counterexample_pure_int
#print axioms LtsMurakami.MurakamiUshijima.eisenstein_triple_root_collapse
#print axioms LtsMurakami.MurakamiUshijima.eisenstein_no_nonzero_root
#print axioms LtsMurakami.MurakamiUshijima.nonzero_double_root_implies_det_zero
#print axioms LtsMurakami.MurakamiUshijima.det_zero_nondegenerate_gives_explicit_double_root
#print axioms LtsMurakami.MurakamiUshijima.regular_tetrahedron_det_factorization
#print axioms LtsMurakami.MurakamiUshijima.regular_tetrahedron_real_strictly_hyperbolic
#print axioms LtsMurakami.MurakamiUshijima.regular_tetrahedron_phase_trichotomy

-- Link 2: Generalized GL2(Fp) Trace Fibers & Finite-Field Murakami Bridge
#print axioms LtsMurakami.GL2TraceFibers.prime_dvd_mul
#print axioms LtsMurakami.GL2TraceFibers.mul_mod_inj_of_prime
#print axioms LtsMurakami.GL2TraceFibers.mulRowCount_nonzero
#print axioms LtsMurakami.GL2TraceFibers.mulPairCount_exact
#print axioms LtsMurakami.GL2TraceFibers.sing2TraceCount_exact
#print axioms LtsMurakami.GL2TraceFibers.gl2TraceCount_exact
#print axioms LtsMurakami.GL2TraceFibers.gl2_char2_complete
#print axioms LtsMurakami.GL2TraceFibers.mu_finite_field_boundary_emergence

-- Link 3: Matching vs Pure FO/IFP Separation (accompanying opg-fixed-point-logic-with-counting)
#print axioms LtsMurakami.MatchingFPCSeparation.even_of_fixed_point_free_involution
#print axioms LtsMurakami.MatchingFPCSeparation.completeGraph_perfectMatching_iff_even
#print axioms LtsMurakami.MatchingFPCSeparation.exists_fresh_fin
#print axioms LtsMurakami.MatchingFPCSeparation.fo_completeGraph_ehrenfeucht_fraisse
#print axioms LtsMurakami.MatchingFPCSeparation.no_fo_sentence_expresses_perfect_matching
#print axioms LtsMurakami.MatchingFPCSeparation.counting_decides_clique_matching

-- Link 4: LTS lib/auditstatic.ts Zero-Day Bypasses & Repaired 6-State DFA
#print axioms LtsMurakami.AuditStaticSoundness.lts_auditstatic_four_zeroday_bypasses
#print axioms LtsMurakami.AuditStaticSoundness.lts_inString_erases_all_nonquote_tail
#print axioms LtsMurakami.AuditStaticSoundness.repaired_char_lit_preserves_normal_mode

-- Link 5: LTS lib/ledgercore.ts Sybil Escrow Drain & Conservation Law
#print axioms LtsMurakami.LedgerEscrowGame.lts_sybil_single_refutation_drain
#print axioms LtsMurakami.LedgerEscrowGame.lts_sybil_triple_drain_exceeds_target
#print axioms LtsMurakami.LedgerEscrowGame.lts_sybil_concrete_flagship_drains
#print axioms LtsMurakami.LedgerEscrowGame.repaired_single_event_nonpositive
#print axioms LtsMurakami.LedgerEscrowGame.repaired_campaign_sybil_proof
#print axioms LtsMurakami.LedgerEscrowGame.canonical_policy_honest_reward_and_sybil_loss

-- Non-Vacuity & Adversarial Tests
#print axioms LtsMurakami.NonVacuity.link1_nonvacuous_phase_witnesses
#print axioms LtsMurakami.NonVacuity.link1_nonvacuous_regular_hyperbolic
#print axioms LtsMurakami.NonVacuity.link2_nonvacuous_primes
#print axioms LtsMurakami.NonVacuity.link3_nonvacuous_matchings
#print axioms LtsMurakami.NonVacuity.link4_nonvacuous_clean_and_trivial
#print axioms LtsMurakami.NonVacuity.link5_nonvacuous_escrow_and_conservation
#print axioms LtsMurakami.AdversarialTests.adv_swapped_gram_breaks_identity
#print axioms LtsMurakami.AdversarialTests.adv_dropping_c3_nonzero_breaks_converse
#print axioms LtsMurakami.AdversarialTests.adv_composite_breaks_gl2_trace_law
#print axioms LtsMurakami.AdversarialTests.adv_odd_cliques_no_perfect_matching
#print axioms LtsMurakami.AdversarialTests.adv_lts_splitLean_hides_true_after_char_quote
#print axioms LtsMurakami.AdversarialTests.adv_lts_blocks_self_but_not_sybil

-- Palomar Flagship Solution Theorems
#print axioms Palomar.main_link1_murakami_ushijima
#print axioms Palomar.main_link2_gl2_trace_fibers
#print axioms Palomar.main_link3_matching_fpc
#print axioms Palomar.main_link4_auditstatic_soundness
#print axioms Palomar.main_link5_ledger_escrow_game
