# Clean-Room Replication Guide (`REPLICATION.md`)

All results in this repository and monograph can be replicated end-to-end from a clean checkout.

## Prerequisites
- **Lean 4.35.0** via `elan` (`lean/lean-toolchain` pins `leanprover/lean4:v4.35.0`), with `leanchecker`, `leanchecker-paranoid`, `leanexport`, `con-leche`, `con-ron`, and `nanoda_bin`.
- **Polyglot toolchains:** Rust (`cargo` / `rustc`), Zig (`0.17.0+`), GCC + NASM (`win64` ABI), Node.js (`v22.6+` / `v25+` with native TypeScript stripping), Eshkol (`eshkol-run`), Python `3.11+` (`pytest`, `matplotlib`, `numpy` via `uv`).
- **LaTeX:** Tectonic (`tectonic -X compile`).

## Step-by-Step Verification Commands

```powershell
# 1. All 6 independent Lean 4.35.0 kernels + VerifyAxioms + statement fidelity + negative tamper gate
python scripts/verify_six_kernels.py

# 2. All 8 native polyglot engines + 100k UBSan C11 lexer fuzzer + 100% C11 mutation suite + bit-exact differential oracle
python scripts/run_polyglot_stack.py

# 3. Moonlab WASM + QGTL C11 differential geometry + pre-registered 64-batch QRNG vs PRNG statistical control
python scripts/run_quantum_stack.py

# 4. Live Node.js zero-day replay against verbatim upstream `open-math-agents` (commit 9db3561)
node tests/test_lts_zerodays.mjs

# 5. Regenerate all 4 vector/PNG figures + social preview & compile AMS-LaTeX monograph (0 warnings)
uv run --no-project --with matplotlib --with numpy python scripts/generate_figures.py
cd paper && tectonic -X compile main.tex --outdir build --keep-intermediates

# 6. Full pytest suite + Build Standard v1.2.0 Audit-Repo + schema/axiom drift checks + 3-cycle hardening
pytest tests/test_suite.py -v
pwsh scripts/Audit-Repo.ps1 -Path .
python scripts/validate_repo_yaml.py
python scripts/check_readme_axioms.py
python scripts/harden_3x1000.py

# Or run everything in one command:
python scripts/verify_all.py
```

## Expected Checksums & Receipts
- `results/six_kernel_report.json` — `overall_pass: true`, `total_zero_mathlib_theorems: 89`, `six_kernels_all_pass: true`.
- `results/polyglot_stack_report.json` — `overall_pass: true`, `total_exhaustive_fp_tuples_rust: 20814016`, `all_engines_bit_exact_match: true`.
- `results/quantum_stack_report.json` — `overall_pass: true`, `null_equivalence_retained_alpha_0_05: true`.
- `results/lts_zeroday_poc_report.json` — `status: "PASS"`, `sybil_2handle_paid_unescrowed: 156`.
- `dist/CHECKSUMS.sha256` & `MANIFEST.sha256` — SHA-256 digests of frozen PDF, arXiv tarball, and key verification receipts.

## Independent Replication Log

| Date | Replicator / Host | Scope Verified | Result |
|---|---|---|---|
| 2026-12-07 | Alexander Stephen Donahue (Windows 11 x64, ReFS Dev Drive) | All 6 Lean 4.35.0 kernels + 8 native polyglot engines + 3 quantum/stat suites + live Node.js upstream zero-days + Tectonic PDF (0 warnings) + pytest + Audit-Repo | **PASS (100%)** |
