# Architecture (`docs/ARCHITECTURE.md`)

```text
lts-murakami-errata-frontier/
├── lean/                      # Zero-Mathlib Lean 4.35.0 formal core (89 theorems, 6/6 kernels)
│   ├── LtsMurakami/           # 5 frontier modules + NonVacuity + AdversarialTests
│   ├── Challenge.lean         # Formal challenge signatures (intentionally sorry-bearing)
│   ├── Solution.lean          # Verified proofs matching Challenge.lean
│   ├── PalomarChallenge.lean  # Unified 5-link challenge harness
│   ├── PalomarSolution.lean   # Verified 5-link proof target audited by all 6 kernels
│   └── VerifyAxioms.lean      # Exhaustive #print axioms audit (52 theorems -> AXIOMS_VERBATIM.txt)
├── rust/                      # Safe Rust (#![forbid(unsafe_code)]) exact oracle (20.8M F_p* tuples)
├── zig/                       # Zig 0.17.0 exact oracle + unit tests
├── c/                         # ISO C11 + UBSan exact oracle + 100k lexer fuzzer + 8-mutant suite
├── cpp/                       # ISO C++20 constexpr static_assert compile-time proofs
├── asm/                       # Hand-written NASM x86-64 (win64 ABI) assembly oracle
├── eshkol/                    # Eshkol exact integer verifier
├── stack/                     # Moonlab WASM, QGTL C11 geometry, 64-batch QRNG vs PRNG control
├── third_party/               # Unmodified MIT vendored Moonlab, QGTL, quantum_rng
├── patches/                   # Unified upstream patches for lib/auditstatic.ts & lib/ledgercore.ts
├── outreach/                  # Unsent GitHub Review Reports (459 pts) & academic letters
├── paper/                     # AMS-LaTeX monograph (main.tex, refs.bib, 4 vector PDF+PNG figures)
├── dist/                      # Frozen monograph PDF, arXiv tarball, SHA-256 checksums
├── tests/                     # Live Node.js zero-day replay & pytest full verification suite
├── scripts/                   # 6-kernel, polyglot, quantum, figure, audit, and 3-cycle hardener
└── docs/                      # Playbook, tech-debt triage, Master Prompt v3, ADRs, run logs
```

## Trust Boundaries
1. **Formal Proof Trust Base (Smallest Possible):** Lean 4.35.0 `Init` + `lean/LtsMurakami/`, verified independently by `lean --wfail`, `leanchecker --fresh`, `leanchecker-paranoid --fresh`, `con-leche --verified`, `con-ron --verified`, and `nanoda_bin`.
2. **External Exact Differential Oracles (Outside Lean Trust Base):** Safe Rust, Zig, ISO C11 (UBSan + fuzzer + mutation), ISO C++20 `constexpr`, NASM x86-64 Assembly, Eshkol, and Python.
3. **Numerical & Statistical Verification (Outside Lean Trust Base):** Moonlab WASM & QGTL C11 (`numerical_approximation`), and 64-batch Tsotchke mixer vs `xorshift64*` (`classical_prng_control_not_quantum_hardware`).
