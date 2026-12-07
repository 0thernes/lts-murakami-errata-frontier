# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander Stephen Donahue
# One-word verification & build commands for `lts-murakami-errata-frontier`

set windows-shell := ["pwsh.exe", "-NoLogo", "-Command"]

lean:
    python scripts/verify_six_kernels.py

polyglot:
    python scripts/run_polyglot_stack.py

quantum:
    python scripts/run_quantum_stack.py

zerodays:
    node tests/test_lts_zerodays.mjs

paper:
    uv run --no-project --with matplotlib --with numpy python scripts/generate_figures.py
    cd paper && tectonic -X compile main.tex --outdir build --keep-intermediates

test:
    pytest tests/test_suite.py -v

audit:
    pwsh scripts/Audit-Repo.ps1 -Path .
    python scripts/validate_repo_yaml.py
    python scripts/check_readme_axioms.py
    python scripts/harden_3x1000.py

reproduce: lean polyglot quantum zerodays paper test audit

all:
    python scripts/verify_all.py
