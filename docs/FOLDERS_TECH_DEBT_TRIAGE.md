# Standards Folders Tech-Debt Triage & Deduplication Map

> **Audited 2026-12-07** across `C:\Users\Alexa\Downloads\White Papers`, `I:\White Papers`, `C:\Users\Alexa\Downloads\Repo Checklist`, and `I:\All GH Repos\Repo Checklist`.

---

## 1. Executive Verdict

Both `Downloads` folders and their `I:` drive counterparts contain **byte-identical canonical standards** surrounded by **224+ redundant archive copies and derived export formats** (`.csv`, `.html`, `.json`, `.pdf`, `.xlsx`, `.xml`, `.yaml`, `.zip`). You only need **TWO canonical source trees** as your Single Source of Truth (SSOT); everything else is either a derived render or superseded historical debt.

---

## 2. White Papers Folder Triage (`Downloads\White Papers` vs `I:\White Papers`)

| File / Subdirectory | Status | Byte-Identical on `I:\White Papers`? | Action / Verdict |
|---|---|---|---|
| `DEFENSIBLE_INDEPENDENT_AI_RESEARCH_PLAYBOOK.md` (v1.3, 84,220 B, Nov 24 2026) | **CANONICAL SSOT** | Yes | **KEEP & FOLLOW.** Complete 16-layer independent researcher provenance, 10-class audit, epistemic labeling, CRediT/AI disclosure, Tectonic AMS-LaTeX checklist, and Mega-Atlas rules. |
| `INDEX.md` | **CANONICAL MAP** | Yes | **KEEP.** Explicitly flags superseded files and confirms v1.3 as SSOT. |
| `DEFENSIBLE_INDEPENDENT_AI_RESEARCH_PLAYBOOK.{csv,html,json,pdf,xlsx,xml,yaml,zip}` | Derived renders | Yes | **OPTIONAL / GENERATED.** Never edit directly; regenerate from `.md` if needed. |
| `Formal Errata Sentinel/`, `LTS Formal Errata Frontier/`, `LTS Spectral Errata Atlas/` | Dec 6 exported paper packs | Downloads-only (not yet mirrored on `I:`) | **ARCHIVE OUTPUTS.** Keep as completed paper exports; do not confuse with standards templates. |
| `_old-2026-11-22/` (20 files) | Superseded archive | Yes | **IGNORE / SAFE TO PRUNE.** Old pre-merge drafts. |
| `_old-2026-11-24/` (44 files) | Superseded archive | Yes | **IGNORE / SAFE TO PRUNE.** Pre-v1.3 snapshot. |
| `_old-2026-11-24-pre-merge/` (44 files) | Superseded archive | Yes | **IGNORE / SAFE TO PRUNE.** Duplicate pre-merge snapshot (108 total archive files across the 3 `_old-*` dirs). |
| `Gemini Verification Playbook/` | **DEPRECATED / DEFECTIVE** | Yes | **DO NOT USE.** `INDEX.md` explicitly warns this folder is historical and contains defective templates superseded by Playbook v1.3. |

---

## 3. Repo Checklist Folder Triage (`Downloads\Repo Checklist` vs `I:\All GH Repos\Repo Checklist`)

| File / Subdirectory | Status | Byte-Identical on `I:\All GH Repos\Repo Checklist`? | Action / Verdict |
|---|---|---|---|
| `build-standard/build-standard.md` (v1.2.0, 90 checks, `R1`–`R8`) | **CANONICAL SSOT** | Yes | **KEEP & FOLLOW.** Master Build Standard v1.2.0 rules (`R1`–`R8`, zero push friction, dual Apache-2.0 / CC-BY-4.0, no Dependabot/PR templates/Copilot files, R7 10-class taxonomy). |
| `build-standard/build-standard-prompt.md` | **CANONICAL** | Yes | **KEEP.** Compact agent-ready build checklist. |
| `build-standard/repo-standard.schema.json` | **CANONICAL SCHEMA** | Yes | **KEEP.** JSON Schema validating every repo's `repo.yaml`. |
| `build-standard/audit-checks.tsv` | **CANONICAL CHECKS** | Yes | **KEEP.** Machine-readable checklist consumed by `Audit-Repo.ps1`. |
| `repo-template/scripts/Audit-Repo.ps1` | **CANONICAL SCRIPT** | Yes | **KEEP (WITH 1 PATCH).** Always patch relative path resolution (`Join-Path $Root $f`) so `Audit-Repo.ps1` works cleanly from any working directory or bracketed PowerShell path (`-LiteralPath`). |
| `build-standard/*.{csv,html,json,pdf,xlsx,xml,yaml,zip}` | Derived renders | Yes | **OPTIONAL / GENERATED.** |
| `_old-v1.0/` (25 files) | Superseded archive | Yes | **IGNORE / SAFE TO PRUNE.** Replaced by v1.2.0. |
| `_old-2026-11-24/` (91 files) | Superseded archive | Yes | **IGNORE / SAFE TO PRUNE.** 116 total archive files across the 2 `_old-*` dirs. |

---

## 4. Recommended 2-Line Cleanup Rule for All Future Agents

In every future prompt (including our upgraded [`MASTER_PROMPT_RIGHT2SOLVE_V3.md`](MASTER_PROMPT_RIGHT2SOLVE_V3.md)), point agents ONLY to:
1. `C:\Users\Alexa\Downloads\White Papers\DEFENSIBLE_INDEPENDENT_AI_RESEARCH_PLAYBOOK.md` (Playbook v1.3 SSOT)
2. `C:\Users\Alexa\Downloads\Repo Checklist\build-standard\build-standard.md` + `repo-standard.schema.json` + `repo-template\scripts\Audit-Repo.ps1` (Build Standard v1.2.0 SSOT)

Explicitly instruct agents to **ignore** `_old-*` and `Gemini Verification Playbook/` to save ~150k tokens of duplicate context waste on every thread!
