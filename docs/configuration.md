# Configuration & Environment (`docs/configuration.md`)

No secrets, API keys, or `.env` files are required to build or verify `lts-murakami-errata-frontier`.

## Pinned Toolchains
- **Lean 4:** `lean/lean-toolchain` pins `leanprover/lean4:v4.35.0`.
- **Rust:** `rust/Cargo.toml` (`edition = "2021"`, zero external crate dependencies, `#![forbid(unsafe_code)]`).
- **Zig:** Zig `0.17.0` (`zig test`, `zig run -O ReleaseFast`, `zig cc`, `zig c++`).
- **Assembly / C Link:** NASM (`-f win64`) + MinGW-w64 GCC.
- **Eshkol:** `Z:\Tools\eshkol\current\bin\eshkol-run.EXE` with `Z:\Tools\cuda-12.9-redist\bin` on `PATH` (Windows).
- **Node.js:** `v25.8.2` (native `.ts` type stripping for `tests/test_lts_zerodays.mjs`).
- **LaTeX:** Tectonic (`tectonic -X compile main.tex --outdir build --keep-intermediates`).

## Optional Environment Overrides
- `PATH`: Ensure `elan`, `cargo`, `zig`, `nasm`, `gcc`, `node`, `tectonic`, and `eshkol-run` (+ CUDA 12 redist DLLs on Windows) are reachable.
- No network access is required after initial toolchain installation.
