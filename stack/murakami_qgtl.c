/* SPDX-License-Identifier: Apache-2.0
 * Copyright (c) 2026 Alexander Stephen Donahue
 *
 * Tsotchke QGTL Differential-Geometry Stage for `lts-murakami-errata-frontier`:
 * Linked against unmodified vendored MIT
 *   `third_party/qgtl/src/quantum_geometric/distributed/differential_geometry.c`.
 *
 * Computes exact Fubini-Study projective Hilbert-space geometry aligned with Link 1:
 *   1. All 6 pairwise Fubini-Study geodesic distances among the 4 regular Euclidean
 *      tetrahedron Bloch normals (`cos theta_E = 1/3`, Murakami-Ushijima critical point):
 *      exact value arccos(1/sqrt(3)) = 0.9553166181245093 rad.
 *   2. Exact Fubini-Study distances for the Murakami-Ushijima dihedral trichotomy
 *      (`u = cos theta in {1/2, 1/3, 1/4}`): `d_FS(|0>, |psi(u)>) = arccos(sqrt((1+u)/2))`.
 *   3. Continuous Fubini-Study quantum metric `g_{tt}(theta) = 1/4` along the Bloch
 *      geodesic connecting the Hyperbolic (`u=1/2`), Euclidean (`u=1/3`), and Spherical (`u=1/4`)
 *      Murakami-Ushijima regimes via QGTL finite differences.
 *
 * HONEST LABELLING: `numerical_approximation` (IEEE-754 float64 differential geometry via QGTL;
 * NOT quantum hardware and OUTSIDE the Lean 4.35.0 formal proof trust base).
 */
#include "quantum_geometric/distributed/differential_geometry.h"
#include <math.h>
#include <stdio.h>
#include <stdlib.h>

#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif

int main(void) {
    diffgeo_engine_t *eng = diffgeo_engine_create();
    if (!eng) {
        fprintf(stderr, "[qgtl] FAIL diffgeo_engine_create\n");
        return 1;
    }

    /* 1. Regular Euclidean tetrahedron face normals in CP^1 (cos theta = 1/3) */
    const double inv_s3 = 1.0 / sqrt(3.0);
    const double thetas[4] = {
        acos(inv_s3), acos(-inv_s3), acos(-inv_s3), acos(inv_s3)
    };
    const double phis[4] = {
        M_PI / 4.0, -M_PI / 4.0, 3.0 * M_PI / 4.0, -3.0 * M_PI / 4.0
    };
    diffgeo_point_t *qpts[4];
    for (int i = 0; i < 4; ++i) {
        ComplexDouble v[2];
        v[0].real = cos(thetas[i] * 0.5);
        v[0].imag = 0.0;
        v[1].real = sin(thetas[i] * 0.5) * cos(phis[i]);
        v[1].imag = sin(thetas[i] * 0.5) * sin(phis[i]);
        qpts[i] = diffgeo_point_create(eng, v, 2);
    }

    const double q_exact = acos(inv_s3);
    double q_max_err = 0.0;
    for (int i = 0; i < 4; ++i) {
        for (int j = i + 1; j < 4; ++j) {
            double d = diffgeo_distance(eng, qpts[i], qpts[j]);
            double e = fabs(d - q_exact);
            if (e > q_max_err) q_max_err = e;
        }
    }
    for (int i = 0; i < 4; ++i) diffgeo_point_destroy(qpts[i]);

    /* 2. Dihedral phase trichotomy Fubini-Study distances at u = 1/2, 1/3, 1/4 */
    const double us[3] = {0.5, 1.0 / 3.0, 0.25};
    double fs_dists[3], fs_errs[3];
    ComplexDouble v0[2] = {{1.0, 0.0}, {0.0, 0.0}};
    diffgeo_point_t *p0 = diffgeo_point_create(eng, v0, 2);
    for (int k = 0; k < 3; ++k) {
        double alpha = acos(us[k]);
        ComplexDouble vk[2] = {{cos(alpha * 0.5), 0.0}, {sin(alpha * 0.5), 0.0}};
        diffgeo_point_t *pk = diffgeo_point_create(eng, vk, 2);
        fs_dists[k] = diffgeo_distance(eng, p0, pk);
        double exact = acos(sqrt((1.0 + us[k]) * 0.5));
        fs_errs[k] = fabs(fs_dists[k] - exact);
        diffgeo_point_destroy(pk);
    }
    diffgeo_point_destroy(p0);

    /* 3. Fubini-Study metric g_{tt}(theta) = 1/4 across Murakami dihedral geodesic */
    const double dt = 1e-4;
    const int N_PTS = 21;
    double g_mean = 0.0;
    double g_max_err = 0.0;
    for (int m = 0; m < N_PTS; ++m) {
        double th = (M_PI * (double)m) / (double)(N_PTS - 1);
        ComplexDouble vm[2] = {{cos((th - dt) * 0.5), 0.0}, {sin((th - dt) * 0.5), 0.0}};
        ComplexDouble vp[2] = {{cos((th + dt) * 0.5), 0.0}, {sin((th + dt) * 0.5), 0.0}};
        diffgeo_point_t *pm = diffgeo_point_create(eng, vm, 2);
        diffgeo_point_t *pp = diffgeo_point_create(eng, vp, 2);
        double d = diffgeo_distance(eng, pm, pp);
        double g = (d / (2.0 * dt)) * (d / (2.0 * dt));
        g_mean += g;
        double err = fabs(g - 0.25);
        if (err > g_max_err) g_max_err = err;
        diffgeo_point_destroy(pm);
        diffgeo_point_destroy(pp);
    }
    g_mean /= (double)N_PTS;
    diffgeo_engine_destroy(eng);

    if (q_max_err > 1e-12 || fs_errs[0] > 1e-12 || fs_errs[1] > 1e-12 || fs_errs[2] > 1e-12 || g_max_err > 1e-6) {
        fprintf(stderr, "[qgtl] FAIL accuracy threshold\n");
        return 2;
    }

    printf("{\n");
    printf("  \"engine\": \"tsotchke_qgtl_c11_differential_geometry\",\n");
    printf("  \"epistemic_label\": \"numerical_approximation_outside_lean_trust_base\",\n");
    printf("  \"status\": \"PASS\",\n");
    printf("  \"tetrahedron_cp1_pairs\": 6,\n");
    printf("  \"tetrahedron_cp1_exact_rad\": %.15f,\n", q_exact);
    printf("  \"tetrahedron_cp1_max_err\": %.3e,\n", q_max_err);
    printf("  \"phase_trichotomy_fubini_study_rad\": {\"hyperbolic_u_half\": %.15f, \"euclidean_u_third\": %.15f, \"spherical_u_quarter\": %.15f},\n",
           fs_dists[0], fs_dists[1], fs_dists[2]);
    printf("  \"phase_trichotomy_max_err\": %.3e,\n",
           fmax(fs_errs[0], fmax(fs_errs[1], fs_errs[2])));
    printf("  \"fubini_study_metric_g_tt_mean\": %.12f,\n", g_mean);
    printf("  \"fubini_study_metric_max_err\": %.3e\n", g_max_err);
    printf("}\n");
    return 0;
}
