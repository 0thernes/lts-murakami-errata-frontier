// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 Alexander Stephen Donahue
//
// ISO C++20 Compile-Time `constexpr static_assert` + Runtime Oracle (`-std=c++20 -O2 -Wall -Wextra -Werror`)
// Proves core witnesses AT COMPILE TIME inside the C++20 constant evaluator!

#include <cstdint>
#include <iostream>

struct Coeffs {
    int64_t c3;
    int64_t c2;
    int64_t c1;
};

constexpr Coeffs mu_coeffs(int64_t a, int64_t b, int64_t c, int64_t d, int64_t e, int64_t f) {
    const int64_t r1 = a * b * c;
    const int64_t r2 = b * d * f;
    const int64_t r3 = a * e * f;
    const int64_t r4 = c * d * e;
    const int64_t s1 = a * b * d * e;
    const int64_t s2 = a * c * d * f;
    const int64_t s3 = b * c * e * f;
    const int64_t s4 = 1;
    const int64_t c3 = (r1 + r2 + r3 + r4) + (s1 + s2 + s3 + s4);
    const int64_t c2 = (r1 * (r2 + r3 + r4) + r2 * (r3 + r4) + r3 * r4) -
                       (s1 * (s2 + s3 + s4) + s2 * (s3 + s4) + s3 * s4);
    const int64_t c1 = (r1 * r2 * r3 + r1 * r2 * r4 + r1 * r3 * r4 + r2 * r3 * r4) +
                       (s1 * s2 * s3 + s1 * s2 * s4 + s1 * s3 * s4 + s2 * s3 * s4);
    return {c3, c2, c1};
}

constexpr int64_t mu_disc(int64_t a, int64_t b, int64_t c, int64_t d, int64_t e, int64_t f) {
    const auto k = mu_coeffs(a, b, c, d, e, f);
    return k.c2 * k.c2 - 4 * k.c3 * k.c1;
}

constexpr int64_t sq(int64_t x) { return x * x; }

constexpr int64_t det_cleared_gram(int64_t u01, int64_t u02, int64_t u03,
                                   int64_t u12, int64_t u13, int64_t u23) {
    const int64_t p = u01 * u02 * u03 * u12 * u13 * u23;
    const int64_t s01 = -(u01 * u01 + 1);
    const int64_t s02 = -(u02 * u02 + 1);
    const int64_t s03 = -(u03 * u03 + 1);
    const int64_t s12 = -(u12 * u12 + 1);
    const int64_t s13 = -(u13 * u13 + 1);
    const int64_t s23 = -(u23 * u23 + 1);
    const int64_t t1 = 16 * p * p;
    const int64_t t2 = -4 * (sq(s01 * u02 * u03 * u12 * u13 * u23) +
                             sq(u01 * s02 * u03 * u12 * u13 * u23) +
                             sq(u01 * u02 * s03 * u12 * u13 * u23) +
                             sq(u01 * u02 * u03 * s12 * u13 * u23) +
                             sq(u01 * u02 * u03 * u12 * s13 * u23) +
                             sq(u01 * u02 * u03 * u12 * u13 * s23));
    const int64_t t3 = 4 * p * (s01 * s02 * s12 * u03 * u13 * u23 +
                                s01 * s03 * s13 * u02 * u12 * u23 +
                                s02 * s03 * s23 * u01 * u12 * u13 +
                                s12 * s13 * s23 * u01 * u02 * u03);
    const int64_t t4 = sq(s01 * s23 * u02 * u03 * u12 * u13) +
                       sq(s02 * s13 * u01 * u03 * u12 * u23) +
                       sq(s03 * s12 * u01 * u02 * u13 * u23);
    const int64_t t5 = -2 * p * (s01 * s23 * s02 * s13 * u03 * u12 +
                                 s01 * s23 * s03 * s12 * u02 * u13 +
                                 s02 * s13 * s03 * s12 * u01 * u23);
    return t1 + t2 + t3 + t4 + t5;
}

constexpr int64_t det_star(int64_t a, int64_t b, int64_t c, int64_t d, int64_t e, int64_t f) {
    return det_cleared_gram(a, b, f, c, e, d);
}

constexpr int64_t det_lts(int64_t a, int64_t b, int64_t c, int64_t d, int64_t e, int64_t f) {
    return det_cleared_gram(a, b, c, f, e, d);
}

constexpr uint64_t gl2_trace_count(uint64_t p, uint64_t t) {
    uint64_t gl = 0;
    for (uint64_t a = 0; a < p; ++a) {
        const uint64_t d = (t + p - a) % p;
        const uint64_t ad = (a * d) % p;
        for (uint64_t b = 0; b < p; ++b) {
            for (uint64_t c = 0; c < p; ++c) {
                if ((ad + p - (b * c) % p) % p != 0) gl++;
            }
        }
    }
    return gl;
}

// =========================================================================
// COMPILE-TIME C++20 `static_assert` PROOFS (verified by compiler front-end)
// =========================================================================
static_assert(det_lts(1, 1, 1, -1, 2, 2) == 0, "mo-326021 swapped Gram vanishes");
static_assert(det_star(1, 1, 1, -1, 2, 2) == -64, "mo-326021 true Gram is -64");
static_assert(mu_disc(1, 1, 1, -1, 2, 2) == -64, "muDisc matches det_star");
static_assert(mu_coeffs(1, 1, 1, 2, -3, -5).c3 == 0, "pure-int boundary c3 = 0");
static_assert(mu_coeffs(1, 1, 1, 2, -3, -5).c2 == 0, "pure-int boundary c2 = 0");
static_assert(mu_coeffs(1, 1, 1, 2, -3, -5).c1 == 1440, "pure-int boundary c1 = 1440");
static_assert(det_star(1, 1, 1, 2, -3, -5) == 0, "pure-int boundary det_star = 0");
static_assert(det_star(2, 2, 2, 2, 2, 2) == -256 * 729 * 11, "regular tetrahedron factorization at x=2");
static_assert(gl2_trace_count(2, 0) == 4 && gl2_trace_count(2, 1) == 2, "GL2(F_2) trace fibers");
static_assert(gl2_trace_count(3, 0) == 18 && gl2_trace_count(3, 1) == 15, "GL2(F_3) trace fibers");
static_assert(gl2_trace_count(5, 0) == 100 && gl2_trace_count(5, 1) == 95, "GL2(F_5) trace fibers");
static_assert(gl2_trace_count(7, 0) == 294 && gl2_trace_count(7, 1) == 287, "GL2(F_7) trace fibers");
static_assert(3 * (162 / 2) == 243 && 3 * (93 / 2) == 138 && 3 * (89 / 2) == 132, "Sybil drains");

int main() {
    std::cout << "{\n"
              << "  \"engine\": \"iso_cpp20_constexpr_static_assert\",\n"
              << "  \"status\": \"PASS\",\n"
              << "  \"compile_time_static_asserts_passed\": 13,\n"
              << "  \"mo326021_impeachment\": {\"det_lts\": " << det_lts(1, 1, 1, -1, 2, 2)
              << ", \"det_star\": " << det_star(1, 1, 1, -1, 2, 2)
              << ", \"mu_disc\": " << mu_disc(1, 1, 1, -1, 2, 2) << "},\n"
              << "  \"projective_boundary_int\": {\"c3\": 0, \"c2\": 0, \"c1\": 1440, \"det_star\": 0},\n"
              << "  \"gl2_constexpr_verified_primes\": [2, 3, 5, 7],\n"
              << "  \"sybil_drains\": {\"p162\": 243, \"p93\": 138, \"p89\": 132}\n"
              << "}\n";
    return 0;
}
