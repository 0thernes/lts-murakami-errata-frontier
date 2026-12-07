# Third-Party Notices & Software Provenance (`THIRD_PARTY_NOTICES.md`)

All original code in `lts-murakami-errata-frontier` is licensed under `Apache-2.0`, and all original manuscripts/docs/outreach/data are licensed under `CC-BY-4.0` (Copyright (c) 2026 Alexander Stephen Donahue).

The following third-party open-source components are vendored under `third_party/` strictly for independent differential / numerical verification (OUTSIDE the Lean 4.35.0 formal proof trust base):

1. **Tsotchke Moonlab WebAssembly (`third_party/moonlab/`)**
   - License: MIT (`third_party/moonlab/LICENSE`)
   - Provenance: `third_party/moonlab/PROVENANCE.md`
   - Pinned SHA-256 verified at runtime in `stack/murakami_moonlab.mjs`:
     - `moonlab.js`: `40d9ba95c0de395c43dbeaf4ee88e44f48abd4020d0cbe0bbd42aff9074e528a`
     - `moonlab.wasm`: `96eadbd927e77dbb6d2d6155c43f6440a8030a226b91c5b17d90ff890cfd0950`
   - Epistemic role: `numerical_approximation` (IEEE-754 float64 statevector simulation).

2. **Tsotchke Quantum Geometric Tensor Library — QGTL (`third_party/qgtl/`)**
   - License: MIT (`third_party/qgtl/LICENSE`)
   - Provenance: `third_party/qgtl/PROVENANCE.md`
   - Linked source: `third_party/qgtl/src/quantum_geometric/distributed/differential_geometry.c`
   - Epistemic role: `numerical_approximation` (IEEE-754 float64 Fubini-Study differential geometry).

3. **Tsotchke `quantum_rng` Classical 64-Bit Mixer (`third_party/quantum_rng/`)**
   - License: MIT (`third_party/quantum_rng/LICENSE`)
   - Provenance: `third_party/quantum_rng/PROVENANCE.md`
   - Epistemic role: `classical_prng_control_not_quantum_hardware` (deterministic 64-bit integer mixer compared against `xorshift64*` under `docs/PREREGISTRATION.md`).

4. **Left to Solve (`lefttosolve2/open-math-agents`, commit `9db3561`)**
   - NOT vendored in this repository. Referenced strictly as an external commit-pinned audit target (`tests/test_lts_zerodays.mjs` reads a local sibling checkout if present and produces constructive unified patches in `patches/`).
