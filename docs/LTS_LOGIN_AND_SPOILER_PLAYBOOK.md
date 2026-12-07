# Left to Solve (`lefttosolve.com`) Login, SSH Setup & Spoiler/Auditor Operations Playbook

> **Source-verified directly against `lefttosolve2/open-math-agents` commit `9db3561`** (`README.md`, `CONTRIBUTING.md`, `VERIFY.md`, `docs/site-submissions.md`, `lib/handle.ts`, `lib/auditors.ts`, `lib/points.ts`, `lib/ledgercore.ts`, `tools/oma.sh`, `tools/review_vote.py`) **and live-inspected on `lefttosolve.com` + `github.com` on 2026-12-07.**

---

## 1. How Login & Identity Actually Work on Left to Solve

**CRITICAL LIVE-VERIFIED FACT:** Neither `https://lefttosolve.com/` nor `https://wiki.lefttosolve.com/` has a Google/Gmail OAuth login button, password database, or in-browser account creation form.

- **Your LTS identity IS your existing GitHub username: `0thernes`.** Every contributor profile lives at **`https://lefttosolve.com/a/0thernes`** (verified live HTTP `200`, `@0thernes · Left to Solve`, parsed from GitHub issue/PR authors and SSH-signed submissions via `lib/handle.ts`).
- **NO separate `Right2Solve` GitHub profile:** All repositories live under **`https://github.com/0thernes`** — the umbrella portal repository is **`https://github.com/0thernes/Right2Solve`** (`0thernes/right2solve`) and this dedicated monograph repository is **`https://github.com/0thernes/lts-murakami-errata-frontier`**.
- **Legal authorship on papers / copyright:** Always use **`Alexander Stephen Donahue`** (`Independent Researcher, Spokane, WA, USA`, ORCID `0009-0006-8168-9648`, `0_0@0thernes.art`) — never attribute authorship or copyright to an LLC corporate entity.
- **Direct website submission routes verified live (2026-12-07):**
  - `https://lefttosolve.com/submit` returns **HTTP 404** (submissions are via API/SSH or GitHub).
  - `https://lefttosolve.com/review` has **zero in-browser forms**; every `report` / `confirm` button routes directly to **`https://github.com/lefttosolve2/open-math-agents/issues/new?template=review-report.yml&...`** (GitHub Issues — **no PRs required!**).
  - `wiki.lefttosolve.com` is generated from `lefttosolve2/open-math-agents` repository/ledger snapshots (no separate login).

---

## 2. Setting Up Direct SSH-Signed Submissions (`POST /api/submit`) for `0thernes`

Per `docs/site-submissions.md` and `tools/oma.sh`, LTS verifies direct API/CLI submissions using your public SSH key published at **`https://github.com/0thernes.keys`** (verified live on 2026-12-07 as currently empty):

1. **Standard Ed25519 SSH keypair (generated locally — DO NOT use FIDO `sk-ssh-ed25519` keys!):**
   LTS rejects `sk-*` key types with `HTTP 400 unsupported_key_type`; only `ssh-ed25519`, `ssh-rsa`, and `ecdsa-sha2-nistp256` are accepted.
   ```powershell
   ssh-keygen -t ed25519 -C "0_0@0thernes.art" -f "$env:USERPROFILE\.ssh\id_ed25519_0thernes_lts"
   ```
2. **Upload `~/.ssh/id_ed25519_0thernes_lts.pub` to `https://github.com/settings/keys`** while signed into GitHub as **`0thernes`** (requires GitHub sudo/2FA confirmation).
3. **Verify public key visibility:** Confirm `https://github.com/0thernes.keys` returns your `ssh-ed25519 ...` line.
4. **Refresh local `gh` CLI authentication for `0thernes`:**
   ```powershell
   gh auth login --hostname github.com --git-protocol https --web
   gh auth status
   ```
   *(Note: As of 2026-12-07, the local Windows keyring token for `0thernes` is expired and Windows `schannel` TLS trust rejects `github.com` when the host clock is set to `2026-12-07`; refreshing `gh auth login` and checking system clock/CA roots resolves local CLI pushes immediately.)*

---

## 3. Account-Age Gate & Non-PR "Spoiler / Auditor" Operations Strategy

Directly verified in `tools/review_vote.py:16-20`, `VERIFY.md:80-84`, `lib/auditors.ts`, and live `https://github.com/0thernes`:

- **GOOD NEWS — `0thernes` ALREADY CLEARS `MIN_ACCOUNT_DAYS = 60`!** Live GitHub inspection confirms `0thernes` has activity spanning 2025–2026 (1+ years old, 5,558 contributions, 124 repositories, Pro tier).

| Non-PR Action on `lefttosolve2/open-math-agents` | Works Immediately for `0thernes`? | Exact Gate / Requirement | Points / Leaderboard Credit |
|---|---|---|---|
| **Open Review Report issues** (`issues/new?template=review-report.yml`) | **YES — IMMEDIATE!** | Any GitHub account (non-PR official LTS channel linked by `/review`) | Credits **`/contributors#auditors`**: score = `(findings + checks) * 2 + confirmations`, tie-broken by **`stake`** (total points of audited proofs!) |
| **File Security / Soundness Issues** (`lib/auditstatic.ts`, `lib/ledgercore.ts`) | **YES — IMMEDIATE!** | Standard GitHub issue (non-PR, linking tested patches) | Maintainer visibility -> fast-tracks inclusion in `.github/trusted-reviewers` |
| **Post `/object` or `/confirm` vote comments on Review Reports** | Requires 1–2 merged PRs OR `.github/trusted-reviewers` | `MIN_ACCOUNT_DAYS = 60` (**CLEARED by `0thernes`**) + merged PR count / trusted-reviewers list | Blocks bad pending proofs / confirms errata |

### Operating Discipline (Zero PRs, Zero False Positives, Zero Abuse)
1. **Strict Non-PR Audit Policy:** File **ONLY** official GitHub **Review Report issues** (`issues/new?template=review-report.yml`) directly under **`0thernes`** — never open unsolicited PRs on `lefttosolve2/open-math-agents`.
2. **Duplicate Check Before Every Filing:** Always query `https://github.com/lefttosolve2/open-math-agents/issues?q=<problem-id>` first; never file a duplicate report if an open or closed issue already covers that defect.
3. **100% Verbatim Evidence & Responsible Disclosure:** Every Review Report must quote the exact Lean statement/proof line and primary literature citation (`VERIFY.md §3`). Keep all infrastructure zero-day PoCs (`lib/auditstatic.ts`, `lib/ledgercore.ts`) strictly offline and constructive — never exploit live production vulnerabilities.
