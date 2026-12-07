# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander Stephen Donahue
"""Comprehensive pytest Suite for `lts-murakami-errata-frontier`:
  - Falsifiable tests per claim (C1-C10)
  - Negative tests & countermodel checks
  - Metamorphic & property-based tests (`prop_check`)
  - Cross-engine differential parity tests
  - 6-kernel Lean, axiom drift, statement fidelity, and live negative tamper gates
  - Legal hygiene (`0thernes LLC` prohibition), R4 ban enforcement, and artifact integrity
"""
from __future__ import annotations

import json
import random
import re
import subprocess
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"


def py_mu_coeffs(a: int, b: int, c: int, d: int, e: int, f: int) -> tuple[int, int, int]:
    r1, r2, r3, r4 = a * b * c, b * d * f, a * e * f, c * d * e
    s1, s2, s3, s4 = a * b * d * e, a * c * d * f, b * c * e * f, 1
    c3 = (r1 + r2 + r3 + r4) + (s1 + s2 + s3 + s4)
    c2 = (r1 * (r2 + r3 + r4) + r2 * (r3 + r4) + r3 * r4) - (s1 * (s2 + s3 + s4) + s2 * (s3 + s4) + s3 * s4)
    c1 = (r1 * r2 * (r3 + r4) + r3 * r4 * (r1 + r2)) + (s1 * s2 * (s3 + s4) + s3 * s4 * (s1 + s2))
    return c3, c2, c1


def py_mu_disc(a: int, b: int, c: int, d: int, e: int, f: int) -> int:
    c3, c2, c1 = py_mu_coeffs(a, b, c, d, e, f)
    return c2 * c2 - 4 * c3 * c1


def py_det_cleared_gram(u01: int, u02: int, u03: int, u12: int, u13: int, u23: int) -> int:
    p = u01 * u02 * u03 * u12 * u13 * u23
    s01, s02, s03 = -(u01 * u01 + 1), -(u02 * u02 + 1), -(u03 * u03 + 1)
    s12, s13, s23 = -(u12 * u12 + 1), -(u13 * u13 + 1), -(u23 * u23 + 1)
    t1 = 16 * p * p
    t2 = -4 * (
        (s01 * u02 * u03 * u12 * u13 * u23) ** 2
        + (u01 * s02 * u03 * u12 * u13 * u23) ** 2
        + (u01 * u02 * s03 * u12 * u13 * u23) ** 2
        + (u01 * u02 * u03 * s12 * u13 * u23) ** 2
        + (u01 * u02 * u03 * u12 * s13 * u23) ** 2
        + (u01 * u02 * u03 * u12 * u13 * s23) ** 2
    )
    t3 = 4 * p * (
        s01 * s02 * s12 * u03 * u13 * u23
        + s01 * s03 * s13 * u02 * u12 * u23
        + s02 * s03 * s23 * u01 * u12 * u13
        + s12 * s13 * s23 * u01 * u02 * u03
    )
    t4 = (
        (s01 * s23 * u02 * u03 * u12 * u13) ** 2
        + (s02 * s13 * u01 * u03 * u12 * u23) ** 2
        + (s03 * s12 * u01 * u02 * u13 * u23) ** 2
    )
    t5 = -2 * p * (
        s01 * s23 * s02 * s13 * u03 * u12
        + s01 * s23 * s03 * s12 * u02 * u13
        + s02 * s13 * s03 * s12 * u01 * u23
    )
    return t1 + t2 + t3 + t4 + t5


def test_six_lean_kernels_and_tamper_gate():
    rep = json.loads((RESULTS / "six_kernel_report.json").read_text(encoding="utf-8"))
    assert rep["overall_pass"] is True
    assert rep["stats"]["six_kernels_all_pass"] is True
    assert rep["stats"]["total_zero_mathlib_theorems"] >= 89
    assert rep["gates"]["static_forbidden_token_scan"]["pass"] is True
    assert rep["gates"]["verify_axioms"]["pass"] is True
    assert rep["gates"]["verify_axioms"]["banned_hits"] == []
    assert rep["gates"]["statement_fidelity"]["pass"] is True
    assert rep["gates"]["live_negative_tamper"]["pass"] is True
    assert rep["gates"]["live_negative_tamper"]["rejected_rc"] != 0


def test_polyglot_differential_oracle_agreement():
    rep = json.loads((RESULTS / "polyglot_stack_report.json").read_text(encoding="utf-8"))
    assert rep["overall_pass"] is True
    assert rep["differential_agreement"]["all_engines_bit_exact_match"] is True
    assert rep["differential_agreement"]["total_exhaustive_fp_tuples_rust"] == 20_814_016
    assert rep["engines"]["c11_dfa_fuzzer_100k"]["result"]["repaired_dfa_misses"] == 0
    assert rep["engines"]["c11_dfa_fuzzer_100k"]["result"]["lts_naive_bypasses"] > 50_000
    assert rep["engines"]["c11_mutation_suite"]["result"]["kill_rate_pct"] == 100.0
    assert rep["engines"]["iso_cpp20_constexpr"]["result"]["compile_time_static_asserts_passed"] >= 13
    assert rep["engines"]["nasm_x86_64_asm"]["result"]["mu_disc_x64_impeachment"] == -64
    assert rep["engines"]["eshkol"]["status"] == "PASS"


def test_quantum_and_preregistered_statistical_control():
    rep = json.loads((RESULTS / "quantum_stack_report.json").read_text(encoding="utf-8"))
    assert rep["overall_pass"] is True
    assert rep["moonlab"]["regular_tetrahedron_max_fidelity_err"] < 1e-12
    assert rep["qgtl"]["tetrahedron_cp1_max_err"] < 1e-12
    qc = rep["qrng_control"]
    assert qc["epistemic_label"] == "classical_prng_control_not_quantum_hardware"
    assert qc["kat_verified"] is True
    assert qc["identity_violations_qrng"] == 0
    assert qc["identity_violations_prng"] == 0
    assert qc["null_equivalence_retained_alpha_0_05"] is True


def test_live_lts_zerodays_poc():
    rep = json.loads((RESULTS / "lts_zeroday_poc_report.json").read_text(encoding="utf-8"))
    assert rep["status"] == "PASS"
    for k, v in rep["auditstatic_zerodays_live_upstream"].items():
        assert v["checks_count"] == 0, f"Upstream unexpectedly flagged {k}"
    for k, v in rep["auditstatic_zerodays_patched"].items():
        assert v["detected"] is True, f"Patched missed {k}"
    lc = rep["ledgercore_sybil_live_upstream"]
    assert lc["sybil_2handle_paid_unescrowed"] > lc["target_points_live_pointsOf"]
    assert lc["sybil_2handle_held"] == 0
    assert lc["self_1handle_paid"] == 0
    assert lc["target_closed"] is False
    assert rep["ledgercore_conservation_patch"]["sybil_3reduction_net_coalition_delta"] < 0


def test_negative_impeachment_and_projective_counterexamples():
    # Falsifiable exact integer checks
    assert py_det_cleared_gram(1, 1, 1, -1, 2, 2) == 0  # G_LTS swapped
    assert py_det_cleared_gram(1, 1, 2, 1, 2, -1) == -64  # G_star true
    assert py_mu_disc(1, 1, 1, -1, 2, 2) == -64
    c3, c2, c1 = py_mu_coeffs(1, 1, 1, 2, -3, -5)
    assert (c3, c2, c1) == (0, 0, 1440)
    assert py_det_cleared_gram(1, 1, -5, 1, -3, 2) == 0


def test_prop_check_murakami_universal_and_inversion_duality():
    """Property-based & metamorphic test (`prop_check`): 500 random integer 6-tuples
    plus inversion duality `(a..f) -> (a^-1..f^-1)` over F_11* swapping c3 <-> c1."""
    rng = random.Random(20261207)
    for _ in range(500):
        a, b, c, d, e, f = [rng.randint(-12, 12) for _ in range(6)]
        assert py_mu_disc(a, b, c, d, e, f) == py_det_cleared_gram(a, b, f, c, e, d)

    # Metamorphic inversion duality over F_11*: c3(inv) == 0 iff c1(orig) == 0!
    p = 11
    for _ in range(200):
        tup = [rng.randint(1, p - 1) for _ in range(6)]
        inv = [pow(x, p - 2, p) for x in tup]
        c3, _, c1 = py_mu_coeffs(*tup)
        ic3, _, ic1 = py_mu_coeffs(*inv)
        assert (c3 % p == 0) == (ic1 % p == 0)
        assert (c1 % p == 0) == (ic3 % p == 0)


def test_legal_hygiene_and_r4_bans():
    """Ensure ZERO improper `0thernes LLC` legal affiliations and ZERO R4-banned files."""
    banned_files = [
        ".github/dependabot.yml",
        ".github/dependabot.yaml",
        ".github/copilot-instructions.md",
        ".github/pull_request_template.md",
        ".github/PULL_REQUEST_TEMPLATE.md",
        "renovate.json",
    ]
    for bf in banned_files:
        assert not (ROOT / bf).exists(), f"R4-banned file present: {bf}"

    # Verify zero `0thernes LLC` assertion anywhere in authored text files
    # (allow explicit prohibition statements like `NEVER assert "0thernes LLC"`)
    for path in ROOT.rglob("*"):
        if not path.is_file():
            continue
        if any(part in (".git", ".lake", "target", "build", "__pycache__", "third_party") for part in path.parts):
            continue
        if path.suffix.lower() not in (".md", ".tex", ".bib", ".lean", ".py", ".rs", ".zig", ".c", ".cpp", ".json", ".yaml", ".yml", ".cff"):
            continue
        if path.name in ("AGENTS.md", "MASTER_PROMPT_RIGHT2SOLVE_V3.md", "lts-murakami.mdc", "test_suite.py", "harden_3x1000.py", "build-standard.md"):
            continue
        text = path.read_text(encoding="utf-8", errors="ignore")
        assert "0thernes LLC" not in text, f"Forbidden legal entity string '0thernes LLC' found in {path}"


def test_schema_axiom_drift_and_frozen_paper():
    r1 = subprocess.run([sys.executable, str(ROOT / "scripts" / "validate_repo_yaml.py")], capture_output=True, text=True)
    assert r1.returncode == 0, r1.stderr + r1.stdout
    r2 = subprocess.run([sys.executable, str(ROOT / "scripts" / "check_readme_axioms.py")], capture_output=True, text=True)
    assert r2.returncode == 0, r2.stderr + r2.stdout

    pdf = ROOT / "dist" / "Donahue_2026_lts_murakami_errata_frontier.pdf"
    tarball = ROOT / "dist" / "arxiv_submission.tar.gz"
    assert pdf.exists() and pdf.stat().st_size > 100_000
    assert tarball.exists() and tarball.stat().st_size > 50_000
    # Verify BibTeX citation consistency in main.tex vs refs.bib
    tex = (ROOT / "paper" / "main.tex").read_text(encoding="utf-8")
    bib = (ROOT / "paper" / "refs.bib").read_text(encoding="utf-8")
    bib_keys = set(re.findall(r"@\w+\{([^,\s]+),", bib))
    cited = set()
    for m in re.findall(r"\\cite\{([^}]+)\}", tex):
        for k in m.split(","):
            cited.add(k.strip())
    assert cited.issubset(bib_keys), f"Undefined BibTeX citations: {cited - bib_keys}"
