# ADR 0001: Sovereign Zero-Mathlib 6-Kernel + 10-Engine Architecture

- **Status:** Accepted (2026-12-07)
- **Author:** Alexander Stephen Donahue (ORCID `0009-0006-8168-9648`)

## Context
Large Mathlib dependencies introduce >100k transitive declarations, slow independent kernel re-checking (`leanchecker-paranoid`, `con-leche`, `con-ron`, `nanoda_bin`), and obscure exact axiom footprints. Meanwhile, automated formalization platforms suffer from statement-transcription defects, static-analysis lexer desynchronization, and incentive-ledger gaming outside the Lean kernel.

## Decision
1. **Zero-Mathlib Sovereign Core (`lean/LtsMurakami/`):** All five frontier modules depend solely on Lean 4.35.0 `Init`, keeping the exported proof graph compact (`58,620` declarations verified in `con-leche`/`con-ron`, `60,079` in `nanoda_bin`) and independently verifiable across all 6 Lean 4.35.0 kernels in minutes.
2. **Strict Trust-Base Separation:** All 8 native polyglot engines (Rust, Zig, C11+UBSan+fuzzer+mutation, C++20 `constexpr`, NASM x86-64, Eshkol, Python), live Node.js upstream replays, and 3 numerical/statistical suites (Moonlab WASM, QGTL C11, 64-batch QRNG vs PRNG control) are labeled strictly OUTSIDE the Lean proof trust base.
3. **Constructive Remediation:** Every audited flaw is paired with a formally verified theorem, a live reproducible test, and a ready-to-apply upstream unified patch (`patches/`).

## Consequences
- 100% reproducible, zero-download-dependency formal core.
- Clear epistemic boundaries preventing any conflation between machine-checked theorems, exact finite-domain checks, and floating-point / Monte Carlo simulations.
