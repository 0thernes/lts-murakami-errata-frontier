# Internal Red-Team & Self-Audit Review (`docs/reviews/red-team-audit.md`)

- **Date:** 2026-12-07
- **Reviewer:** Alexander Stephen Donahue (with automated adversarial checks + 3-cycle hardener)

## Critical Issues Caught & Resolved Before Release
1. **`error` (Resolved):** Initial draft of `AdversarialTests.lean` guessed `sing2TraceCount 4 0 = 24`; Lean kernel `decide` immediately refuted `24` and verified exact value `20 != 16` (confirmed independently in Rust, NASM x86-64, and Eshkol).
2. **`conflict` (Resolved):** Initial docstrings in `MurakamiUshijima.lean`, `GL2TraceFibers.lean`, `NonVacuity.lean`, and `AdversarialTests.lean` overstated "zero `Classical.choice`" on theorems using Lean 4's `grind`/`omega` tactics. `VerifyAxioms.lean` audited all 52 theorems and revealed exact counts: **6 zero-axiom**, **24 zero-`Classical.choice`** (including all of Link 3 `MatchingFPCSeparation`), and 28 standard `[propext, Classical.choice, Quot.sound]`. Every docstring, table, README, and monograph statement was updated to match verbatim `#print axioms` output.
3. **`bug` (Resolved):** First `scripts/verify_six_kernels.py` signature regex choked on `:` inside theorem binders; fixed and verified 5/5 Palomar + 5/5 Challenge exact matches.
4. **`issue` (Resolved):** Visual inspection of initial figures and PDF pages caught a literal `\%` in Fig. 1(b), backticks in Fig. 3/4 titles, overlapping x-labels in Fig. 4(a), Page-1 box spill to Page 2, and a 15.55 pt overfull line in Theorem 4.1. All five were repaired, recompiled to **0 warnings (`0.00 pt` hboxes)**, and re-verified visually across all 11 rendered PDF pages.
5. **`blindspot` (Resolved):** Checked `opg-alexas-conjecture-on-primality.R1` up to $p = 200{,}000$ (0 counterexamples) and 6 additional LTS proofs (`mo-387042`, `mo-373001`, `RefactorableNumber`, `OeisA157237`, `arxiv-2601.03293`, `opg-switching-reconstruction-of-digraphs`) and confirmed they are valid, excluding them so zero false-positive errata appear in this audit.
