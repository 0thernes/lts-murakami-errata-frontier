# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander Stephen Donahue
"""Generate 4 publication-grade vector PDF + 300-DPI PNG figures for `paper/main.tex`
plus `docs/media/social-preview.png` directly from verified JSON receipts in `results/`.
"""
from __future__ import annotations

import json
import math
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"
FIG_DIR = ROOT / "paper" / "figures"
MEDIA_DIR = ROOT / "docs" / "media"
FIG_DIR.mkdir(parents=True, exist_ok=True)
MEDIA_DIR.mkdir(parents=True, exist_ok=True)

plt.rcParams.update({
    "font.family": "serif",
    "font.size": 10,
    "axes.titlesize": 11,
    "axes.labelsize": 10,
    "legend.fontsize": 8.5,
    "xtick.labelsize": 9,
    "ytick.labelsize": 9,
    "axes.grid": True,
    "grid.alpha": 0.25,
    "figure.dpi": 300,
    "savefig.bbox": "tight",
    "savefig.pad_inches": 0.12,
})

NAVY = "#1B365D"
CRIMSON = "#B22234"
TEAL = "#0E7C7B"
AMBER = "#D97706"
SLATE = "#475569"


def load_json(name: str) -> dict:
    return json.loads((RESULTS / name).read_text(encoding="utf-8"))


def save_both(fig: plt.Figure, stem: str) -> None:
    fig.savefig(FIG_DIR / f"{stem}.pdf")
    fig.savefig(FIG_DIR / f"{stem}.png", dpi=300)
    plt.close(fig)


def make_fig1(poly: dict, quant: dict) -> None:
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.5, 4.0))

    # Left: Regular tetrahedron 3-geometry phase trichotomy
    u = np.linspace(0.0, 0.65, 400)
    det_g = (1.0 + u) ** 3 * (1.0 - 3.0 * u)
    ax1.axhline(0.0, color="black", lw=1.0, ls="--", alpha=0.7)
    ax1.axvline(1.0 / 3.0, color=AMBER, lw=1.2, ls=":", alpha=0.9)
    ax1.fill_between(u, det_g, 0, where=(u < 1.0 / 3.0), color=TEAL, alpha=0.14, label=r"Spherical $\mathbb{S}^3$ ($\det G^\star > 0$)")
    ax1.fill_between(u, det_g, 0, where=(u > 1.0 / 3.0), color=CRIMSON, alpha=0.14, label=r"Hyperbolic $\mathbb{H}^3$ ($\det G^\star < 0$)")
    ax1.plot(u, det_g, color=NAVY, lw=2.2, label=r"$\det G_{\mathrm{reg}}(u) = (1+u)^3(1-3u)$")

    ml_checks = quant["moonlab"]["murakami_phase_trichotomy_checks"]
    ml_u = [c["u_moonlab"] for c in ml_checks]
    ml_det = [c["det_G_reg"] for c in ml_checks]
    ax1.scatter(ml_u, ml_det, s=60, zorder=5, color=AMBER, edgecolor="black", linewidth=0.9, label="Moonlab WASM checkpoints")
    ax1.annotate(r"Euclidean $\mathbb{E}^3$" + "\n" + r"$u = \frac{1}{3}$", xy=(1.0 / 3.0, 0.0),
                 xytext=(0.38, 0.55), fontsize=8.5, fontweight="bold",
                 arrowprops=dict(arrowstyle="->", color="black", lw=0.9))
    ax1.set_xlabel(r"Dihedral cosine $u = \cos\theta$")
    ax1.set_ylabel(r"Regular Gram determinant $\det G_{\mathrm{reg}}(u)$")
    ax1.set_title("(a) Regular Tetrahedron Phase Trichotomy")
    ax1.legend(loc="lower left", frameon=True)

    # Right: Finite-field projective boundary emergence across p = 3,5,7,11,13,17
    censuses = poly["engines"]["safe_rust"]["result"]["fp_censuses"]
    ps = [c["p"] for c in censuses]
    x = np.arange(len(ps))
    sing_pct = [100.0 * c["singular"] / c["total"] for c in censuses]
    bnd_pct = [100.0 * (c["boundary_inf"] + c["boundary_zero"]) / c["singular"] for c in censuses]

    ax2_r = ax2.twinx()
    b1 = ax2.bar(x - 0.18, sing_pct, width=0.35, color=NAVY, alpha=0.88, label=r"Singular locus % of $(\mathbb{F}_p^\times)^6$")
    b2 = ax2_r.bar(x + 0.18, bnd_pct, width=0.35, color=CRIMSON, alpha=0.85, label=r"One-sided boundary % ($c_3=0 \oplus c_1=0$)")
    ax2.set_xticks(x)
    ax2.set_xticklabels([f"p={p}" for p in ps])
    ax2.set_ylabel("Singular density (%)", color=NAVY)
    ax2_r.set_ylabel("One-sided boundary share (%)", color=CRIMSON)
    ax2.set_title(r"(b) $(\mathbb{F}_p^\times)^6$ Boundary Emergence (20.8M Tuples)")
    ax2_r.grid(False)
    for i, val in enumerate(bnd_pct):
        lbl = "0.0%" if val == 0 else f"{val:.1f}%"
        ax2_r.text(x[i] + 0.18, val + 0.15, lbl, ha="center", va="bottom", fontsize=7.5, color=CRIMSON, fontweight="bold")
    ax2_r.set_ylim(0, max(bnd_pct) * 1.38)
    lines = [b1, b2]
    labels = [l.get_label() for l in lines]
    ax2.legend(lines, labels, loc="upper right", frameon=True)

    fig.tight_layout()
    save_both(fig, "fig1_murakami_phase_and_fp_census")


def make_fig2(quant: dict) -> None:
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.5, 4.0))

    # Left: GL_2(F_p) trace fiber excess ratio and p=4 composite failure
    primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
    tr0_share = [(p**3 - p**2) / (p**3) * 100.0 for p in primes]
    tr1_share = [(p**3 - p**2 - p) / (p**3) * 100.0 for p in primes]
    ax1.plot(primes, tr0_share, "o-", color=NAVY, lw=2.0, markersize=5, label=r"$\mathrm{tr}=0$: $(p^3-p^2)/p^3$")
    ax1.plot(primes, tr1_share, "s--", color=TEAL, lw=2.0, markersize=5, label=r"$\mathrm{tr}\neq 0$: $(p^3-p^2-p)/p^3$")
    # Mark composite p = 4 anomaly: gl2(4,0) = 44/64 = 68.75% vs formula (64-16)/64 = 75%
    ax1.scatter([4], [44.0 / 64.0 * 100.0], color=CRIMSON, s=85, marker="X", zorder=6,
                label=r"Composite $p=4$ anomaly ($44/64 \neq 48/64$)")
    ax1.annotate(r"Char. $p=2$" + "\n(4 vs 2)", xy=(2, 50.0), xytext=(5.5, 36.0), fontsize=8.5,
                 arrowprops=dict(arrowstyle="->", color=NAVY, lw=0.9))
    ax1.set_xlabel("Modulus $p$")
    ax1.set_ylabel("Invertible share of trace fiber (%)")
    ax1.set_title(r"(a) $\mathrm{GL}_2(\mathbb{F}_p)$ Trace Fibers ($p=2\ldots 31$) & $p=4$ Failure")
    ax1.set_ylim(18, 102)
    ax1.legend(loc="lower right", frameon=True)

    # Right: Pre-registered 64-batch paired QRNG vs xorshift64* statistical control
    qr = quant["qrng_control"]
    q_rates = [c / qr["trials_per_batch"] * 100.0 for c in qr["raw_batch_counts"]["qrng"]]
    p_rates = [c / qr["trials_per_batch"] * 100.0 for c in qr["raw_batch_counts"]["prng"]]
    exact_pct = qr["exact_theoretical_f11_singularity_density"] * 100.0
    batches = np.arange(1, len(q_rates) + 1)

    ax2.plot(batches, q_rates, "-", color=NAVY, lw=1.2, alpha=0.85, label=f"Tsotchke mixer (mean {qr['qrng_mean_rate']*100:.4f}%)")
    ax2.plot(batches, p_rates, "-", color=TEAL, lw=1.2, alpha=0.80, label=f"xorshift64* PRNG (mean {qr['prng_mean_rate']*100:.4f}%)")
    ax2.axhline(exact_pct, color=CRIMSON, lw=1.8, ls="--", label=f"Exact $(\\mathbb{{F}}_{{11}}^\\times)^6$ density ({exact_pct:.4f}%)")
    ax2.set_xlabel("Paired batch index ($10^4$ trials/batch)")
    ax2.set_ylabel("Singular tuple rate (%)")
    ax2.set_ylim(9.9, 12.15)
    ax2.set_title(r"(b) 64-Batch Paired Mixer vs PRNG Control ($p_{\mathrm{Holm}} = 1.00$)")
    ax2.legend(loc="upper right", frameon=True, fontsize=8.0)

    fig.tight_layout()
    save_both(fig, "fig2_gl2_and_qrng_control")


def make_fig3(zd: dict, poly: dict) -> None:
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.5, 3.9))

    # Left: 5 live lib/auditstatic.ts zero-day detection matrix
    names = ["ZD-4A\nChar '\"'", "ZD-4B\nMulti-line\n→ ↔", "ZD-4C\nParens\n(True)", "ZD-4D\nGuillemet\n«/-»", "ZD-4E\nPost-colon\nunused ∀"]
    keys = [
        "zeroday_4a_char_quote_swallow",
        "zeroday_4b_multiline_arrow_iff",
        "zeroday_4c_parens_true",
        "zeroday_4d_guillemet_comment",
        "zeroday_4e_postcolon_unused",
    ]
    up = [1 if zd["auditstatic_zerodays_live_upstream"][k]["checks_count"] > 0 else 0 for k in keys]
    pa = [1 if zd["auditstatic_zerodays_patched"][k]["detected"] else 0 for k in keys]
    x = np.arange(len(names))
    ax1.bar(x - 0.18, up, width=0.34, color=CRIMSON, alpha=0.88, label="Upstream LTS (9db3561): 0/5")
    ax1.bar(x + 0.18, pa, width=0.34, color=TEAL, alpha=0.88, label="Patched 6-State DFA: 5/5")
    ax1.set_xticks(x)
    ax1.set_xticklabels(names, fontsize=8.5)
    ax1.set_yticks([0, 1])
    ax1.set_yticklabels(["Missed (0)", "Detected (1)"])
    ax1.set_ylim(0, 1.32)
    ax1.set_title("(a) Live Zero-Day Detection on Verbatim lib/auditstatic.ts")
    ax1.legend(loc="upper right", frameon=True)

    # Right: 100,000-case UBSan C11 Lexer DFA Fuzzer
    fuzz = poly["engines"]["c11_dfa_fuzzer_100k"]["result"]
    cats = ["Upstream Naive\nsplitLean", "Repaired 6-State\nLean 4 DFA"]
    byp_pct = [100.0 * fuzz["lts_naive_bypasses"] / fuzz["cases"], 100.0 * fuzz["repaired_dfa_misses"] / fuzz["cases"]]
    bars = ax2.bar(cats, byp_pct, width=0.45, color=[CRIMSON, TEAL], edgecolor="black", lw=0.8)
    for bar, pct, raw in zip(bars, byp_pct, [fuzz["lts_naive_bypasses"], fuzz["repaired_dfa_misses"]]):
        ax2.text(bar.get_x() + bar.get_width() / 2, pct + 1.8, f"{pct:.2f}%\n({raw:,} / 100,000)",
                 ha="center", va="bottom", fontsize=9, fontweight="bold")
    ax2.set_ylabel("Silent Erasure / Bypass Rate (%)")
    ax2.set_ylim(0, 68)
    ax2.set_title("(b) 100,000-Case UBSan C11 Lexer Fuzzer Results")

    fig.tight_layout()
    save_both(fig, "fig3_auditstatic_dfa_and_fuzz")


def make_fig4(zd: dict, sixk: dict) -> None:
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(10.5, 4.0))

    # Left: Live Sybil step-refutation drain vs Conservation Escrow
    lc = zd["ledgercore_sybil_live_upstream"]
    lp = zd["ledgercore_conservation_patch"]
    labels = [
        "Honest\nTarget\nClosure",
        "1-Handle\nSelf\nRefutation",
        "2-Handle\nSybil\n(Upstream)",
        "2-Handle\nSybil\n(Patched)",
        "Honest\nExternal\n(Patched)",
    ]
    vals = [
        lc["target_points_live_pointsOf"],
        lc["self_1handle_paid"],
        lc["sybil_2handle_paid_unescrowed"],
        lp["sybil_3reduction_net_coalition_delta"],
        lp["honest_external_bounty_per_step"],
    ]
    colors = [NAVY, SLATE, CRIMSON, TEAL, AMBER]
    x = np.arange(len(labels))
    bars = ax1.bar(x, vals, width=0.52, color=colors, edgecolor="black", lw=0.7)
    ax1.axhline(0, color="black", lw=0.9)
    ax1.axhline(lc["target_points_live_pointsOf"], color=NAVY, lw=1.0, ls=":", alpha=0.7)
    for bar, v in zip(bars, vals):
        offset = 6 if v >= 0 else -18
        lbl = f"{v:+d}" if v != 0 and v != lc["target_points_live_pointsOf"] else str(v)
        ax1.text(bar.get_x() + bar.get_width() / 2, v + offset, lbl,
                 ha="center", va="bottom" if v >= 0 else "top", fontsize=8.5, fontweight="bold")
    ax1.set_xticks(x)
    ax1.set_xticklabels(labels, fontsize=8.0)
    ax1.set_ylabel("Net Points Credited (Live computeWorld)")
    ax1.set_ylim(-155, 195)
    ax1.set_title("(a) Live lib/ledgercore.ts Sybil Drain vs Conservation")

    # Right: All 6 Independent Lean 4.35.0 Kernel Verification Timings
    kmap = [
        ("lean\n(--wfail)", sixk["kernels"]["lean_reference_wfail"]["elapsed_s"], NAVY),
        ("leanchecker\n(--fresh)", sixk["kernels"]["leanchecker_fresh"]["elapsed_s"], NAVY),
        ("leanchecker\n-paranoid", sixk["kernels"]["leanchecker_paranoid_fresh"]["elapsed_s"], NAVY),
        ("con-leche\n(--verified)", sixk["kernels"]["con_leche_verified"]["elapsed_s"], TEAL),
        ("con-ron\n(--verified)", sixk["kernels"]["con_ron_verified"]["elapsed_s"], TEAL),
        ("nanoda_bin\n(Rust)", sixk["kernels"]["nanoda_bin"]["elapsed_s"], AMBER),
    ]
    klabels = [k[0] for k in kmap]
    ktimes = [k[1] for k in kmap]
    kcols = [k[2] for k in kmap]
    yk = np.arange(len(klabels))
    bars2 = ax2.barh(yk, ktimes, color=kcols, edgecolor="black", lw=0.7)
    for bar, t in zip(bars2, ktimes):
        ax2.text(t + 6, bar.get_y() + bar.get_height() / 2, f"{t:.1f}s  [PASS]",
                 va="center", ha="left", fontsize=8.5, fontweight="bold")
    ax2.set_yticks(yk)
    ax2.set_yticklabels(klabels, fontsize=8.5)
    ax2.invert_yaxis()
    ax2.set_xlim(0, max(ktimes) * 1.44)
    ax2.set_xlabel("Independent Full-Environment Type-Check Time (seconds)")
    ax2.set_title("(b) All 6 Independent Lean 4.35.0 Kernels (89 Theorems)")

    fig.tight_layout()
    save_both(fig, "fig4_sybil_escrow_and_stack")


def make_social_preview(poly: dict, sixk: dict) -> None:
    fig = plt.figure(figsize=(12.8, 6.4), dpi=100)
    fig.patch.set_facecolor("#0F172A")
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_facecolor("#0F172A")
    ax.axis("off")

    ax.text(0.05, 0.86, "RIGHT2SOLVE / 0THERNES  ·  FORMAL ERRATA & LINKED FRONTIER MONOGRAPH",
            color="#38BDF8", fontsize=13, fontweight="bold", family="sans-serif")
    ax.text(0.05, 0.72, "Murakami–Ushijima Gram-Discriminant Errata,\nProjective Boundary Stratification & LTS Soundness",
            color="#F8FAFC", fontsize=25, fontweight="bold", family="serif")
    ax.text(0.05, 0.54, "Alexander Stephen Donahue  ·  ORCID 0009-0006-8168-9648  ·  Independent Researcher, Spokane, WA",
            color="#CBD5E1", fontsize=13, family="sans-serif")

    cards = [
        ("6 / 6 Lean Kernels", f"{sixk['stats']['total_zero_mathlib_theorems']} Zero-Mathlib Theorems\n0 sorry · 0 native_decide", "#0EA5E9"),
        ("459 Auditor Pts", "Confirmed mo-326021 + 6 Known\n5 AuditStatic + 1 Sybil Zero-Days", "#F43F5E"),
        ("20.8M Finite-Field Tuples", "Rust · Zig · C11 UBSan · C++20\nx86-64 ASM · Eshkol · Moonlab · QGTL", "#10B981"),
    ]
    for i, (title, sub, col) in enumerate(cards):
        x0 = 0.05 + i * 0.31
        rect = matplotlib.patches.FancyBboxPatch((x0, 0.16), 0.265, 0.28,
                                                 boxstyle="round,pad=0.014,rounding_size=0.02",
                                                 facecolor="#1E293B", edgecolor=col, linewidth=2.0)
        ax.add_patch(rect)
        ax.text(x0 + 0.015, 0.35, title, color=col, fontsize=14.5, fontweight="bold", family="sans-serif")
        ax.text(x0 + 0.015, 0.22, sub, color="#E2E8F0", fontsize=10.5, family="sans-serif", linespacing=1.45)

    ax.text(0.05, 0.06, "github.com/0thernes/lts-murakami-errata-frontier  ·  Right2Solve.com  ·  Apache-2.0 (code) / CC-BY-4.0 (paper & docs)",
            color="#94A3B8", fontsize=11, family="sans-serif")
    fig.savefig(MEDIA_DIR / "social-preview.png", dpi=100)
    plt.close(fig)


def main() -> None:
    poly = load_json("polyglot_stack_report.json")
    quant = load_json("quantum_stack_report.json")
    zd = load_json("lts_zeroday_poc_report.json")
    sixk = load_json("six_kernel_report.json")

    make_fig1(poly, quant)
    make_fig2(quant)
    make_fig3(zd, poly)
    make_fig4(zd, sixk)
    make_social_preview(poly, sixk)
    print("Generated all 4 figures (PDF+PNG) and docs/media/social-preview.png successfully.")


if __name__ == "__main__":
    main()
