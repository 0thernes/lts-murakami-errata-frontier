# Constructive Outreach & Upstream Remediation Dossiers (`outreach/`)

> **Note on Submission Channel:** Per owner instructions, **zero pull requests** are filed on `lefttosolve2/open-math-agents`. Verified, non-duplicate catalogue errata are filed directly via Left to Solve's official non-PR **Review Report Issue** channel (`issues/new?template=review-report.yml`) under GitHub & LTS handle **`0thernes`** (`https://lefttosolve.com/a/0thernes`), authored by **Alexander Stephen Donahue** (ORCID `0009-0006-8168-9648`, `0_0@0thernes.art`). Live filed issue URLs are tracked in [`OUTREACH_MANIFEST.json`](OUTREACH_MANIFEST.json). Scholarly email drafts remain unsent for manual review.

## Summary of Audited Targets & Auditor-Track Stake

All targets are pinned to `lefttosolve2/open-math-agents` commit `9db3561` (audited 2026-12-07) and verified to have **zero overlap** with prior 0thernes / Right2Solve errata suites.

| # | Target ID | LTS Status | PR / Author | Stake Pts | Defect Class (R7) | Recommended Action |
|---|---|---|---|---:|---|---|
| 1 | `mo-326021` | **confirmed** (2026-12-03) | PR #58547 (`@marcusbuffett`) | 62 | `error` | **Impeach / Revoke confirmation** (`VERIFY.md §3`: `c ↔ f` Gram-matrix misprint); replace with repaired projective statement + universal identity proof |
| 2 | `opg-fixed-point-logic-with-counting` | pending | PR #179213 (`@xor2k`) | 93 | `gap` | **Downgrade to `known`** (already proved by Anderson, Dawar & Holm, *LICS 2013* / *ACM TOCL* 2015) |
| 3 | `opg-point-sets-with-no-empty-pentagon` | pending | PR #142357 (`@dogaozden`) | 71 | `gap` | **Downgrade to `known`** (proof header cites Cibulka, Kynčl & Valtr, *SoCG 2013*) |
| 4 | `arxiv-2601.07453` | pending | PR #207202 (`@faddat`) | 60 | `issue` | **Downgrade to `known`** (Gubinelli & Sanjay App. Lemma C.1 — classical Gaussian Fourier transform, 25 lines via Mathlib) |
| 5 | `arxiv-2509.03045` | pending | PR #207378 (`@faddat`) | 60 | `issue` | **Downgrade to `known`** (Imbert Prop. 14 — 16-line elementary square-completion identity) |
| 6 | `arxiv-2207.08322` | pending | PR #207252 (`@faddat`) | 57 | `hole` | **Downgrade to `known`** (Cojocaru & Meyer Lemma `class-tr-0-sizes`, also omits `p = 2` which we resolve in `GL2TraceFibers.lean`) |
| 7 | `arxiv-1805.09873` | pending | PR #207077 (`@DanielZagaynov`) | 56 | `issue` | **Downgrade to `known`** (Doss Prop. 1 — classical Hilbert-space projection onto closed convex cone) |
| **Total** | **7 Catalogue Targets** | **1 confirmed + 6 pending** | — | **459** | — | Ready-to-file via `issues/new?template=review-report.yml` |

## Upstream Tooling & Mechanism-Design Patches

| Patch File | Target File (commit `9db3561`) | Defect Class (R7) | Summary |
|---|---|---|---|
| `patches/0001-auditstatic-6state-dfa-and-multiline-fixes.patch` | `lib/auditstatic.ts` | `bug` | Fixes 5 deterministic bypasses (`'"'` char-quote swallow, `«/-»` guillemet comment desync, multi-line `P →\n Q ↔ R`, parenthesized `(True)`, post-colon unused `∀ (n : ℕ)`) |
| `patches/0002-ledgercore-sybil-conservation-escrow.patch` | `lib/ledgercore.ts` | `blindspot` | Enforces Conservation Escrow (`bounty <= penalty`), neutralizing the 2-handle Sybil step-refutation point-drain (`156` unescrowed pts from a `105`-pt target in live `computeWorld` replay) |

## Files in This Directory

- [`OUTREACH_MANIFEST.json`](OUTREACH_MANIFEST.json) — Machine-readable manifest of all 7 catalogue reports, 2 infrastructure patches, and 3 scholarly correspondence drafts.
- [`LTS_REVIEW_REPORTS_459PTS.md`](LTS_REVIEW_REPORTS_459PTS.md) — Exact copy-paste-ready GitHub Review Report forms (`review-report.yml`) for the 7 primary monograph targets (`459` Auditor-Track stake points) plus the expanded 8-target verbatim audit batch (`+767` pts = `1,226` total Auditor-Track stake points) and non-PR upstream soundness notes.
- [`SCHOLARLY_CORRESPONDENCE_DRAFTS.md`](SCHOLARLY_CORRESPONDENCE_DRAFTS.md) — Polite, constructive academic correspondence drafts addressed to Daniil Rudenko (MathOverflow #326021 author), Jun Murakami & Akira Ushijima (*J. Geom.* 83, 2005), and the Left to Solve maintainers.

## Live Non-PR Submissions Filed Under `0thernes` (2026-12-07; 0 PRs, 0 Duplicates)

- **Repository Created:** `https://github.com/0thernes/lts-murakami-errata-frontier` (preserving existing `https://github.com/0thernes/Right2Solve`)
- **Review Report Issue `#221431` (`arxiv-2302.14043`, PR `#207200`, 59 pts):** `https://github.com/lefttosolve2/open-math-agents/issues/221431`
- **Review Report Issue `#221457` (`arxiv-2009.04606`, PR `#206994`, 57 pts):** `https://github.com/lefttosolve2/open-math-agents/issues/221457`
- **Infrastructure Soundness Issue `#221445` (`lib/auditstatic.ts`, 5 bypasses + 6-state DFA patch):** `https://github.com/lefttosolve2/open-math-agents/issues/221445`
- **Mechanism-Design Issue `#221450` (`lib/ledgercore.ts`, 2-handle Sybil drain + Conservation Escrow patch):** `https://github.com/lefttosolve2/open-math-agents/issues/221450`
- **Constructive Technical Comment on `#173862` (`mo-326021`):** `https://github.com/lefttosolve2/open-math-agents/issues/173862#issuecomment-7482384434` (contributing our 6-kernel Lean 4 universal proof + unreported pure-integer `(1,1,1,2,-3,-5)` and Eisenstein projective-boundary counterexamples)
