# Lean 4 Statement Fidelity Audit (`lean/STATEMENT_FIDELITY.md`)

> Verified automatically by Gate 2 of `scripts/verify_six_kernels.py` (`results/six_kernel_report.json`: `palomar_match: true`, `challenge_match: true`).

## 1. Exact Signature Lock (`Challenge.lean` <-> `Solution.lean` and `PalomarChallenge.lean` <-> `PalomarSolution.lean`)

All 5 headline frontier theorem signatures in `PalomarChallenge.lean` match `PalomarSolution.lean` token-for-token (and all 5 signatures in `Challenge.lean` match `Solution.lean` token-for-token):

1. `main_link1_murakami_ushijima` — Universal `muDisc = detClearedStar` over `ℤ`, exact impeachment `(1,1,1,-1,2,2)` (`detClearedLTS = 0`, `detClearedStar = -64`, `muDisc = -64`), pure-integer projective boundary `(1,1,1,2,-3,-5)` (`c₃ = c₂ = 0`, `c₁ = 1440`, `detClearedStar = 0`, no nonzero roots), Eisenstein `ℤ[√-3]` triple-root collapse, open-locus biconditional, and regular-tetrahedron $\mathbb{H}^3/\mathbb{E}^3/\mathbb{S}^3$ trichotomy.
2. `main_link2_gl2_trace_fibers` — Generalized $\mathrm{GL}_2(\mathbb{F}_p)$ trace-fiber law for all primes $p \ge 2$ including $p = 2$ (`4 + 2 = 6`), composite $p = 4$ failure (`sing = 20 != 16`), and kernel-checked finite-field Murakami–Ushijima witnesses ($p = 3, 7, 11$).
3. `main_link3_matching_fpc` — Constructive involution parity on $K_n$, Ehrenfeucht–Fraïssé collapse of pure `FO` on complete graphs, `FO` inexpressibility of perfect matchings, and counting separation — strictly zero `Classical.choice` (`[propext, Quot.sound]` only).
4. `main_link4_auditstatic_soundness` — Constructive proofs of all four `lib/auditstatic.ts` zero-day bypasses, universal string-swallowing erasure theorem (`[propext]` only), and universal char-literal preservation in the repaired 6-state DFA (`[propext, Quot.sound]`).
5. `main_link5_ledger_escrow_game` — Sybil single-reduction (`P/2`) and triple-reduction (`3*(P/2) > P`) unescrowed drains, concrete flagship witnesses (`243 > 162`, `138 > 93`, `132 > 89`, `0` self-refutation), and universal multi-step Sybil-proof conservation law (`repairedCampaignGain <= 0`).

## 2. Fidelity Against Original Literature Sources
- **Link 1 vs Murakami & Ushijima (*J. Geom.* 83, 2005, `math/0402087`):** Face-incidence matrix `detClearedStar` uses exact slot order `(a, b, f, c, e, d)` matching the four faces `(a,b,c), (b,d,f), (a,e,f), (c,d,e)`; `detClearedLTS` reproduces the exact swapped slot order `(a, b, c, f, e, d)` from `statements/mo-326021.lean` (`open-math-agents` commit `9db3561`).
- **Link 2 vs Cojocaru & Meyer (`arXiv:2207.08322`):** Matches Lemma `class-tr-0-sizes` for all odd primes and strictly generalizes it to characteristic $p = 2$.
- **Link 4 vs `lib/auditstatic.ts` (`9db3561`):** `ltsSplitStep` reproduces lines `15–49` character-for-character (verified independently against live TypeScript in `tests/test_lts_zerodays.mjs`).
- **Link 5 vs `lib/ledgercore.ts` (`9db3561`):** `ltsStepDisproofPaid` reproduces line `265` (`reduction.handle !== disproof.handle`) and `perTarget < 3` (line `198`), verified live against `computeWorld` in `tests/test_lts_zerodays.mjs`.
