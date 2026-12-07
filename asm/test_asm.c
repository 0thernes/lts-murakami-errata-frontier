/* SPDX-License-Identifier: Apache-2.0
 * Copyright (c) 2026 Alexander Stephen Donahue
 *
 * C harness linking against hand-written NASM x86-64 Assembly (`asm/murakami_x64.asm`).
 */
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>

extern int64_t mu_disc_x64(const int64_t v[6]);
extern uint64_t gl2_trace_x64(uint64_t p, uint64_t t);

int main(void) {
    const int64_t w_imp[6] = {1, 1, 1, -1, 2, 2};
    const int64_t w_bnd[6] = {1, 1, 1, 2, -3, -5};
    const int64_t w_reg2[6] = {2, 2, 2, 2, 2, 2};

    int64_t d_imp = mu_disc_x64(w_imp);
    int64_t d_bnd = mu_disc_x64(w_bnd);
    int64_t d_reg2 = mu_disc_x64(w_reg2);

    if (d_imp != -64 || d_bnd != 0 || d_reg2 != -256LL * 729LL * 11LL) {
        fprintf(stderr, "FAIL asm mu_disc_x64: %" PRId64 " %" PRId64 " %" PRId64 "\n",
                d_imp, d_bnd, d_reg2);
        return 1;
    }

    const uint64_t primes[6] = {2, 3, 5, 7, 11, 13};
    uint64_t tr0_vals[6], tr1_vals[6];
    for (int i = 0; i < 6; ++i) {
        uint64_t p = primes[i];
        uint64_t g0 = gl2_trace_x64(p, 0);
        uint64_t g1 = gl2_trace_x64(p, 1);
        if (g0 != p * p * p - p * p || g1 != p * p * p - p * p - p) {
            fprintf(stderr, "FAIL asm gl2_trace_x64 p=%" PRIu64 "\n", p);
            return 2;
        }
        tr0_vals[i] = g0;
        tr1_vals[i] = g1;
    }

    /* Composite p = 4 counterexample: gl2(4, 0) = 64 - 20 = 44 != 48 */
    uint64_t g4_0 = gl2_trace_x64(4, 0);
    if (g4_0 != 44) {
        fprintf(stderr, "FAIL asm gl2_trace_x64(4,0)=%" PRIu64 "\n", g4_0);
        return 3;
    }

    printf("{\n");
    printf("  \"engine\": \"nasm_x86_64_win64_asm\",\n");
    printf("  \"status\": \"PASS\",\n");
    printf("  \"mu_disc_x64_impeachment\": %" PRId64 ",\n", d_imp);
    printf("  \"mu_disc_x64_projective_boundary\": %" PRId64 ",\n", d_bnd);
    printf("  \"mu_disc_x64_regular_x2\": %" PRId64 ",\n", d_reg2);
    printf("  \"gl2_x64_p2_tr0\": %" PRIu64 ",\n", tr0_vals[0]);
    printf("  \"gl2_x64_p2_tr1\": %" PRIu64 ",\n", tr1_vals[0]);
    printf("  \"gl2_x64_p13_tr0\": %" PRIu64 ",\n", tr0_vals[5]);
    printf("  \"gl2_x64_p13_tr1\": %" PRIu64 ",\n", tr1_vals[5]);
    printf("  \"gl2_x64_composite_p4_tr0\": %" PRIu64 "\n", g4_0);
    printf("}\n");
    return 0;
}
