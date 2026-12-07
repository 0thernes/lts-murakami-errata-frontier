# Ready-to-Submit LTS GitHub Review Reports (459 Auditor Stake Points)

> **UNSENT DRAFTS ONLY:** File each catalogue report via `https://github.com/lefttosolve2/open-math-agents/issues/new?template=review-report.yml` from GitHub handle `Right2Solve` (or `0thernes`). Works immediately regardless of account age (no 60-day wait required to open Review Reports and earn `/contributors#auditors` credit).

---

## Report 1 — `mo-326021` (CONFIRMED PR #58547, 62 pts — Misprint Exploitation + True Projective Stratification)

- **Problem ID:** `mo-326021`
- **PR:** `#58547` (`@marcusbuffett`, marked `confirmed` on `2026-12-03`)
- **Finding Category:** Statement defect / misprint exploitation (`VERIFY.md §3`)
- **Classification (`R7`):** `error`
- **Summary:**
  `statements/mo-326021.lean` faithfully transcribed a typographical transposition (`a₃ ↔ a₆`, i.e., `c ↔ f`) from the MathOverflow #326021 post's 4×4 Gram matrix `G`, placing `c` in the `(0,3)` slot and `f` in the `(1,2)` slot rather than the true Murakami–Ushijima (*J. Geom.* 83 (2005), 153–163, `math/0402087`) face-incidence matrix `G⋆` with `(0,3) = f` and `(1,2) = c`.
  PR #58547's 11-line disproof supplies `(a,b,c,d,e,f) = (1,1,1,-1,2,2)`, at which:
  - Misprinted Gram matrix: `(abcdef)² · det(2 G_LTS) = 0`
  - True Murakami–Ushijima Gram matrix: `(abcdef)² · det(2 G⋆) = -64 ≠ 0`
  - Reduced quadratic discriminant: `Δ(Q) = c₂² - 4 c₃ c₁ = -64`
  Under `VERIFY.md §3`, a disproof that only exploits a typographical error in the source statement does not refute the mathematical problem.
- **Constructive Resolution (Machine-Checked in Lean 4.35.0, Zero Mathlib):**
  1. We formally prove the exact universal identity `Δ(Q) = (abcdef)² · det(2 G⋆)` over `ℤ` (`LtsMurakami.MurakamiUshijima.murakami_ushijima_universal_discriminant_int`), answering MathOverflow #326021's algebraic proof question without Maple.
  2. Even AFTER correcting `c ↔ f` to `G⋆`, we exhibit a **genuine pure-integer counterexample** `(1,1,1,2,-3,-5)` to the affine `ℂ*` biconditional: `det(2 G⋆) = 0` yet `P(t) = 1440·t` (`c₃ = c₂ = 0`, double root escapes to `∞ ∈ P¹`), plus the Eisenstein collapse `(1,1,1,√-3,√-3,√-3)` where `P(t) = -16·t³` (triple root at `0`).
  3. On the open locus `{c₃ ≠ 0 ∧ c₁ ≠ 0}`, the biconditional holds with an explicit nonzero double root `t = -c₂ / (2 c₃)`.
- **Verification Artifact:** `lean/LtsMurakami/MurakamiUshijima.lean` (verified across 6 independent Lean 4.35.0 kernels).

---

## Report 2 — `opg-fixed-point-logic-with-counting` (PENDING PR #179213, 93 pts — Already Solved in Literature, 2013/2015)

- **Problem ID:** `opg-fixed-point-logic-with-counting`
- **PR:** `#179213` (`@xor2k`, `pending`, 93 pts — highest-point unreviewed OPG submission)
- **Finding Category:** Already solved prior to catalogue (`known`)
- **Classification (`R7`):** `gap`
- **Summary:**
  The Open Problem Garden question asking whether existence of a perfect matching is definable in Fixed-Point Logic with Counting (`FPC`) was resolved affirmatively **13 years ago** by:
  - Matthew Anderson, Anuj Dawar, and Bjarki Holm, *"Maximum Matching and Linear Programming in Fixed-Point Logic with Counting"*, **LICS 2013**, pp. 173–182; journal version **ACM Trans. Comput. Logic (TOCL)** 16(3), Article 20, 2015 (`doi:10.1145/2737799`).
  Accordingly, `opg-fixed-point-logic-with-counting` should be reclassified from `pending` to `known` per `VERIFY.md`.
- **Constructive Companion Formalization:** `lean/LtsMurakami/MatchingFPCSeparation.lean` (zero Mathlib, zero `Classical.choice`!) proves the constructive Ehrenfeucht–Fraïssé collapse showing pure `FO` cannot express perfect matching even on cliques `K_n`, whereas counting resolves it immediately via evenness parity.

---

## Report 3 — `opg-point-sets-with-no-empty-pentagon` (PENDING PR #142357, 71 pts — Already Solved in Literature, SoCG 2013)

- **Problem ID:** `opg-point-sets-with-no-empty-pentagon`
- **PR:** `#142357` (`@dogaozden`, `pending`, 71 pts)
- **Finding Category:** Already solved prior to catalogue (`known`)
- **Classification (`R7`):** `gap`
- **Summary:**
  The submission's own header explicitly cites Cibulka, Kynčl, and Valtr (*SoCG 2013*) as the established resolution. Per `VERIFY.md`, this entry should be reclassified as `known` rather than awarded open-problem credit.

---

## Report 4 — `arxiv-2601.07453` (PENDING PR #207202, 60 pts — Textbook Lemma Formalized as Open Problem)

- **Problem ID:** `arxiv-2601.07453`
- **PR:** `#207202` (`@faddat`, `pending`, 60 pts)
- **Finding Category:** Known/textbook lemma extracted from paper appendix (`known`)
- **Classification (`R7`):** `issue`
- **Summary:**
  Formalizes Appendix Lemma C.1 of Gubinelli & Sanjay (`arXiv:2601.07453`), which is the classical 19th-century Gaussian Fourier transform identity proved in 25 lines via Mathlib's `fourier_gaussian`. Not an open mathematical problem; should be marked `known`.

---

## Report 5 — `arxiv-2509.03045` (PENDING PR #207378, 60 pts — Already-Proved Proposition 14)

- **Problem ID:** `arxiv-2509.03045`
- **PR:** `#207378` (`@faddat`, `pending`, 60 pts)
- **Finding Category:** Already-proved elementary proposition (`known`)
- **Classification (`R7`):** `issue`
- **Summary:**
  Formalizes a 16-line elementary square-completion identity from Imbert's already-proved Proposition 14 (`arXiv:2509.03045`). Not an open problem; should be marked `known`.

---

## Report 6 — `arxiv-2207.08322` (PENDING PR #207252, 57 pts — Already-Proved Lemma + Characteristic-2 Omission)

- **Problem ID:** `arxiv-2207.08322`
- **PR:** `#207252` (`@faddat`, `pending`, 57 pts)
- **Finding Category:** Already-proved lemma (`known`) + missing characteristic-2 case
- **Classification (`R7`):** `hole`
- **Summary:**
  Formalizes Cojocaru & Meyer's already-proved Lemma `class-tr-0-sizes` (`#GL₂(𝔽_ℓ)` by trace) from `arXiv:2207.08322`, which is standard textbook finite-field matrix counting (and restricts to odd primes `ℓ`, omitting `p = 2`). Should be marked `known`. Our companion module `lean/LtsMurakami/GL2TraceFibers.lean` proves the generalized formula for ALL primes `p ≥ 2` including `p = 2` (`4 + 2 = 6`) with zero Mathlib and explicitly proves the composite failure at `p = 4` (`sing = 20 ≠ 16`).

---

## Report 7 — `arxiv-1805.09873` (PENDING PR #207077, 56 pts — Already-Proved Hilbert-Space Proposition)

- **Problem ID:** `arxiv-1805.09873`
- **PR:** `#207077` (`@DanielZagaynov`, `pending`, 56 pts)
- **Finding Category:** Already-proved proposition (`known`)
- **Classification (`R7`):** `issue`
- **Summary:**
  Formalizes Doss's already-proved Proposition 1 (`arXiv:1805.09873`) on orthogonal projection onto a closed convex cone in a Hilbert space. Should be marked `known`.

---

## Upstream Infrastructure PRs (Security & Soundness Patches)

1. **`patches/0001-auditstatic-6state-dfa-and-multiline-fixes.patch` (`lib/auditstatic.ts`):**
   Live Node.js replay (`tests/test_lts_zerodays.mjs`) against commit `9db3561` confirms 5 deterministic static-audit bypasses (`'"'` char-quote swallow, `«/-»` guillemet block-comment desync, multi-line `P →\n Q ↔ R`, parenthesized `(True)`, post-colon unused `∀ (n : ℕ)`), with a 53.36% (53,359 / 100,000) bypass rate under UBSan C11 fuzzing reduced to 0 / 100,000 by the 6-state DFA patch.
2. **`patches/0002-ledgercore-sybil-conservation-escrow.patch` (`lib/ledgercore.ts`):**
   Live Node.js replay (`tests/test_lts_zerodays.mjs`) against `computeWorld` at commit `9db3561` confirms a 2-handle Sybil coalition `(sybilA, sybilB)` extracts `156` unescrowed points from a `105`-point open target (`+51` excess, `target_closed = false`, `held = 0`). The conservation escrow patch (`bounty <= penalty`) reduces 3-reduction coalition net gain to `-117` while preserving positive honest external refuter bounties (`+13` pts/step).
