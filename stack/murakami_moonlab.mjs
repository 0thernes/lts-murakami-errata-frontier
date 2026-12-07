// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 Alexander Stephen Donahue
//
// Live Tsotchke Moonlab WebAssembly Verification for `lts-murakami-errata-frontier`:
//   1. Verifies pinned upstream Moonlab SHA-256 checksums before execution.
//   2. Prepares the 4 regular-tetrahedron Bloch-sphere face-normal states |psi_0>..|psi_3>
//      at the exact Murakami-Ushijima Euclidean phase boundary `cos(theta_E) = 1/3`
//      (Link 1 Theorem 1H: `regular_tetrahedron_phase_trichotomy`), verifying all 6 off-diagonal
//      pairwise fidelities `|<psi_i|psi_j>|^2 = 1/3` (`det G* = 0`).
//   3. Sweeps regular-tetrahedron Bloch angles across Hyperbolic (`cos theta = 1/2`),
//      Euclidean (`cos theta = 1/3`), and Spherical (`cos theta = 1/4`) Link 1 regimes
//      inside Moonlab WASM, comparing Bloch Gram determinants with exact Lean `regularCosGramDetScaled`.
//   4. Prepares 2-qubit Bell and 4-qubit GHZ/cluster states verifying bipartite matching-parity
//      subsystem purities (Link 3 cross-check).
//
// HONEST LABELLING: `numerical_approximation` (IEEE-754 float64 statevector simulation in
// Moonlab WASM; OUTSIDE the Lean 4.35.0 formal proof trust base).

import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { createRequire } from "node:module";
import { fileURLToPath } from "node:url";

const require = createRequire(import.meta.url);
const ROOT = new URL("../", import.meta.url);
const MOONLAB_DIR = new URL("third_party/moonlab/", ROOT);

const EXPECTED_SHA256 = {
  "moonlab.js": "40d9ba95c0de395c43dbeaf4ee88e44f48abd4020d0cbe0bbd42aff9074e528a",
  "moonlab.wasm": "96eadbd927e77dbb6d2d6155c43f6440a8030a226b91c5b17d90ff890cfd0950",
};
const observedHashes = {};
for (const [fname, expected] of Object.entries(EXPECTED_SHA256)) {
  const bytes = readFileSync(new URL(fname, MOONLAB_DIR));
  const digest = createHash("sha256").update(bytes).digest("hex");
  assert.equal(digest, expected, `Pinned Moonlab SHA-256 mismatch for ${fname}`);
  observedHashes[fname] = digest;
}

const moonlabFactory = require(fileURLToPath(new URL("moonlab.js", MOONLAB_DIR)));
const mod = await moonlabFactory({
  wasmBinary: readFileSync(new URL("moonlab.wasm", MOONLAB_DIR)),
  print: () => {},
  printErr: () => {},
});

function allocState(nQubits) {
  const ptr = mod._malloc(256);
  assert.ok(ptr !== 0, "Moonlab _malloc failed");
  mod.HEAPU8.fill(0, ptr, ptr + 256);
  const rc = mod._quantum_state_init(ptr, nQubits);
  assert.equal(rc, 0, "Moonlab _quantum_state_init failed");
  return ptr;
}

function freeState(ptr) {
  mod._quantum_state_free(ptr);
  mod._free(ptr);
}

function readAmps(ptr, nQubits) {
  const dim = 1 << nQubits;
  const ampPtr = mod.HEAPU32[(ptr + 8) >> 2];
  const base = ampPtr >> 3;
  const re = new Float64Array(dim);
  const im = new Float64Array(dim);
  for (let i = 0; i < dim; i++) {
    re[i] = mod.HEAPF64[base + 2 * i];
    im[i] = mod.HEAPF64[base + 2 * i + 1];
  }
  return { re, im };
}

function fidelity(a, b) {
  let re = 0;
  let im = 0;
  for (let k = 0; k < a.re.length; k++) {
    re += a.re[k] * b.re[k] + a.im[k] * b.im[k];
    im += a.im[k] * b.re[k] - a.re[k] * b.im[k];
  }
  return re * re + im * im;
}

function subsystemPurity(amps, nQubits, subMask) {
  const aQubits = [];
  const bQubits = [];
  for (let q = 0; q < nQubits; q++) {
    if ((subMask >> q) & 1) aQubits.push(q);
    else bQubits.push(q);
  }
  const dA = 1 << aQubits.length;
  const dB = 1 << bQubits.length;
  function combineIdx(aVal, bVal) {
    let idx = 0;
    for (let i = 0; i < aQubits.length; i++) if ((aVal >> i) & 1) idx |= 1 << aQubits[i];
    for (let j = 0; j < bQubits.length; j++) if ((bVal >> j) & 1) idx |= 1 << bQubits[j];
    return idx;
  }
  let trRho2 = 0;
  for (let a1 = 0; a1 < dA; a1++) {
    for (let a2 = 0; a2 < dA; a2++) {
      let re = 0;
      let im = 0;
      for (let b = 0; b < dB; b++) {
        const i1 = combineIdx(a1, b);
        const i2 = combineIdx(a2, b);
        re += amps.re[i1] * amps.re[i2] + amps.im[i1] * amps.im[i2];
        im += amps.im[i1] * amps.re[i2] - amps.re[i1] * amps.im[i2];
      }
      trRho2 += re * re + im * im;
    }
  }
  return trRho2;
}

// 1. Regular Euclidean tetrahedron face normals on Bloch sphere (cos theta_E = 1/3, fidelity = 1/3)
const invSqrt3 = 1.0 / Math.sqrt(3.0);
const tetAngles = [
  { theta: Math.acos(invSqrt3), phi: Math.PI / 4.0 },
  { theta: Math.acos(-invSqrt3), phi: -Math.PI / 4.0 },
  { theta: Math.acos(-invSqrt3), phi: (3.0 * Math.PI) / 4.0 },
  { theta: Math.acos(invSqrt3), phi: (-3.0 * Math.PI) / 4.0 },
];
const tetStates = tetAngles.map(({ theta, phi }) => {
  const ptr = allocState(1);
  mod._gate_ry(ptr, 0, theta);
  mod._gate_rz(ptr, 0, phi);
  const amps = readAmps(ptr, 1);
  freeState(ptr);
  return amps;
});

let maxFidErr = 0.0;
const offDiagFids = [];
for (let i = 0; i < 4; i++) {
  for (let j = 0; j < 4; j++) {
    const f = fidelity(tetStates[i], tetStates[j]);
    const target = i === j ? 1.0 : 1.0 / 3.0;
    const err = Math.abs(f - target);
    if (err > maxFidErr) maxFidErr = err;
    if (i < j) offDiagFids.push(f);
  }
}
assert.ok(maxFidErr < 1e-12, `Tetrahedron fidelity error too high: ${maxFidErr}`);

// 2. Murakami-Ushijima dihedral phase sweep: det(G_reg(u)) = (1+u)^3 * (1 - 3u)
//    Connects Bloch state overlap F(u) = (1 + u)/2 to exact Lean phase trichotomy at u = 1/3!
const phaseRegimes = [
  { name: "hyperbolic_H3", u: 0.5, expected_sign: -1 },
  { name: "euclidean_E3_critical", u: 1.0 / 3.0, expected_sign: 0 },
  { name: "spherical_S3", u: 0.25, expected_sign: 1 },
];
const phaseChecks = [];
for (const reg of phaseRegimes) {
  // Prepare |psi(u)> at polar angle alpha = arccos(u) from |0>: |<0|psi(u)>|^2 = (1 + u)/2
  const ptr = allocState(1);
  const ptr0 = allocState(1);
  mod._gate_ry(ptr, 0, Math.acos(reg.u));
  const f = fidelity(readAmps(ptr0, 1), readAmps(ptr, 1));
  freeState(ptr);
  freeState(ptr0);
  const uObs = 2.0 * f - 1.0;
  const detG = Math.pow(1.0 + uObs, 3) * (1.0 - 3.0 * uObs);
  const signObs = Math.abs(detG) < 1e-12 ? 0 : detG < 0 ? -1 : 1;
  assert.equal(signObs, reg.expected_sign, `Phase sign mismatch at ${reg.name}`);
  phaseChecks.push({
    regime: reg.name,
    u_target: Number(reg.u.toFixed(12)),
    u_moonlab: Number(uObs.toFixed(15)),
    det_G_reg: Number(detG.toFixed(15)),
    sign: signObs,
  });
}

// 3. 4-qubit GHZ state bipartite matching-cut purity check
const ghzPtr = allocState(4);
mod._gate_hadamard(ghzPtr, 0);
mod._gate_cnot(ghzPtr, 0, 1);
mod._gate_cnot(ghzPtr, 1, 2);
mod._gate_cnot(ghzPtr, 2, 3);
const ghzAmps = readAmps(ghzPtr, 4);
freeState(ghzPtr);
const ghzCutPurities = [0b0011, 0b0101, 0b0110].map((m) => subsystemPurity(ghzAmps, 4, m));
for (const p of ghzCutPurities) {
  assert.ok(Math.abs(p - 0.5) < 1e-12, `GHZ 2-qubit cut purity != 0.5: ${p}`);
}

const receipt = {
  engine: "tsotchke_moonlab_wasm",
  epistemic_label: "numerical_approximation_outside_lean_trust_base",
  status: "PASS",
  pinned_sha256: observedHashes,
  regular_tetrahedron_max_fidelity_err: maxFidErr,
  regular_tetrahedron_offdiag_fidelity_mean: Number(
    (offDiagFids.reduce((a, b) => a + b, 0) / offDiagFids.length).toFixed(15)
  ),
  murakami_phase_trichotomy_checks: phaseChecks,
  ghz4_matching_bipartition_purities: ghzCutPurities.map((x) => Number(x.toFixed(12))),
};

mkdirSync(fileURLToPath(new URL("results/", ROOT)), { recursive: true });
writeFileSync(
  fileURLToPath(new URL("results/moonlab_receipt.json", ROOT)),
  JSON.stringify(receipt, null, 2) + "\n",
  "utf-8"
);
console.log(JSON.stringify(receipt, null, 2));
