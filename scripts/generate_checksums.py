# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander Stephen Donahue
"""Generate SHA-256 cryptographic integrity manifests (`dist/CHECKSUMS.sha256`,
`MANIFEST.sha256`, and `data/MANIFEST.sha256`)."""
from __future__ import annotations

import hashlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def sha256_file(p: Path) -> str:
    h = hashlib.sha256()
    with p.open("rb") as fh:
        for chunk in iter(lambda: fh.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def write_manifest(dest: Path, targets: list[Path]) -> None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    lines = []
    for t in sorted(targets):
        if t.exists() and t.is_file():
            rel = str(t.relative_to(ROOT)).replace("\\", "/")
            lines.append(f"{sha256_file(t)}  {rel}")
    dest.write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
    print(f"Wrote {dest.relative_to(ROOT)} ({len(lines)} entries)")


def main() -> None:
    dist_targets = [
        ROOT / "dist" / "Donahue_2026_lts_murakami_errata_frontier.pdf",
        ROOT / "dist" / "arxiv_submission.tar.gz",
    ]
    write_manifest(ROOT / "dist" / "CHECKSUMS.sha256", dist_targets)

    data_targets = sorted((ROOT / "results").glob("*.json")) + [
        ROOT / "results" / "lean_axioms.txt",
        ROOT / "lean" / "AXIOMS_VERBATIM.txt",
        ROOT / "outreach" / "OUTREACH_MANIFEST.json",
    ]
    write_manifest(ROOT / "data" / "MANIFEST.sha256", data_targets)

    all_targets = (
        dist_targets
        + data_targets
        + sorted((ROOT / "lean" / "LtsMurakami").glob("*.lean"))
        + sorted((ROOT / "patches").glob("*.patch"))
        + [ROOT / "paper" / "main.tex", ROOT / "paper" / "refs.bib"]
    )
    write_manifest(ROOT / "MANIFEST.sha256", all_targets)


if __name__ == "__main__":
    main()
