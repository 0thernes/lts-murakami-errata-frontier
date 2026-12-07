# Changelog

All notable changes to `lts-murakami-errata-frontier` are documented in this file following Keep a Changelog and Semantic Versioning.

## [1.0.0] - 2026-12-07

### Added
- **Lean 4.35.0 Sovereign Core (`lean/LtsMurakami/`, 89 zero-Mathlib theorems):**
  - `MurakamiUshijima.lean`: Universal discriminant identity `muDisc = detClearedStar`, zero-axiom impeachment of LTS confirmed `mo-326021` PR #58547 (`detClearedLTS = 0`, `detClearedStar = -64`), pure-integer `(1,1,1,2,-3,-5)` and Eisenstein `ℤ[√-3]` projective counterexamples, exact open-locus biconditional, and regular-tetrahedron $\mathbb{H}^3/\mathbb{E}^3/\mathbb{S}^3$ trichotomy.
  - `GL2TraceFibers.lean`: Generalized $\mathrm{GL}_2(\mathbb{F}_p)$ trace fibers for all primes $p \ge 2$ (repairing `arxiv-2207.08322`'s characteristic-2 omission), composite $p=4$ failure proof (`sing = 20 != 16`), and kernel-checked finite-field Murakami–Ushijima witnesses.
  - `MatchingFPCSeparation.lean`: Zero-`Classical.choice` Ehrenfeucht–Fraïssé collapse proving `FO` cannot express perfect matchings on finite graphs while counting decides clique parity.
  - `AuditStaticSoundness.lean`: Formal semantics of LTS `splitLean`, constructive proofs of all 4 zero-day bypasses, universal erasure theorem, and 6-state DFA soundness.
  - `LedgerEscrowGame.lean`: Formal model of LTS step-refutation escrow, Sybil triple-drain theorem ($3\lfloor P/2\rfloor > P$), and universal Conservation Escrow Sybil resistance ($\text{bounty} \le \text{penalty}$).
  - `NonVacuity.lean`, `AdversarialTests.lean`, `Challenge.lean`/`Solution.lean`, `PalomarChallenge.lean`/`PalomarSolution.lean`, `VerifyAxioms.lean`.
- **6-Kernel Verification Suite (`scripts/verify_six_kernels.py`):** Verified across `lean --wfail`, `leanchecker --fresh`, `leanchecker-paranoid --fresh`, `con-leche --verified` (58,620 decls), `con-ron --verified` (58,620 decls), `nanoda_bin` (60,079 decls), plus live negative tamper gate.
- **8-Engine Native Polyglot Stack + 3 Numerical/Statistical Suites:** Safe Rust (`20,814,016` $(\mathbb{F}_p^\times)^6$ tuples), Zig 0.17.0, ISO C11 + UBSan + 100k lexer fuzzer (`53,359` LTS bypasses vs `0` DFA misses) + 100% kill-rate mutation suite (`8/8`), ISO C++20 `constexpr` (`13` `static_assert`s), NASM x86-64 Assembly, Eshkol, Python differential oracle, Moonlab WASM, QGTL C11 differential geometry, and pre-registered 64-batch mixer vs `xorshift64*` control.
- **Live Zero-Day Replay, Patches & Unsent Outreach (`tests/test_lts_zerodays.mjs`, `patches/`, `outreach/`):** Verified live against upstream `open-math-agents` commit `9db3561` (`5/5` `auditstatic` bypasses + `156` vs `105` Sybil drain) plus `459`-pt Auditor-Track Review Report drafts.
- **AMS-LaTeX Monograph (`paper/main.tex` -> `dist/Donahue_2026_lts_murakami_errata_frontier.pdf` + `dist/arxiv_submission.tar.gz`):** Compiled with Tectonic with zero overfull/underfull hboxes and every page visually verified.
- **Playbook & Prompt Deliverables (`docs/`):** `LTS_LOGIN_AND_SPOILER_PLAYBOOK.md`, `FOLDERS_TECH_DEBT_TRIAGE.md`, `MASTER_PROMPT_RIGHT2SOLVE_V3.md`, `PREREGISTRATION.md`, `HARDENING_LOG.md`, and Build Standard v1.2.0 compliance (`repo.yaml`, `Audit-Repo.ps1`).
