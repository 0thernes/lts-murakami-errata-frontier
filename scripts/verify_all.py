# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander Stephen Donahue
"""Master End-to-End Verification Runner for `lts-murakami-errata-frontier`.

Pass `--fast` to skip re-running the ~10-minute 6-kernel Lean sweep when
`results/six_kernel_report.json` is already freshly generated on the current tree.
"""
from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def run_step(label: str, cmd: list[str]) -> None:
    print(f"\n=== [{label}] ===", flush=True)
    p = subprocess.run(cmd, cwd=str(ROOT))
    if p.returncode != 0:
        raise SystemExit(f"FAILED step [{label}] with exit code {p.returncode}")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--fast", action="store_true", help="Skip full 6-kernel sweep (verify fresh receipt via pytest + axiom drift)")
    args = ap.parse_args()

    if not args.fast:
        run_step("1. Six Lean 4.35.0 Kernels + Tamper Gate", [sys.executable, "scripts/verify_six_kernels.py"])
        run_step("2. Eight Native Polyglot Engines", [sys.executable, "scripts/run_polyglot_stack.py"])
        run_step("3. Quantum/Statistical Control Suite", [sys.executable, "scripts/run_quantum_stack.py"])

    run_step("4. Live Upstream LTS Zero-Day Replay", ["node", "tests/test_lts_zerodays.mjs"])
    run_step("5. Schema & Axiom Drift Validation", [sys.executable, "scripts/validate_repo_yaml.py"])
    run_step("6. README Axiom Drift Check", [sys.executable, "scripts/check_readme_axioms.py"])
    run_step("7. Three-Cycle Hardening Audit", [sys.executable, "scripts/harden_3x1000.py"])
    run_step("8. Generate SHA-256 Manifests", [sys.executable, "scripts/generate_checksums.py"])
    run_step("9. Pytest Full Suite", [sys.executable, "-m", "pytest", "tests/test_suite.py", "-v"])
    print("\nALL END-TO-END VERIFICATION GATES PASSED 100%.", flush=True)


if __name__ == "__main__":
    main()
