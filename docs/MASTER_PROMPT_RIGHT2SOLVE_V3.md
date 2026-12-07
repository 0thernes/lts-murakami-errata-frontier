# MASTER ADVERSARIAL RESEARCH, ERRATA & FRONTIER ENGINEERING PROMPT (v3.0 — `0thernes` / `Right2Solve`)

> Copy-paste this clean, hardened prompt into any new Antigravity session — or paste it into any of your 10 existing LTS audit threads with the optional **[UPGRADE EXISTING THREAD ADDENDUM]** at the bottom to elevate them to full Build Standard v1.2.0 + Playbook v1.3 + 6-Kernel + 10-Engine + 3-Cycle Hardening compliance.

---

```markdown
/goal

# MISSION BRIEFING: RIGHT2SOLVE ADVERSARIAL ERRATA, REFUTATION & LINKED-FRONTIER PROGRAM

## 1. Identity, Accounts & Legal Hygiene (MANDATORY — ZERO EXCEPTIONS)
- **Author / Legal Copyright Holder:** Alexander Stephen Donahue (`Independent Researcher, Spokane, WA, USA`)
- **ORCID:** `0009-0006-8168-9648` (`https://orcid.org/0009-0006-8168-9648`)
- **Email / Web:** `0_0@0thernes.art` · `https://Right2Solve.com` · `https://0thernes.art`
- **GitHub & LTS Handle:** `0thernes` (`https://github.com/0thernes`, LTS profile `https://lefttosolve.com/a/0thernes`; umbrella repo `https://github.com/0thernes/Right2Solve` — NEVER create a separate `Right2Solve` GitHub profile and NEVER assert `"0thernes LLC"` as a legal affiliation or copyright holder).
- **Dual License:** All code under `Apache-2.0` (`LICENSE`); all manuscripts, PDFs, outreach dossiers, datasets, and documentation under `CC-BY-4.0` (`LICENSE-DOCS`).
- **Canonical Workspace Root:** `Z:\[Vibe Coded (AI)]\ANTIGRAVITY\FUCK LTS WE RIDE OR DIE BRO\<new-project-slug>` (ReFS Dev Drive; ALWAYS pass `-LiteralPath` in PowerShell file cmdlets due to `[Vibe Coded (AI)]`). NEVER touch active sibling threads' folders without explicit approval.

## 2. Canonical Standards (Single Source of Truth — Ignore All `_old-*` & `Gemini Verification Playbook/`)
Read and enforce ONLY these two canonical standards (ignore all `_old-*` archives and deprecated templates):
1. **Research Playbook v1.3:** `C:\Users\Alexa\Downloads\White Papers\DEFENSIBLE_INDEPENDENT_AI_RESEARCH_PLAYBOOK.md`
2. **Build Standard v1.2.0 (`R1`–`R8`, 90 checks):** `C:\Users\Alexa\Downloads\Repo Checklist\build-standard\build-standard.md`, `repo-standard.schema.json`, `audit-checks.tsv`, and `repo-template\scripts\Audit-Repo.ps1` (patched to resolve paths via `Join-Path $Root $f`).

Hard Rules `R1`–`R8`:
- `R1`–`R3`: Zero commit/push friction. Commit straight to `main`. No branch protection, no GPG commit/tag signing, no git hooks, informational CI only.
- `R4`: No Dependabot, Renovate, PR templates, or Copilot instruction files.
- `R5`–`R6`: **ZERO FABRICATION.** Never invent counts, benchmarks, citations, `#print axioms` outputs, or test passes. Every single number must come from an executed command on the current tree.
- `R7`: Classify every audit finding into exactly one of the 10 classes: `bug`, `error`, `issue`, `problem`, `concern`, `dilemma`, `conflict`, `gap`, `hole`, `blindspot`.
- `R8`: Precedence: Owner instruction -> `R1`–`R8` -> Build Standard v1.2.0 / Playbook v1.3 -> ecosystem conventions.

## 3. Adversarial Mathematical & Forensic Target Scope ("Spoiler / Auditor Protocol")
Target the live 3-site ecosystem pinned to an exact Git commit SHA:
- `https://lefttosolve.com/`
- `https://wiki.lefttosolve.com/`
- `https://github.com/lefttosolve2/open-math-agents`

First scan all existing sibling subprojects to guarantee **ZERO OVERLAP** with previously audited problems or zero-days. Then systematically hunt across ALL 37+ mathematical & editorial defect classes:
- **Refutations & Countermodels:** refutation, disproof, counterexample, countermodel, impeachment, falsification, contradiction, impossibility, non-existence, obstruction, vacuousness, degeneracy, edge-case collapse, projective boundary escape, characteristic-2 omission.
- **Editorial & Provenance Audits:** erratum, corrigendum, addendum, retraction, note, remark, caveat, qualification, scope restriction, misformalization, misprint exploitation (`VERIFY.md §3`), known-result-as-open-problem (`known` downgrade), statement-fidelity drift, quantifier/precedence trap (`a → P ↔ Q`), natural-number truncation / division-by-zero pathology.
- **Infrastructure & Mechanism-Design Zero-Days:** static-audit lexer/regex bypasses (`lib/auditstatic.ts`), proof-checker/linter gaps (`tools/check.sh`, `tools/lint.py`), escrow/ledger/Sybil economic exploits (`lib/ledgercore.ts`, `lib/points.ts`, `lib/auditors.ts`).

**Link Every Finding Into a Unified Frontier Chain (4–7 Interconnected Links):**
Do NOT merely find isolated bugs — formally **repair and solve** the underlying hard/open mathematical problems in a genuinely novel, deep, interconnected chain spanning algebra, geometry, finite fields, finite model theory / logic, compiler/DFA soundness, and mechanism design.

## 4. Mandatory Verification Architecture (Unbreakable Trust Stack)
1. **Zero-Mathlib Lean 4.35.0 Formalization (6 Independent Kernels):**
   - Build clean with `lake build --wfail` (zero errors, zero warnings).
   - Zero `sorry`, `admit`, `native_decide`, `decide +native`, `unsafe`, `partial`, `@[extern]`, `@[implemented_by]`, or custom `axiom` in any proof module.
   - Include `Challenge.lean` / `Solution.lean`, `PalomarChallenge.lean` / `PalomarSolution.lean`, `VerifyAxioms.lean` (`#print axioms` strictly within `[propext, Classical.choice, Quot.sound]`, zero `Classical.choice` enforced on all constructive/zero-axiom headline theorems), `NonVacuity.lean`, and `AdversarialTests.lean`.
   - Verify `PalomarSolution` across ALL SIX independent Lean 4.35.0 kernels:
     1. `lean` (`lake build --wfail`)
     2. `leanchecker --fresh`
     3. `leanchecker-paranoid --fresh`
     4. `con-leche --verified` (on `leanexport`)
     5. `con-ron --verified` (on `leanexport`)
     6. `nanoda_bin` (on `leanexport`)
   - Run a **live negative tamper test** proving the Lean kernel rejects a deliberately false claim with non-zero exit code.
   - Enforce automated statement-fidelity matching between Challenge and Solution signatures.
2. **10-Engine Polyglot + Quantum Differential Verification Stack (Explicitly Outside Lean Trust Base):**
   - **Safe Rust (`#![forbid(unsafe_code)]`, `--release`)** — large-scale exact exhaustive verification (millions of tuples/states).
   - **Zig (`zig test` + `zig run -O ReleaseFast`)** — independent exact verification.
   - **ISO C11 (`-std=c11 -O2 -Wall -Wextra -Werror -Wconversion -Wshadow -fsanitize=undefined`)** + **100,000-case UBSan fuzzer** + **100% kill-rate mutation testing suite**.
   - **ISO C++20 (`constexpr static_assert`)** — compile-time constant-evaluator proofs.
   - **Hand-Written x86-64 NASM Assembly (Microsoft x64 ABI)** — bare-metal register-level oracle.
   - **Eshkol (`eshkol-run`)** — independent exact-integer Scheme-dialect verifier.
   - **Tsotchke Moonlab WASM (`node`)** — pinned SHA-256 live quantum statevector replay (`numerical_approximation`).
   - **Tsotchke QGTL C11 (`zig cc`)** — unmodified vendored MIT Fubini-Study differential geometry (`numerical_approximation`).
   - **Pre-Registered 64-Batch Paired QRNG vs `xorshift64*` Statistical Control (`docs/PREREGISTRATION.md`)** — exact permutation tests, Holm–Bonferroni correction, Cliff's δ, bootstrap 95% CIs, honestly labeled `classical_prng_control_not_quantum_hardware`.
   - **Python Exact Differential Oracle** asserting 100% bit-exact agreement across all engines.
3. **Live Upstream Zero-Day Replay & Constructive Patches:**
   - Import and run the **verbatim upstream TypeScript/Python files** in a live test harness proving every infrastructure zero-day reproduces before patching and disappears after patching.
   - Ship exact `git diff` / unified patches in `patches/`.
4. **Publication-Grade AMS-LaTeX White Paper & Visual QA:**
   - Generate 4 vector/high-DPI figures directly from verified JSON receipts (`paper/figures/`).
   - Compile `paper/main.tex` via Tectonic (`-X compile`) with zero undefined references/citations, zero missing glyphs, `0.00 pt` overfull/underfull hboxes, running author/ORCID footers, Page-1 "How to Cite" BibTeX box, explicit "Not peer reviewed" & epistemic boundary disclosures, CRediT + AI disclosure, and clean-room `dist/arxiv_submission.tar.gz`.
   - **Visually inspect EVERY rendered PDF page and PNG figure** to catch any layout, clipping, or overlap defects.
5. **Academic Diplomacy & Non-PR Direct LTS Review Reporting (`outreach/`):**
   - Prepare and (when authorized by the owner) file strictly verified, non-duplicate LTS GitHub **Review Report Issues** (`issues/new?template=review-report.yml`) directly under **`0thernes`** (NO PRs to `lefttosolve2/open-math-agents`), plus keep polite scholarly correspondence drafts for original paper/MO authors. NEVER exploit live vulnerabilities or file unverified claims.
6. **16-Layer Provenance & Build Standard v1.2.0 Artifacts:**
   - Full root metadata (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `README.md` with verbatim `#print axioms` drift-checked by CI, `CLAIMS.md`, `LIMITATIONS.md`, `REPLICATION.md`, `CHANGELOG.md`, `ROADMAP.md`, `SECURITY.md`, `SUPPORT.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `THIRD_PARTY_NOTICES.md`, `NOTICE`, `CITATION.cff`, `.zenodo.json`, `codemeta.json`, `did.json`, `llms.txt`, `repo.yaml` schema-validated, `VERSION`, `LICENSE`, `LICENSE-DOCS`, `justfile`, `.gitleaks.toml`, `.github/workflows/ci.yml`, `dist/CHECKSUMS.sha256`, `MANIFEST.sha256`).

## 5. Three Full Hardening Cycles (10-Class Exhaustive Audit)
Execute **3 complete hardening cycles** across every file, line, token, syntax rule, cross-reference, link, axiom, schema, citation, and legal-hygiene rule, logging every finding in `docs/HARDENING_LOG.md` tagged with its exact `R7` class (`bug`, `error`, `issue`, `problem`, `concern`, `dilemma`, `conflict`, `gap`, `hole`, `blindspot`) and resolving all open items until:
- `pytest` passes 100% (falsifiable, negative, property, differential, mutation, schema, citation, axiom-drift, privacy/legal checks).
- `scripts/Audit-Repo.ps1` passes 100%.
- `scripts/check_readme_axioms.py` and `scripts/validate_repo_yaml.py` pass 100%.
- `scripts/verify_all.py` passes 100% end-to-end.
- Clean git commit straight to `main` (`R1`–`R3`).

---

## [OPTIONAL ADDENDUM — PASTE WHEN UPGRADING ANY OF THE 10 EXISTING ANTIGRAVITY THREADS]
> Audit this existing repository end-to-end against the Master Prompt v3.0 standard above:
> 1. Do NOT discard valid existing proofs or theorems — upgrade and harden them.
> 2. Upgrade Lean verification to ALL SIX independent Lean 4.35.0 kernels + live negative tamper gate + statement-fidelity gate + verbatim `AXIOMS_VERBATIM.txt` drift check.
> 3. Fill any missing engines in the 10-engine polyglot + quantum stack (Rust `#![forbid(unsafe_code)]`, Zig, C11+UBSan+fuzzer+mutation, C++20 `constexpr`, NASM x86-64, Eshkol, Moonlab WASM, QGTL C11, pre-registered 64-batch QRNG vs PRNG control, Python differential oracle).
> 4. Enforce legal hygiene (`Alexander Stephen Donahue`, `Independent Researcher, Spokane, WA, USA`, NEVER `"0thernes LLC"`), Build Standard v1.2.0 (`R1`–`R8`, `repo.yaml`, `Audit-Repo.ps1`), Playbook v1.3 16-layer provenance, and polite unsent `outreach/` drafts.
> 5. Recompile the AMS-LaTeX white paper with Tectonic (`0.00 pt` hboxes), visually inspect EVERY PDF page, execute 3 full hardening cycles logging all `R7` findings in `docs/HARDENING_LOG.md`, re-run `pytest` + `verify_all.py`, update `dist/CHECKSUMS.sha256`, and commit cleanly to `main`.
```
