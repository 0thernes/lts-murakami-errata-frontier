module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander Stephen Donahue

public import LtsMurakami.MurakamiUshijima
public import LtsMurakami.GL2TraceFibers
public import LtsMurakami.MatchingFPCSeparation
public import LtsMurakami.AuditStaticSoundness
public import LtsMurakami.LedgerEscrowGame

/-!
# Adversarial Countermodels & Strictness Tests (`AdversarialTests.lean`)

Proves that weakening any key hypothesis or keeping any LTS defect causes the corresponding
claim to FAIL — zero Mathlib, strictly within standard Lean 4 axioms.
-/

@[expose] public section

namespace LtsMurakami.AdversarialTests

open LtsMurakami.MurakamiUshijima
open LtsMurakami.GL2TraceFibers
open LtsMurakami.MatchingFPCSeparation
open LtsMurakami.AuditStaticSoundness
open LtsMurakami.LedgerEscrowGame

/-- Adversarial 1A: Swapping `c ↔ f` breaks the Murakami–Ushijima identity!
    `muDisc ≠ detClearedLTS` explicitly at `(1, 1, 1, -1, 2, 2)` (`-64 ≠ 0`). -/
theorem adv_swapped_gram_breaks_identity :
    muDisc 1 1 1 (-1) 2 2 ≠ detClearedLTS 1 1 1 (-1) 2 2 := by
  decide

/-- Adversarial 1B: Dropping `c₃ ≠ 0` breaks the converse of Theorem 1F!
    At `(1, 1, 1, 2, -3, -5)`, `detClearedStar = 0` and `c₁ = 1440 ≠ 0`, yet NO nonzero
    integer `t` satisfies `muPolyVal = 0`. -/
theorem adv_dropping_c3_nonzero_breaks_converse :
    detClearedStar 1 1 1 2 (-3) (-5) = 0 ∧
    muC1 1 1 1 2 (-3) (-5) ≠ 0 ∧
    ¬ (∃ t : Int, t ≠ 0 ∧ muPolyVal 1 1 1 2 (-3) (-5) t = 0) := by
  refine ⟨by decide, by decide, ?_⟩
  rintro ⟨t, ht, hval⟩
  exact repaired_affine_counterexample_pure_int.2.2.2.2 t ht hval

/-- Adversarial 2: Dropping primality (`p = 4` composite) breaks the `GL₂` trace fiber law!
    For `p = 4`, `sing2TraceCount 4 0 = 20 ≠ 16 = 4²` (zero divisors in `ℤ/4ℤ` inflate the
    trace-0 singular matrix count from `16` to `20`). -/
theorem adv_composite_breaks_gl2_trace_law :
    sing2TraceCount 4 0 = 20 ∧ sing2TraceCount 4 0 ≠ 4 * 4 := by
  decide

/-- Adversarial 3: Odd complete graphs `K_1`, `K_3`, `K_5` admit ZERO perfect matchings! -/
theorem adv_odd_cliques_no_perfect_matching :
    ¬ Nonempty (PerfectMatching (completeGraph 1)) ∧
    ¬ Nonempty (PerfectMatching (completeGraph 3)) ∧
    ¬ Nonempty (PerfectMatching (completeGraph 5)) := by
  refine ⟨?_, ?_, ?_⟩
  · intro h; have := (completeGraph_perfectMatching_iff_even 1).mp h; omega
  · intro h; have := (completeGraph_perfectMatching_iff_even 3).mp h; omega
  · intro h; have := (completeGraph_perfectMatching_iff_even 5).mp h; omega

/-- Adversarial 4: LTS `splitLean` fails even when `'"'` appears inside a harmless comment-free
    definition followed by a blatant `theorem main : True := by sorry`. -/
theorem adv_lts_splitLean_hides_true_after_char_quote :
    ltsTrivialCheck (ltsSplitChars exploitCharQuotePayload) = false :=
  lts_auditstatic_four_zeroday_bypasses.1.1

/-- Adversarial 5: Self-refutation (`A = B`) is blocked by LTS (`0` pts), proving the
    `lib/ledgercore.ts:265` defense ONLY blocks single-handle self-refutation and leaves
    2-handle Sybil coalitions `(A ≠ B)` completely wide open (`243 > 162` pts)! -/
theorem adv_lts_blocks_self_but_not_sybil :
    ltsCoalitionDrainOnTarget 162 3 1 1 = 0 ∧
    162 < ltsCoalitionDrainOnTarget 162 3 1 2 := by
  decide

end LtsMurakami.AdversarialTests
