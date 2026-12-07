# Verification Run Log (`docs/run-log.md`)

| Date (UTC) | Command / Gate | Result | Artifact Receipt |
|---|---|---|---|
| 2026-12-07 | `python scripts/verify_six_kernels.py` | **PASS** (6/6 Lean 4.35.0 kernels, 89 theorems, 52 audited, 0 banned, tamper rc=1) | `results/six_kernel_report.json` |
| 2026-12-07 | `python scripts/run_polyglot_stack.py` | **PASS** (8/8 native engines bit-exact, 20,814,016 `F_p*` tuples, 100k fuzz 0 misses, 8/8 mutants killed) | `results/polyglot_stack_report.json` |
| 2026-12-07 | `python scripts/run_quantum_stack.py` | **PASS** (Moonlab `4.996e-16`, QGTL `4.441e-16`, 64-batch QRNG vs PRNG `p_Holm=1.000`) | `results/quantum_stack_report.json` |
| 2026-12-07 | `node tests/test_lts_zerodays.mjs` | **PASS** (5/5 `auditstatic` bypasses live + 156 vs 105 `computeWorld` Sybil drain live) | `results/lts_zeroday_poc_report.json` |
| 2026-12-07 | `tectonic -X compile main.tex --outdir build` | **PASS** (11 pages, 0 warnings, 0.00 pt overfull hboxes, visually verified) | `dist/Donahue_2026_lts_murakami_errata_frontier.pdf` |
| 2026-12-07 | Live GitHub non-PR submissions (`0thernes`, 0 PRs, 0 duplicates across 24 targets) | **PASS** (`0thernes/lts-murakami-errata-frontier` created; `#221431`, `#221457`, `#221445`, `#221450`, `#173862#issuecomment-7482384434`) | `outreach/OUTREACH_MANIFEST.json` |
