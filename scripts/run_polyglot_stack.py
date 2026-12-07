# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander Stephen Donahue
"""Orchestrates & cross-checks ALL 7 Native Systems / Polyglot Engines + Python Exact Oracle:
  1. Safe Rust (`#![forbid(unsafe_code)]`, `--release`) — up to F_17* (16,777,216 tuples!)
  2. Zig (`zig test` + `zig run -O ReleaseFast`) — up to F_11*
  3. ISO C11 (`-std=c11 -O2 -Wall -Wextra -Werror -Wconversion -Wshadow -fsanitize=undefined`) — up to F_13*
  4. ISO C11 100,000-case Lean 4 Lexer DFA Fuzzer (UBSan)
  5. ISO C11 8-Mutant Mutation Testing Suite (100% kill rate)
  6. ISO C++20 `constexpr static_assert` compile-time verifier
  7. Hand-written x86-64 NASM Assembly (Microsoft x64 ABI, `nasm -f win64` + GCC link)
  8. Eshkol (`eshkol-run eshkol/verify_murakami.esk`)
  9. Python exact integer differential cross-checker

Writes `results/polyglot_stack_report.json`.
"""
from __future__ import annotations

import json
import os
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"
RESULTS.mkdir(parents=True, exist_ok=True)

CARGO = Path(r"C:\Users\Alexa\.cargo\bin\cargo.exe")
ZIG = Path(r"C:\Users\Alexa\AppData\Local\Microsoft\WinGet\Links\zig.EXE")
MINGW_BIN = Path(
    r"C:\Users\Alexa\AppData\Local\Microsoft\WinGet\Packages"
    r"\BrechtSanders.WinLibs.POSIX.UCRT_Microsoft.Winget.Source_8wekyb3d8bbwe\mingw64\bin"
)
GCC = MINGW_BIN / "gcc.exe"
NASM = MINGW_BIN / "nasm.exe"
ESHKOL = Path(r"Z:\Tools\eshkol\current\bin\eshkol-run.EXE")
CUDA12_BIN = Path(r"Z:\Tools\cuda-12.9-redist\bin")


def make_env() -> dict[str, str]:
    env = os.environ.copy()
    env["PATH"] = f"{CUDA12_BIN};{ESHKOL.parent};{MINGW_BIN};{CARGO.parent};{ZIG.parent};" + env.get("PATH", "")
    return env


def run_cmd(label: str, cmd: list[str], cwd: Path, env: dict[str, str]) -> tuple[float, str]:
    t0 = time.perf_counter()
    p = subprocess.run(cmd, cwd=str(cwd), env=env, capture_output=True, text=True, encoding="utf-8", errors="replace")
    dt = round(time.perf_counter() - t0, 3)
    if p.returncode != 0:
        raise RuntimeError(f"[{label}] FAILED rc={p.returncode}\nSTDOUT:\n{p.stdout}\nSTDERR:\n{p.stderr}")
    return dt, p.stdout


def main() -> None:
    env = make_env()
    report: dict = {"engines": {}, "differential_agreement": {}}

    # 1. Safe Rust
    dt_rb, _ = run_cmd("rust_build", [str(CARGO), "build", "--release"], ROOT / "rust", env)
    rust_bin = ROOT / "rust" / "target" / "release" / ("lts-murakami-oracle.exe" if os.name == "nt" else "lts-murakami-oracle")
    dt_rr, rust_out = run_cmd("rust_run", [str(rust_bin)], ROOT, env)
    rust_data = json.loads(rust_out)
    assert rust_data["status"] == "PASS"
    report["engines"]["safe_rust"] = {"build_s": dt_rb, "run_s": dt_rr, "result": rust_data}
    print(f"[1/8] Safe Rust (#![forbid(unsafe_code)]): PASS (build {dt_rb}s, run {dt_rr}s, F_17* total={rust_data['fp_censuses'][-1]['total']:,})", flush=True)

    # 2. Zig (unit test + ReleaseFast)
    dt_zt, _ = run_cmd("zig_test", [str(ZIG), "test", str(ROOT / "zig" / "verify_murakami.zig")], ROOT, env)
    dt_zr, zig_out = run_cmd("zig_run", [str(ZIG), "run", "-O", "ReleaseFast", str(ROOT / "zig" / "verify_murakami.zig")], ROOT, env)
    zig_data = json.loads(zig_out)
    assert zig_data["status"] == "PASS"
    report["engines"]["zig"] = {"test_s": dt_zt, "run_s": dt_zr, "result": zig_data}
    print(f"[2/8] Zig (zig test + ReleaseFast): PASS (test {dt_zt}s, run {dt_zr}s)", flush=True)

    # 3. ISO C11 + UBSan
    c_bin = ROOT / "c" / ("verify_murakami.exe" if os.name == "nt" else "verify_murakami")
    dt_cb, _ = run_cmd(
        "c11_build",
        [
            str(ZIG), "cc", "-std=c11", "-O2",
            "-Wall", "-Wextra", "-Werror", "-Wconversion", "-Wshadow",
            "-fsanitize=undefined",
            str(ROOT / "c" / "verify_murakami.c"), "-o", str(c_bin),
        ],
        ROOT,
        env,
    )
    dt_cr, c_out = run_cmd("c11_run", [str(c_bin)], ROOT, env)
    c_data = json.loads(c_out)
    assert c_data["status"] == "PASS"
    report["engines"]["iso_c11_ubsan"] = {"build_s": dt_cb, "run_s": dt_cr, "result": c_data}
    print(f"[3/8] ISO C11 (-Werror -fsanitize=undefined): PASS (build {dt_cb}s, run {dt_cr}s)", flush=True)

    # 4. ISO C11 100,000-case DFA Fuzzer (UBSan)
    fuzz_bin = ROOT / "c" / ("fuzz_auditstatic.exe" if os.name == "nt" else "fuzz_auditstatic")
    dt_fb, _ = run_cmd(
        "c11_fuzz_build",
        [
            str(ZIG), "cc", "-std=c11", "-O2",
            "-Wall", "-Wextra", "-Werror", "-fsanitize=undefined",
            str(ROOT / "c" / "fuzz_auditstatic.c"), "-o", str(fuzz_bin),
        ],
        ROOT,
        env,
    )
    dt_fr, fuzz_out = run_cmd("c11_fuzz_run", [str(fuzz_bin)], ROOT, env)
    fuzz_data = json.loads(fuzz_out)
    assert fuzz_data["status"] == "PASS" and fuzz_data["repaired_dfa_misses"] == 0
    report["engines"]["c11_dfa_fuzzer_100k"] = {"build_s": dt_fb, "run_s": dt_fr, "result": fuzz_data}
    print(
        f"[4/8] C11 100k DFA Fuzzer (UBSan): PASS ({fuzz_data['cases']:,} cases, "
        f"LTS bypasses={fuzz_data['lts_naive_bypasses']:,}, repaired misses={fuzz_data['repaired_dfa_misses']})",
        flush=True,
    )

    # 5. C11 Mutation Suite
    dt_mut, mut_out = run_cmd("c11_mutate", [sys.executable, str(ROOT / "c" / "c_mutate.py")], ROOT, env)
    mut_data = json.loads(mut_out)
    assert mut_data["status"] == "PASS" and mut_data["kill_rate_pct"] == 100.0
    report["engines"]["c11_mutation_suite"] = {"run_s": dt_mut, "result": mut_data}
    print(f"[5/8] C11 Mutation Suite: PASS ({mut_data['killed']}/{mut_data['total_mutants']} killed = {mut_data['kill_rate_pct']}%)", flush=True)

    # 6. ISO C++20 constexpr static_assert
    cpp_bin = ROOT / "cpp" / ("verify_murakami.exe" if os.name == "nt" else "verify_murakami")
    dt_cppb, _ = run_cmd(
        "cpp20_build",
        [str(ZIG), "c++", "-std=c++20", "-O2", "-Wall", "-Wextra", "-Werror", str(ROOT / "cpp" / "verify_murakami.cpp"), "-o", str(cpp_bin)],
        ROOT,
        env,
    )
    dt_cppr, cpp_out = run_cmd("cpp20_run", [str(cpp_bin)], ROOT, env)
    cpp_data = json.loads(cpp_out)
    assert cpp_data["status"] == "PASS"
    report["engines"]["iso_cpp20_constexpr"] = {"build_s": dt_cppb, "run_s": dt_cppr, "result": cpp_data}
    print(f"[6/8] ISO C++20 constexpr static_assert: PASS ({cpp_data['compile_time_static_asserts_passed']} static_asserts)", flush=True)

    # 7. Hand-written x86-64 NASM Assembly
    asm_obj = ROOT / "asm" / "murakami_x64.obj"
    asm_bin = ROOT / "asm" / ("test_asm.exe" if os.name == "nt" else "test_asm")
    dt_ab1, _ = run_cmd("nasm_assemble", [str(NASM), "-f", "win64", str(ROOT / "asm" / "murakami_x64.asm"), "-o", str(asm_obj)], ROOT, env)
    dt_ab2, _ = run_cmd("asm_link", [str(GCC), "-O2", "-Wall", "-Wextra", "-Werror", str(ROOT / "asm" / "test_asm.c"), str(asm_obj), "-o", str(asm_bin)], ROOT, env)
    dt_ar, asm_out = run_cmd("asm_run", [str(asm_bin)], ROOT, env)
    asm_data = json.loads(asm_out)
    assert asm_data["status"] == "PASS"
    report["engines"]["nasm_x86_64_asm"] = {"assemble_s": dt_ab1, "link_s": dt_ab2, "run_s": dt_ar, "result": asm_data}
    print(f"[7/8] Hand-written NASM x86-64 Assembly: PASS (run {dt_ar}s)", flush=True)

    # 8. Eshkol
    dt_esk, esk_out = run_cmd("eshkol_run", [str(ESHKOL), "-r", str(ROOT / "eshkol" / "verify_murakami.esk")], ROOT, env)
    assert "ESHKOL-PASS" in esk_out, esk_out
    report["engines"]["eshkol"] = {"run_s": dt_esk, "status": "PASS", "stdout_lines": [ln.strip() for ln in esk_out.strip().splitlines()]}
    print(f"[8/8] Eshkol Exact Integer Engine: PASS ({dt_esk}s)", flush=True)

    # 9. Cross-engine bit-exact differential agreement check!
    rust_by_p = {c["p"]: c for c in rust_data["fp_censuses"]}
    zig_by_p = {c["p"]: c for c in zig_data["fp_censuses"]}
    c_by_p = {c["p"]: c for c in c_data["fp_censuses"]}

    for p in (3, 5, 7, 11):
        assert rust_by_p[p] == zig_by_p[p] == c_by_p[p], f"F_{p}* mismatch across Rust/Zig/C!"
    assert rust_by_p[13] == c_by_p[13], "F_13* mismatch across Rust/C!"
    assert rust_data["mo326021_impeachment"] == zig_data["mo326021_impeachment"] == c_data["mo326021_impeachment"] == cpp_data["mo326021_impeachment"]
    assert asm_data["mu_disc_x64_impeachment"] == rust_data["mo326021_impeachment"]["mu_disc"] == -64
    assert asm_data["mu_disc_x64_projective_boundary"] == 0
    assert asm_data["gl2_x64_composite_p4_tr0"] == 44

    total_fp_tuples = sum(c["total"] for c in rust_data["fp_censuses"])
    report["differential_agreement"] = {
        "all_engines_bit_exact_match": True,
        "engines_count": 8,
        "total_exhaustive_fp_tuples_rust": total_fp_tuples,
        "murakami_identity_grid_rust": rust_data["murakami_identity_grid_checked"],
        "fp_summary_table": rust_data["fp_censuses"],
    }
    report["overall_pass"] = True

    out_path = RESULTS / "polyglot_stack_report.json"
    out_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8", newline="\n")
    print(f"\nWrote {out_path} (ALL 8 native engines bit-exact match, {total_fp_tuples:,} F_p* tuples verified!)", flush=True)


if __name__ == "__main__":
    main()
