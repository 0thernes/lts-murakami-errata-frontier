# Operations, Backups & Archival Mirror (`docs/operations.md`)

## Local & Offsite Preservation
- **Primary local workspace:** `Z:\[Vibe Coded (AI)]\ANTIGRAVITY\FUCK LTS WE RIDE OR DIE BRO\lts-murakami-errata-frontier` (ReFS Dev Drive).
- **Git bundle backup:** Create a portable single-file offline mirror at any time with:
  ```powershell
  git bundle create lts-murakami-errata-frontier-v1.0.0.bundle --all
  ```
- **Offsite mirrors & archival targets:**
  - GitHub (`0thernes/lts-murakami-errata-frontier`, linked from umbrella `0thernes/Right2Solve`, and submodule registration in `0thernes/0thernes-research-archive`).
  - Software Heritage (`archive.softwareheritage.org`) snapshot after public push.
  - Frozen SHA-256 manifests (`dist/CHECKSUMS.sha256`, `MANIFEST.sha256`, `data/MANIFEST.sha256`).
