# Frequently Asked Questions (`docs/faq.md`)

1. **Does this repo claim to use real quantum hardware?**
   No. Moonlab WASM and QGTL C11 are explicitly labeled `numerical_approximation` (IEEE-754 float64), and Tsotchke `quantum_rng` is explicitly labeled `classical_prng_control_not_quantum_hardware`.
2. **Did you submit the outreach reports or exploit Left to Solve live?**
   No. Every zero-day PoC runs strictly offline against a read-only local checkout (`9db3561`), and all outreach dossiers in `outreach/` are unsent drafts awaiting human review.
3. **Why zero Mathlib?**
   Zero Mathlib keeps the exported environment small (`58,620` declarations), eliminates external dependency drift, and enables full verification across all 6 independent Lean 4.35.0 kernels in minutes.
4. **How does `mo-326021` differ from PR #58547?**
   PR #58547 exploited a `c ↔ f` transcription misprint (`detClearedLTS = 0` while true `detClearedStar = -64`). We prove the true universal identity AND uncover genuine pure-integer `(1,1,1,2,-3,-5)` and Eisenstein counterexamples showing the missing projective hypothesis `{c₃ ≠ 0 ∧ c₁ ≠ 0}`.
