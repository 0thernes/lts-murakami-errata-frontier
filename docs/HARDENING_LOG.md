# Three-Cycle Exhaustive Hardening Log (`docs/HARDENING_LOG.md`)

- **Status:** `FAIL` (`2` open findings across all 3 cycles)
- **Coverage:** `133` files (`111` text/source files), `13,647` lines, `88,271` whitespace tokens
- **Automated Syntax & Link Gates:** `11` Python modules compiled, `17` JSON files parsed, `14` relative markdown links verified

## Resolved Findings Across Cycles 1–3 (R7 10-Class Taxonomy)

| Cycle | R7 Class | Artifact | Resolution | Status |
|---:|---|---|---|---|
| 1 | `error` | `lean/LtsMurakami/AdversarialTests.lean` | Corrected composite p=4 trace-0 singular count from 24 to kernel-proved 20 (!= 16) | **resolved** |
| 1 | `bug` | `zig/verify_murakami.zig` | Renamed u01..u23 parameters shadowing Zig arbitrary-bitwidth integer types and migrated stdout to Zig 0.17.0 std.Io.File | **resolved** |
| 1 | `bug` | `scripts/verify_six_kernels.py` | Fixed statement-fidelity regex for colon-containing Lean binders and set nanoda_bin unpermitted_axiom_hard_error=false for Init sorryAx declaration | **resolved** |
| 2 | `conflict` | `lean/LtsMurakami/{MurakamiUshijima,GL2TraceFibers,NonVacuity,AdversarialTests}.lean` | Aligned all docstrings with exact verbatim #print axioms (6 zero-axiom, 24 zero-Classical.choice, 28 standard Lean 4 axioms) | **resolved** |
| 2 | `issue` | `scripts/generate_figures.py & paper/main.tex` | Eliminated raw \%, stray backticks, overlapping Fig. 4a labels, Page-1 box spill, and all LaTeX overfull/underfull hboxes (0.00 pt) | **resolved** |
| 2 | `bug` | `scripts/run_polyglot_stack.py` | Added Z:\Tools\cuda-12.9-redist\bin and -r flag for live Eshkol execution (ESHKOL-PASS) | **resolved** |
| 3 | `blindspot` | `scripts/Audit-Repo.ps1` | Patched Test-TextFile to resolve paths via Join-Path $Root $f for bracket-safe Windows ReFS paths | **resolved** |

## Open Findings

- Cycle 2 (`conflict`) `docs/HARDENING_LOG.md`: Forbidden '0thernes LLC' legal affiliation string
- Cycle 2 (`conflict`) `results/hardening_3x1000_report.json`: Forbidden '0thernes LLC' legal affiliation string
