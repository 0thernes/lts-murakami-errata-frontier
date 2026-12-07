# Contributing (`CONTRIBUTING.md`)

Contributions that strengthen mathematical proofs, expand finite-field verification ranges, or add independent verification kernels are welcome.

## Standards
- All Lean 4 proof modules MUST build cleanly under `lake build --wfail` (Lean 4.35.0, zero Mathlib, zero `sorry`, zero `native_decide`, zero custom axioms) and pass `scripts/verify_six_kernels.py`.
- All code is contributed under `Apache-2.0`; all documentation, figures, and manuscript text under `CC-BY-4.0`.
- Follow Build Standard v1.2.0 (`AGENTS.md`): zero fabricated numbers (`R5`–`R6`), 10-class defect taxonomy (`R7`), and polite academic outreach (`outreach/`).
