# Pre-Registration Protocol: 64-Batch Paired Mixer vs PRNG Control (`docs/PREREGISTRATION.md`)

- **Date Locked:** 2026-12-07 (locked prior to running `scripts/run_quantum_stack.py`)
- **Author:** Alexander Stephen Donahue (ORCID `0009-0006-8168-9648`)
- **Epistemic Classification:** `classical_prng_control_not_quantum_hardware`

## 1. Purpose & Honest Scope
The vendored MIT component `third_party/quantum_rng` (Tsotchke `quantum_rng`) uses physics-themed constant names (`QRNG_PLANCK`, `QRNG_HEISENBERG`, `hadamard_mix`), but is mathematically a deterministic 64-bit classical integer mixer. We pre-register a paired Monte Carlo equivalence test against a standard deterministic PRNG (`xorshift64*`) to verify that neither generator introduces systematic bias when sampling finite-field Murakami–Ushijima tetrahedron parameters.

## 2. Primary Hypothesis
- **$H_0$ (Null of Equivalence):** There is no statistically significant difference in estimated $(\mathbb{F}_{11}^\times)^6$ Murakami–Ushijima Gram-singularity density between `quantum_rng` (`hadamard_mix`) and `xorshift64*`, nor between either generator and the exact closed-form exhaustive density $106{,}872 / 1{,}000{,}000 = 0.106872$.
- **Significance Threshold:** $\alpha = 0.05$ after **Holm–Bonferroni** family-wise error correction across all 3 comparisons (`qrng vs prng`, `qrng vs exact`, `prng vs exact`).

## 3. Fixed Design & Seeds
- **Batches:** $B = 64$ paired batches.
- **Trials per Batch:** $T = 10{,}000$ independent 6-tuples $(a,b,c,d,e,f) \in (\mathbb{F}_{11}^\times)^6$ per generator ($640{,}000$ trials per generator; $1{,}280{,}000$ total).
- **Secondary Invariant Stress Check:** Every trial simultaneously evaluates Theorem 1A (`muDisc == detClearedStar`) on a random tuple in $[-2, 2]^6$; expected violations $= 0$.
- **Fixed Seeds:**
  - Tsotchke mixer seed bytes: `"MURAKAMI20261207"` via `absorb_seed` (with Known-Answer Tests `splitmix64(1) == 0x6b6a95bfe299a90e` and `hadamard_mix(1) == 0x7590e4342b418e25`).
  - `xorshift64*` seed: `0x20261207DEADBEEF`.
- **Non-Parametric Test Battery:**
  - Two-sided paired sign-flip permutation test ($10{,}000$ resamples, fixed seeds `20261207`..`20261209`).
  - Holm–Bonferroni adjusted $p$-values.
  - Non-parametric bootstrap 95% confidence interval ($10{,}000$ resamples, seed `20261208`) for paired mean difference.
  - Cliff's $\delta$ non-parametric effect size.

## 4. Reporting Rule
All raw 64-batch counts, adjusted $p$-values, Cliff's $\delta$, and bootstrap 95% CIs are written verbatim to `results/qrng_statistical_report.json` regardless of outcome.
