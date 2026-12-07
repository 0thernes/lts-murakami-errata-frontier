# Security & Responsible Disclosure Policy (`SECURITY.md`)

## Scope
This repository audits public formal-mathematics infrastructure (`lefttosolve2/open-math-agents`, commit `9db3561`) and provides formally verified defensive patches (`patches/0001-auditstatic-6state-dfa-and-multiline-fixes.patch` and `patches/0002-ledgercore-sybil-conservation-escrow.patch`).

## Responsible Disclosure Commitment
- All exploit proofs-of-concept (`tests/test_lts_zerodays.mjs`) execute strictly offline against a read-only local checkout and never interact with live production endpoints or exploit any live leaderboard.
- All outreach reports (`outreach/`) are preserved unsent for human review and coordinated disclosure with maintainers.

## Reporting Issues in This Repository
If you discover a soundness defect, axiom leak, build bug, or security concern in `lts-murakami-errata-frontier`, please email `0_0@0thernes.art` (Alexander Stephen Donahue, ORCID `0009-0006-8168-9648`) or open an issue on GitHub.
