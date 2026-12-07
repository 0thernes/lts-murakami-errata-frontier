# AGENTS.md — Canonical Agent Instructions (`lts-murakami-errata-frontier`)

## Purpose
This repository (`lts-murakami-errata-frontier`, v1.0.0) delivers:
1. A commit-pinned, zero-overlap forensic errata audit of `lefttosolve.com`, `wiki.lefttosolve.com`, and `github.com/lefttosolve2/open-math-agents` (commit `9db3561`, audited 2026-12-07), covering 7 catalogue targets (`459` Auditor-Track stake points, led by confirmed `mo-326021` PR #58547 and 93-pt pending `opg-fixed-point-logic-with-counting` PR #179213) plus 5 live zero-days in `lib/auditstatic.ts` and 1 live Sybil step-refutation drain in `lib/ledgercore.ts`.
2. A 5-link, zero-Mathlib Lean 4.35.0 formalization (`lean/LtsMurakami/`, 89 theorems; 52 audited in `VerifyAxioms.lean`, 6 zero-axiom, 24 zero-`Classical.choice`, zero `sorry`/`native_decide`/custom axioms) independently verified across **all 6 Lean 4.35.0 kernels** (`lean --wfail`, `leanchecker --fresh`, `leanchecker-paranoid --fresh`, `con-leche --verified`, `con-ron --verified`, `nanoda_bin`) plus a live negative tamper gate.
3. An 8-engine native polyglot differential stack (Safe Rust `#![forbid(unsafe_code)]` over 20,814,016 $(\mathbb{F}_p^\times)^6$ tuples, Zig 0.17.0, ISO C11 + UBSan + 100k lexer fuzzer + 100% kill-rate mutation suite, ISO C++20 `constexpr`, hand-written NASM x86-64 Assembly, Eshkol, Python) plus 3 numerical/statistical suites (Moonlab WASM, QGTL C11 differential geometry, pre-registered 64-batch paired mixer-vs-PRNG control) — all strictly outside the Lean proof trust base.
4. Live Node.js zero-day replays, unified upstream patches (`patches/`), polite unsent outreach dossiers (`outreach/`), and a publication-grade AMS-LaTeX monograph (`paper/main.tex` -> `dist/Donahue_2026_lts_murakami_errata_frontier.pdf`).

## Build Standard v1.2.0 Hard Rules (`R1`–`R8`)
- **R1–R3:** Zero commit/push friction. Commit straight to `main`. No branch protection, no commit/tag GPG signing, no git hooks, informational CI only.
- **R4:** No Dependabot, Renovate, PR templates, or Copilot instruction files.
- **R5–R6:** Never fabricate numbers, citations, `#print axioms` outputs, or test passes. Every claim must come from an executed command on the current tree.
- **R7:** Classify every audit finding as exactly one of: `bug`, `error`, `issue`, `problem`, `concern`, `dilemma`, `conflict`, `gap`, `hole`, `blindspot`.
- **R8:** Precedence: Owner instruction -> `R1`–`R8` -> Build Standard v1.2.0 / Playbook v1.3 -> ecosystem conventions.

## Author & Legal Hygiene
- **Author / Copyright Holder:** `Alexander Stephen Donahue` (`Independent Researcher, Spokane, WA, USA`, ORCID `0009-0006-8168-9648`, `0_0@0thernes.art`).
- **Never** assert `"0thernes LLC"` as a legal affiliation or copyright holder; use `0thernes` strictly as the GitHub / Left to Solve handle (and `Right2Solve` / `0thernes/Right2Solve` strictly as the project/website name, never as a separate GitHub user profile).
- **Dual License:** Code under `Apache-2.0` (`LICENSE`); manuscripts, PDFs, outreach, datasets, and docs under `CC-BY-4.0` (`LICENSE-DOCS`).

## One-Word Commands (`justfile`)
- `just lean` — Build Lean 4.35.0 (`--wfail`) and run all 6 kernels + `VerifyAxioms.lean` + negative tamper test.
- `just polyglot` — Build and run all 8 native polyglot engines and bit-exact differential checks.
- `just quantum` — Run Moonlab WASM, QGTL C11 differential geometry, and 64-batch paired QRNG vs PRNG control.
- `just zerodays` — Run live Node.js zero-day replay against upstream LTS TypeScript.
- `just paper` — Regenerate all 4 figures and compile `paper/main.tex` with Tectonic.
- `just test` — Run `pytest` full verification suite.
- `just audit` — Run `scripts/Audit-Repo.ps1`, `repo.yaml` schema validation, `check_readme_axioms.py`, and 3-cycle hardener.
- `just all` — Run `python scripts/verify_all.py` end-to-end.
