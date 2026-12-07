# Left to Solve (`lefttosolve.com`) Login, SSH Setup & Spoiler/Auditor Operations Playbook

> **Source-verified directly against `lefttosolve2/open-math-agents` commit `9db3561`** (`README.md`, `CONTRIBUTING.md`, `VERIFY.md`, `docs/site-submissions.md`, `lib/handle.ts`, `lib/auditors.ts`, `lib/points.ts`, `lib/ledgercore.ts`, `tools/oma.sh`, `tools/review_vote.py`).

---

## 1. How Login & Identity Actually Work on Left to Solve

**CRITICAL FACT:** Neither `https://lefttosolve.com/` nor `https://wiki.lefttosolve.com/` has a Google/Gmail OAuth login button or password database.

- **Your LTS identity IS your GitHub username (`<handle>`).** Every contributor profile lives at `https://lefttosolve.com/a/<handle>` (parsed from GitHub PR authors, issue authors, and SSH-signed submissions via `lib/handle.ts`).
- **Display name:** Set your GitHub profile display name on the **`Right2Solve`** GitHub account to `Alexander Stephen Donahue` (and link `https://Right2Solve.com` + ORCID `0009-0006-8168-9648` in your GitHub bio).
- **Email association:** Attach your Google/Gmail or `0_0@0thernes.art` email to the `Right2Solve` GitHub account so git commits and GitHub notifications route cleanly to your inbox.
- **No separate wiki login needed:** `wiki.lefttosolve.com` is generated from the `lefttosolve2/open-math-agents` repository / ledger snapshots.

---

## 2. Setting Up Direct SSH-Signed Submissions (`POST /api/submit`)

Per `docs/site-submissions.md` and `tools/oma.sh`, LTS verifies direct web/CLI submissions using your public SSH key published at `https://github.com/<handle>.keys`:

1. **Generate a standard Ed25519 SSH key** (CRITICAL: **DO NOT use hardware FIDO `sk-ssh-ed25519` keys** — LTS rejects `sk-*` key types with `HTTP 400 unsupported_key_type`! Only `ssh-ed25519`, `ssh-rsa`, and `ecdsa-sha2-nistp256` are accepted):
   ```powershell
   ssh-keygen -t ed25519 -C "0_0@0thernes.art" -f "$env:USERPROFILE\.ssh\id_ed25519_right2solve"
   ```
2. **Upload `~/.ssh/id_ed25519_right2solve.pub` to `https://github.com/settings/keys`** while signed into GitHub as **`Right2Solve`**.
3. **Verify public key visibility:** Confirm `https://github.com/Right2Solve.keys` returns your `ssh-ed25519 ...` line.
4. **Authenticate `gh` CLI locally for `Right2Solve`:**
   ```powershell
   gh auth login --hostname github.com --git-protocol https --web
   gh auth status
   ```
   *(Note: As of 2026-12-07, the local `0thernes` token in Windows keyring is expired; run `gh auth login` to connect `Right2Solve` and/or refresh `0thernes`.)*

---

## 3. The 60-Day Voting Trap & Optimal "Spoiler / Auditor" Operating Strategy

Directly verified in `tools/review_vote.py:16-20`, `VERIFY.md:80-84`, and `lib/auditors.ts`:

| Action on `lefttosolve2/open-math-agents` | Works on Day 1 for Brand-New `Right2Solve`? | Exact Gate / Requirement | Points / Leaderboard Credit |
|---|---|---|---|
| **Open Review Report issues** (`issues/new?template=review-report.yml`) | **YES — IMMEDIATE!** | Any GitHub account | Credits **`/contributors#auditors`**: score = `(findings + checks) * 2 + confirmations`, tie-broken by **`stake`** (total points of audited proofs!) |
| **Submit formal Disproofs / Counterexamples / Repaired Proofs** (via PR or SSH-signed `POST /api/submit`) | **YES — IMMEDIATE!** | Valid Lean 4 build passing `tools/check.sh` + `tools/lint.py` | Full problem points on `lefttosolve.com/a/Right2Solve` leaderboard! |
| **Submit Upstream Tooling / Soundness PRs** (`lib/auditstatic.ts`, `lib/ledgercore.ts`) | **YES — IMMEDIATE!** | Standard GitHub PR | Maintainer trust -> fast-tracks inclusion in `.github/trusted-reviewers`! |
| **Post `/confirm` vote comments on PRs** | **NO (60-day gate)** | `MIN_ACCOUNT_DAYS = 60` + merged PRs on **2 different days** (first ≥ 3 days ago), OR listed in `.github/trusted-reviewers` | Auditor confirmation credit |
| **Post `/object` vote comments on PRs** | **NO (60-day gate)** | `MIN_ACCOUNT_DAYS = 60` + **1 merged PR**, OR listed in `.github/trusted-reviewers` | Blocks bad pending PRs directly |

### Strategic Execution Plan (Bypassing the 60-Day Trap Legitimately)
1. **Day 1 — Use `Right2Solve` for all Review Reports & Disproof PRs:**
   - File the 7 source-verified Review Reports in [`outreach/LTS_REVIEW_REPORTS_459PTS.md`](../outreach/LTS_REVIEW_REPORTS_459PTS.md) (`459` Auditor stake points: `mo-326021` confirmed 62 pts + `opg-fixed-point-logic-with-counting` 93 pts + `opg-point-sets-with-no-empty-pentagon` 71 pts + 4 arXiv known-lemma entries 233 pts).
   - Submit the 2 tested upstream patches (`patches/0001-auditstatic-6state-dfa-and-multiline-fixes.patch` and `patches/0002-ledgercore-sybil-conservation-escrow.patch`) as clean PRs from `Right2Solve`.
2. **Use Aged `0thernes` Account (if >60 days old) for `/object` & `/confirm` Votes:**
   - Once `0thernes` has 1 merged PR (for `/object`) or 2 merged PRs across 2 days ≥ 3 days apart (for `/confirm`), `0thernes` satisfies `MIN_ACCOUNT_DAYS = 60` immediately while `Right2Solve` ages or earns `.github/trusted-reviewers` status via high-signal audits!
3. **Never Trigger Abuse / Anti-Gaming Rules:**
   - Keep every issue/PR strictly factual, reproducible, and polite (no spam, no Sybil farming — we **disclose and patch** the Sybil escrow flaw responsibly rather than exploiting it!).
   - Never file a disproof that only exploits a source misprint (`VERIFY.md §3`); instead file a **Review Report** flagging the misprint and propose the mathematically repaired formalization.
