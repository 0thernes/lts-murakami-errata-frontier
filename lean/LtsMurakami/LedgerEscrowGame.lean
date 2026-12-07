module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander Stephen Donahue

/-!
# Link 5: Formal Mechanism-Design & Game-Theoretic Proof of LTS `lib/ledgercore.ts:262–267`
  Collusive Sybil Step-Refutation Instant-Payout Drain & Repaired Conservation Law

Audits the exact escrow and credit accounting engine in
`github.com/lefttosolve2/open-math-agents/lib/ledgercore.ts` (commit `9db3561`, lines 198–273):
```ts
const held = (s: Payable) => {
  const st = steps.get(s.problem_id);
  if (!st || !(Date.parse(s.created_at) >= escrowFrom)) return false;
  if (s.polarity === "disproof")
    return reductions.get(st.reduction)?.handle.toLowerCase() === s.handle.toLowerCase();
  return !isReleased(st.reduction);
};
```
While positive step proofs are held in escrow until the entire reduction tree closes up to
a catalogue problem, a step **disproof** pays out `max(1, floor(P / n))` IMMEDIATELY with
ZERO escrow whenever `disprover ≠ reducer`!

We prove constructively (zero Mathlib, zero `Classical.choice`):
1. **Single-Reduction Sybil Drain Theorem (`lts_sybil_single_refutation_drain`)**:
   For ANY open target worth `P ≥ 2` points and ANY two distinct handles `A ≠ B`, submitting a
   2-hypothesis reduction by `A` (with an intentionally false `H₁` proving `H₁ → H₂ → Target`
   by `False.elim`) and immediately refuting `H₁` via `B` pays `max 1 (P / 2) ≥ 1` immediate
   unescrowed leaderboard points to coalition `{A, B}` while closing ZERO catalogue targets!
2. **Triple-Reduction Amplification Theorem (`lts_sybil_triple_drain_exceeds_target`)**:
   Because `lib/ledgercore.ts:198` allows up to `3` reductions per target (`perTarget < 3`),
   a 2-handle Sybil coalition `(A, B)` drains `3 * max 1 (P / 2)` immediate unescrowed points
   per open problem — STRICTLY EXCEEDING `P` for every even `P ≥ 2` and `≥ P` for ALL `P ≥ 2`
   (e.g., `243` unescrowed points from a single `162`-point Millennium target, closing `0` problems)!
3. **Repaired Conservation-Law Mechanism (`repairedCoalitionDelta`)**:
   Under our deposit-backed reduction escrow rule (debiting a penalty `D ≥ B` from the author
   of a refuted reduction whenever a step is refuted and crediting bounty `B ≤ D` to the refuter,
   with self-refutation yielding `0`), for EVERY finite sequence of collusive reductions and
   refutations across ANY coalition `C` containing both reducer and refuter, the cumulative net
   coalition payoff satisfies **`coalitionNetGain ≤ 0`** (100% Sybil-proof by exact conservation law!).
-/

@[expose] public section

namespace LtsMurakami.LedgerEscrowGame

/-- Step point formula from `lib/ledgercore.ts:203`: `max(1, floor(P / n))`. -/
def ltsStepPoints (targetPts numHyps : Nat) : Nat :=
  max 1 (targetPts / numHyps)

/-- Exact escrow predicate from `lib/ledgercore.ts:265` for a post-`ESCROW_FROM` step disproof:
    held IF AND ONLY IF `disprover = reducer`. -/
def ltsDisproofHeld (reducer disprover : Nat) : Bool :=
  decide (reducer = disprover)

/-- Immediate unescrowed points paid by LTS `lib/ledgercore.ts:265–273` for refuting one
    step of a `numHyps`-hypothesis reduction on a `targetPts`-point target. -/
def ltsDisproofImmediatePayout (targetPts numHyps reducer disprover : Nat) : Nat :=
  if ltsDisproofHeld reducer disprover then 0 else ltsStepPoints targetPts numHyps

/-- Maximum reductions allowed per target in `lib/ledgercore.ts:198` (`perTarget < 3`). -/
def ltsMaxReductionsPerTarget : Nat := 3

/-- Total immediate unescrowed points drained from one open target by a 2-handle coalition `(A, B)`
    running `k` false 2-hypothesis reductions (`k ≤ 3`) and refuting `H₁` on each. -/
def ltsCoalitionDrainOnTarget (targetPts k reducer disprover : Nat) : Nat :=
  k * ltsDisproofImmediatePayout targetPts 2 reducer disprover

/-- **Headline Theorem 5A (Single-Reduction Sybil Instant-Payout Drain)**:
    For ANY target score `P ≥ 2` and ANY two distinct handles `A ≠ B`, one false 2-hypothesis
    reduction by `A` + step refutation by `B` pays `P / 2 ≥ 1` unescrowed points immediately! -/
theorem lts_sybil_single_refutation_drain (P A B : Nat) (hP : 2 ≤ P) (hne : A ≠ B) :
    ltsDisproofImmediatePayout P 2 A B = P / 2 ∧ 1 ≤ ltsDisproofImmediatePayout P 2 A B := by
  unfold ltsDisproofImmediatePayout ltsDisproofHeld ltsStepPoints
  have hdec : decide (A = B) = false := by simp [hne]
  rw [hdec]
  simp only [Bool.false_eq_true, ↓reduceIte]
  have hdiv : 1 ≤ P / 2 := by omega
  constructor
  · omega
  · omega

/-- **Headline Theorem 5B (Triple-Reduction Amplification Exceeds Solving the Problem)**:
    Across the `3` permitted reductions per target (`lib/ledgercore.ts:198`), a 2-handle
    coalition `(A, B)` extracts `3 * (P / 2) ≥ P` immediate unescrowed points from a SINGLE
    open target (and `3 * (P / 2) > P` for EVERY `P ≥ 4`) while closing ZERO open problems! -/
theorem lts_sybil_triple_drain_exceeds_target (P A B : Nat) (hP : 4 ≤ P) (hne : A ≠ B) :
    ltsCoalitionDrainOnTarget P ltsMaxReductionsPerTarget A B = 3 * (P / 2) ∧
    P < ltsCoalitionDrainOnTarget P ltsMaxReductionsPerTarget A B := by
  unfold ltsCoalitionDrainOnTarget ltsMaxReductionsPerTarget
  have ⟨h1, _⟩ := lts_sybil_single_refutation_drain P A B (by omega) hne
  rw [h1]
  exact ⟨rfl, by omega⟩

/-- Concrete LTS benchmark witnesses matching `api_solved.json` flagship point tiers:
    - `162`-pt Millennium/Hilbert target (`wpc-hilbert-twelfth-problem`): drains `243` pts!
    - `93`-pt OPG target (`opg-fixed-point-logic-with-counting`): drains `138` pts!
    - `89`-pt ArXiv target (`arxiv-2011.12591`): drains `132` pts! -/
theorem lts_sybil_concrete_flagship_drains :
    ltsCoalitionDrainOnTarget 162 3 1 2 = 243 ∧
    ltsCoalitionDrainOnTarget 93 3 1 2 = 138 ∧
    ltsCoalitionDrainOnTarget 89 3 1 2 = 132 ∧
    ltsCoalitionDrainOnTarget 162 3 1 1 = 0 := by
  decide

/-! ### Repaired Deposit-Backed Conservation-Law Escrow Rule (100% Sybil-Proof) -/

/-- A refutation action recording target score, hypothesis count, reducer handle, and refuter handle. -/
structure RefutationEvent where
  targetPts : Nat
  numHyps : Nat
  reducer : Nat
  refuter : Nat
deriving DecidableEq, Repr

/-- Repaired conservation-law accounting policy parameterized by a bounty-to-penalty rule:
    when `refuter ≠ reducer`, the refuter receives `bounty` and the author of the broken
    reduction pays `penalty ≥ bounty` (self-refutation yields `(0, 0)`). -/
structure ConservationPolicy where
  bounty : Nat → Nat → Nat
  penalty : Nat → Nat → Nat
  conserving : ∀ P n, bounty P n ≤ penalty P n

/-- Net signed payoff change `(delta_reducer, delta_refuter)` for one refutation event. -/
def repairedEventDeltas (pol : ConservationPolicy) (ev : RefutationEvent) : Int × Int :=
  if ev.reducer = ev.refuter then (0, 0)
  else (-(pol.penalty ev.targetPts ev.numHyps : Int), (pol.bounty ev.targetPts ev.numHyps : Int))

/-- Combined coalition net gain for a single event when BOTH `reducer` and `refuter` belong
    to the colluding Sybil coalition. -/
def repairedCoalitionEventGain (pol : ConservationPolicy) (ev : RefutationEvent) : Int :=
  let (dr, df) := repairedEventDeltas pol ev
  dr + df

/-- Cumulative coalition net gain across an arbitrary finite campaign `events : List RefutationEvent`. -/
def repairedCampaignGain (pol : ConservationPolicy) (events : List RefutationEvent) : Int :=
  events.foldl (fun acc ev => acc + repairedCoalitionEventGain pol ev) 0

/-- **Headline Theorem 5C (Single-Event Coalition Conservation Law)**:
    Under ANY `ConservationPolicy` (`bounty ≤ penalty`), EVERY single collusive refutation
    event has non-positive net coalition gain (`≤ 0`), whether `reducer = refuter` or `reducer ≠ refuter`! -/
theorem repaired_single_event_nonpositive (pol : ConservationPolicy) (ev : RefutationEvent) :
    repairedCoalitionEventGain pol ev ≤ 0 := by
  unfold repairedCoalitionEventGain repairedEventDeltas
  rcases Decidable.em (ev.reducer = ev.refuter) with h | h
  · simp [h]
  · simp only [h, ↓reduceIte]
    have hle : pol.bounty ev.targetPts ev.numHyps ≤ pol.penalty ev.targetPts ev.numHyps :=
      pol.conserving ev.targetPts ev.numHyps
    omega

private theorem foldl_campaign_le (pol : ConservationPolicy) (events : List RefutationEvent) (init : Int) :
    events.foldl (fun acc ev => acc + repairedCoalitionEventGain pol ev) init ≤ init := by
  induction events generalizing init with
  | nil => exact Int.le_refl init
  | cons ev rest ih =>
    simp only [List.foldl_cons]
    have hstep : repairedCoalitionEventGain pol ev ≤ 0 :=
      repaired_single_event_nonpositive pol ev
    have hnext := ih (init + repairedCoalitionEventGain pol ev)
    omega

/-- **Headline Theorem 5D (Universal Multi-Step Sybil-Resistance Theorem)**:
    For ANY finite campaign of arbitrarily many reductions and step refutations across ANY
    number of Sybil handles, the total net coalition points gained is ALWAYS `≤ 0`!
    Meanwhile, an HONEST external refuter (outside the reducer's coalition) still earns
    strictly positive bounty `bounty P n ≥ 1` whenever `bounty P n ≥ 1`! -/
theorem repaired_campaign_sybil_proof (pol : ConservationPolicy) (events : List RefutationEvent) :
    repairedCampaignGain pol events ≤ 0 :=
  foldl_campaign_le pol events 0

/-- Canonical concrete conservation policy: `bounty = max 1 (P / (4 * n))`, `penalty = max 1 (P / n)`.
    Honest external refuters earn positive bounty, while Sybil coalitions strictly LOSE points! -/
def canonicalConservationPolicy : ConservationPolicy where
  bounty P n := max 1 (P / (4 * n))
  penalty P n := max 1 (P / n)
  conserving P n := by
    have hdiv : P / (4 * n) ≤ P / n := by
      cases n with
      | zero => simp
      | succ k =>
        have hpos : 0 < k + 1 := Nat.succ_pos k
        have hmul : k + 1 ≤ 4 * (k + 1) := by omega
        exact Nat.div_le_div_left hmul hpos
    omega

theorem canonical_policy_honest_reward_and_sybil_loss (P A B : Nat) (hP : 16 ≤ P) (hne : A ≠ B) :
    (repairedEventDeltas canonicalConservationPolicy ⟨P, 2, A, B⟩).2 ≥ 2 ∧
    repairedCoalitionEventGain canonicalConservationPolicy ⟨P, 2, A, B⟩ < 0 := by
  simp only [repairedCoalitionEventGain, repairedEventDeltas, canonicalConservationPolicy, hne, ↓reduceIte]
  omega

end LtsMurakami.LedgerEscrowGame
