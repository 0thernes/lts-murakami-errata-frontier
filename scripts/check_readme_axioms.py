# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander Stephen Donahue
"""Drift gate verifying `README.md`'s verbatim `#print axioms` block matches `lean/AXIOMS_VERBATIM.txt`
and `results/lean_axioms.txt` character-for-character, with ZERO banned axioms."""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def main() -> None:
    verbatim = (ROOT / "lean" / "AXIOMS_VERBATIM.txt").read_text(encoding="utf-8").replace("\r\n", "\n").strip()
    results_ax = (ROOT / "results" / "lean_axioms.txt").read_text(encoding="utf-8").replace("\r\n", "\n").strip()
    readme = (ROOT / "README.md").read_text(encoding="utf-8").replace("\r\n", "\n")

    assert verbatim == results_ax, "DRIFT: lean/AXIOMS_VERBATIM.txt != results/lean_axioms.txt"
    m = re.search(r"<!-- BEGIN VERBATIM AXIOMS -->\s*```text\n(.*?)\n```\s*<!-- END VERBATIM AXIOMS -->", readme, re.S)
    assert m is not None, "README.md missing <!-- BEGIN VERBATIM AXIOMS --> block"
    embedded = m.group(1).strip()
    assert embedded == verbatim, "DRIFT: README.md verbatim axioms block differs from lean/AXIOMS_VERBATIM.txt"

    for banned in ("sorryAx", "Lean.ofReduceBool", "Lean.trustCompiler"):
        assert banned not in verbatim, f"FORBIDDEN AXIOM DETECTED: {banned}"

    entries = [ln for ln in verbatim.splitlines() if ln.startswith("'")]
    print(f"README axiom drift check PASS ({len(entries)} audited theorems match lean/AXIOMS_VERBATIM.txt byte-for-byte, 0 banned axioms)")


if __name__ == "__main__":
    main()
