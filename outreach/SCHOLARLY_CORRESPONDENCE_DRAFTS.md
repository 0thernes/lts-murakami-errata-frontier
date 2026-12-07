# Polite Scholarly Correspondence Drafts (`outreach/SCHOLARLY_CORRESPONDENCE_DRAFTS.md`)

> **UNSENT DRAFTS ONLY — FOR HUMAN REVIEW BEFORE SENDING.**
> Author: Alexander Stephen Donahue (ORCID `0009-0006-8168-9648`, `0_0@0thernes.art`, Independent Researcher, Spokane, WA, USA).

---

## Draft 1 — To Daniil Rudenko (Author of MathOverflow #326021)

**Subject:** Machine-Checked Lean 4 Proof & Projective Boundary Clarification for MathOverflow #326021 (Murakami–Ushijima Determinant)

Dear Professor Rudenko,

I am writing with a brief algebraic and formal-verification note concerning your 2019 MathOverflow question #326021 (*"How to prove it? I was able only to verify it in Maple"*), linking the vanishing of the 4×4 Murakami–Ushijima hyperbolic tetrahedron Gram determinant to a nonzero double root of the associated cubic-times-$t$ polynomial $P(t)$.

During an audit of automated Lean 4 formalizations drawn from MathOverflow, we noticed two subtle points that may be of interest:

1. **Gram-matrix edge transposition (`a₃ ↔ a₆`):** In the transcribed 4×4 matrix in the post, entries $a_3$ and $a_6$ (our $c$ and $f$) appear swapped relative to the dual-tetrahedron face-incidence convention of Murakami & Ushijima (*J. Geom.* 83, 2005, `math/0402087`). With the corrected face-incidence matrix $G^\star$, we proved the exact denominator-cleared discriminant identity
   $$\Delta(Q) = c_2^2 - 4 c_3 c_1 = (abcdef)^2 \det(2 G^\star)$$
   in zero-Mathlib Lean 4.35.0 (`LtsMurakami.MurakamiUshijima.murakami_ushijima_universal_discriminant_int`), independently cross-checked across six Lean kernels and eight native arithmetic engines without relying on Maple.
2. **Projective boundary counterexamples even after fixing $G^\star$:** On the affine torus $(\mathbb{C}^\times)^6$, $\det(2 G^\star) = 0$ is necessary for a nonzero double root, but sufficiency requires $c_3 \neq 0$ and $c_1 \neq 0$. At the pure-integer point $(a,b,c,d,e,f) = (1,1,1,2,-3,-5)$, $\det(2 G^\star) = 0$ while $P(t) = 1440\,t$ has no nonzero roots (the double root escapes to $\infty \in \mathbb{P}^1$); over $\mathbb{Z}[\sqrt{-3}]$, $(1,1,1,\sqrt{-3},\sqrt{-3},\sqrt{-3})$ yields $P(t) = -16\,t^3$ (triple root at $0$). On the open locus $\{c_3 \neq 0 \wedge c_1 \neq 0\}$, the biconditional holds with explicit nonzero double root $t = -c_2/(2 c_3)$.

All formal Lean 4 proofs and our companion preprint are openly available under Apache-2.0 / CC-BY-4.0. I would be glad to share the PDF or repository link if helpful, and thank you for posing such an illuminating problem.

Best regards,
Alexander Stephen Donahue
Independent Researcher, Spokane, WA, USA
ORCID: `0009-0006-8168-9648` | `0_0@0thernes.art`

---

## Draft 2 — To Professors Jun Murakami & Akira Ushijima (*J. Geom.* 83, 2005)

**Subject:** Machine-Checked Lean 4 Formalization & Finite-Field Boundary Census of the Murakami–Ushijima Tetrahedron Gram Determinant

Dear Professors Murakami and Ushijima,

We recently completed a zero-Mathlib Lean 4.35.0 formalization of the denominator-cleared 4×4 Gram-discriminant identity underlying your 2005 *Journal of Geometry* paper (*"A volume formula for hyperbolic tetrahedra in terms of edge lengths"*, `math/0402087`), together with an exhaustive finite-field census of the projective boundary locus $\{c_3 = 0 \text{ or } c_1 = 0\} \cap \{\det(2 G^\star) = 0\}$ over $(\mathbb{F}_p^\times)^6$ for primes $p \in \{3, 5, 7, 11, 13, 17\}$ (spanning over 20.8 million tuples, verified differentially in Safe Rust, Zig, ISO C11, C++20, and x86-64 Assembly).

One finite-field phenomenon that emerged from the census is that the projective boundary is completely empty for $p = 3$ ($0$ of $56$ singular points) and $p = 5$ ($0$ of $1{,}432$ singular points), and first emerges at $p = 7$ ($128$ at $\infty$ and $128$ at $0$ out of $7{,}768$ singular points, witnessed by $(1,1,1,2,2,2)$ since $2^2 \equiv -3 \pmod 7$), reflecting the quadratic residue condition $(-3/p) = +1$ linked to the Eisenstein collapse $(1,1,1,\sqrt{-3},\sqrt{-3},\sqrt{-3})$.

We are glad to share our open-access preprint and Lean 4 repository upon request.

Respectfully yours,
Alexander Stephen Donahue
Independent Researcher, Spokane, WA, USA
ORCID: `0009-0006-8168-9648` | `0_0@0thernes.art`

---

## Draft 3 — To the Maintainers of Left to Solve (`lefttosolve2/open-math-agents`)

**Subject:** Constructive Audit Package: `mo-326021` Erratum, 6 Pending-Catalogue Literature Classifications (459 Stake Pts), and Tested Patches for `lib/auditstatic.ts` & `lib/ledgercore.ts`

Hello Left to Solve maintainers,

Thank you for building and openly publishing `lefttosolve2/open-math-agents` (we audited commit `9db3561`). As part of an independent formal-verification and auditing effort (`0thernes` / `Right2Solve.com`), we prepared a constructive package of reproducible findings and ready-to-apply patches:

1. **Confirmed-proof erratum (`mo-326021`, PR #58547, 62 pts):** `statements/mo-326021.lean` inherited an `a₃ ↔ a₆` Gram-matrix misprint from MathOverflow #326021; PR #58547's disproof witness `(1,1,1,-1,2,2)` exploits only that misprint (`detClearedLTS = 0` vs true `detClearedStar = -64`), which falls under `VERIFY.md §3`. We provide both a zero-Mathlib Lean 4 proof of the true universal identity and genuine pure-integer / Eisenstein counterexamples showing the exact projective hypothesis `{c₃ ≠ 0 ∧ c₁ ≠ 0}` needed for the repaired statement.
2. **Six pending entries already resolved in published literature (397 pts):** `opg-fixed-point-logic-with-counting` (Anderson–Dawar–Holm, *LICS 2013* / *ACM TOCL* 2015, 93 pts), `opg-point-sets-with-no-empty-pentagon` (Cibulka–Kynčl–Valtr, *SoCG 2013*, 71 pts), `arxiv-2601.07453` (60 pts), `arxiv-2509.03045` (60 pts), `arxiv-2207.08322` (57 pts, plus characteristic-2 omission), and `arxiv-1805.09873` (56 pts).
3. **Two tested upstream patches (`patches/0001-*.patch`, `patches/0002-*.patch`):**
   - `lib/auditstatic.ts`: Adds char-literal and guillemet states to `splitLean`, fixes multi-line `arrowIffTrap`, parenthesized `(True)`, and post-colon unused `∀` binders (reproduced live against `9db3561` in `tests/test_lts_zerodays.mjs` and verified across 100,000 UBSan C11 fuzz cases).
   - `lib/ledgercore.ts`: Adds conservation-preserving step-refutation escrow (`bounty <= penalty`), neutralizing the live 2-handle Sybil step-refutation drain (`156` unescrowed pts extracted from a `105`-pt target without closing it) while keeping honest external refuter bounties strictly positive.

We are filing the catalogue findings through your official GitHub Review Report issue template (`review-report.yml`) under handle `0thernes` and are happy to share the full patch bundles directly if useful.

Best regards,
Alexander Stephen Donahue (`0thernes` / `Right2Solve.com`)
ORCID: `0009-0006-8168-9648` | `0_0@0thernes.art`
