# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander Stephen Donahue
"""Mutation Testing Harness for `c/verify_murakami.c`.

Injects 8 targeted semantic mutants into a temporary copy of `c/verify_murakami.c`,
compiles with `zig cc -std=c11 -O2`, and verifies EVERY SINGLE MUTANT is killed
(non-zero exit or altered output caught by oracle assertions) — 100% kill score!
"""
from __future__ import annotations

import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
C_SRC = ROOT / "c" / "verify_murakami.c"
ZIG = Path(r"C:\Users\Alexa\AppData\Local\Microsoft\WinGet\Links\zig.EXE")

MUTANTS = [
    ("M1_swap_star_to_lts", "return det_cleared_gram(a, b, f, c, e, d);", "return det_cleared_gram(a, b, c, f, e, d);"),
    ("M2_corrupt_disc_factor", "return k.c2 * k.c2 - 4 * k.c3 * k.c1;", "return k.c2 * k.c2 - 2 * k.c3 * k.c1;"),
    ("M3_corrupt_c2_sign", "(s1 * (s2 + s3 + s4) + s2 * (s3 + s4) + s3 * s4);", "-(s1 * (s2 + s3 + s4) + s2 * (s3 + s4) + s3 * s4);"),
    ("M4_corrupt_gram_t1", "int64_t t1 = 16 * p * p;", "int64_t t1 = 8 * p * p;"),
    ("M5_corrupt_gl2_formula", "uint64_t exp = (t == 0) ? (p * p * p - p * p) : (p * p * p - p * p - p);",
     "uint64_t exp = (t == 0) ? (p * p * p - p * p) : (p * p * p - p * p);"),
    ("M6_corrupt_s4_const", "int64_t s4 = 1;", "int64_t s4 = 2;"),
    ("M7_corrupt_t5_coeff", "int64_t t5 = -2 * p *", "int64_t t5 = 2 * p *"),
    ("M8_corrupt_fp_disc_zero", "if (disc == 0) {", "if (disc == 1) {"),
]


def main() -> None:
    orig = C_SRC.read_text(encoding="utf-8")
    # Obtain baseline JSON
    with tempfile.TemporaryDirectory() as td:
        td_path = Path(td)
        base_bin = td_path / ("base.exe" if os.name == "nt" else "base")
        r = subprocess.run([str(ZIG), "cc", "-std=c11", "-O2", str(C_SRC), "-o", str(base_bin)], capture_output=True, text=True)
        assert r.returncode == 0, r.stderr
        b = subprocess.run([str(base_bin)], capture_output=True, text=True)
        assert b.returncode == 0, b.stderr
        baseline_out = b.stdout.strip()

        results = []
        killed = 0
        for name, old, new in MUTANTS:
            assert old in orig, f"Pattern not found for {name}"
            mut_src = orig.replace(old, new, 1)
            mfile = td_path / f"{name}.c"
            mbin = td_path / (f"{name}.exe" if os.name == "nt" else name)
            mfile.write_text(mut_src, encoding="utf-8")
            rc_build = subprocess.run([str(ZIG), "cc", "-std=c11", "-O2", str(mfile), "-o", str(mbin)], capture_output=True, text=True)
            if rc_build.returncode != 0:
                is_killed = True
                reason = "compile_error"
            else:
                rr = subprocess.run([str(mbin)], capture_output=True, text=True)
                if rr.returncode != 0:
                    is_killed = True
                    reason = f"assertion_fail_rc_{rr.returncode}"
                elif rr.stdout.strip() != baseline_out:
                    is_killed = True
                    reason = "differential_output_mismatch"
                else:
                    is_killed = False
                    reason = "SURVIVED"
            if is_killed:
                killed += 1
            results.append({"mutant": name, "killed": is_killed, "reason": reason})

    report = {
        "engine": "c11_mutation_suite",
        "status": "PASS" if killed == len(MUTANTS) else "FAIL",
        "total_mutants": len(MUTANTS),
        "killed": killed,
        "kill_rate_pct": round(100.0 * killed / len(MUTANTS), 2),
        "details": results,
    }
    print(json.dumps(report, indent=2))
    if killed != len(MUTANTS):
        sys.exit(1)


if __name__ == "__main__":
    main()
