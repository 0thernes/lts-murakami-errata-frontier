# Threat Model (`docs/threat-model.md`)

## Assets Protected
1. **Logical Soundness of Formal Claims (`lean/LtsMurakami/`):** Defended against `sorry`, `native_decide`, custom axioms, statement-fidelity drift, and single-kernel bugs by 6 independent Lean 4.35.0 kernels + live negative tamper gate + verbatim axiom drift checks.
2. **Upstream Static Analyzer (`lib/auditstatic.ts`):** Threat = adversarial Lean syntax (`'"'`, `«/-»`, multi-line `→ ↔`, `(True)`, post-colon `∀`) silently disabling static hints. Mitigation = 6-state DFA (`patches/0001-*.patch`), verified by formal proof + 100,000-case UBSan C11 fuzzer (0 misses).
3. **Upstream Point Ledger (`lib/ledgercore.ts`):** Threat = 2-handle Sybil coalition submitting false reductions under handle `A` and claiming immediate unescrowed step-disproof points under handle `B`. Mitigation = Conservation Escrow (`bounty <= penalty`, `patches/0002-*.patch`), formally proved Sybil-resistant for arbitrary finite campaigns.
4. **Repository Supply-Chain & Secrets Hygiene:** Zero third-party Rust crates, pinned SHA-256 Moonlab WASM binaries, `.gitleaks.toml` secret rules, and zero-PII/zero-credential commit discipline.
