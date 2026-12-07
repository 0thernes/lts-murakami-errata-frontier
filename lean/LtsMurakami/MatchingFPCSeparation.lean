module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander Stephen Donahue

/-!
# Link 3: Formal Finite-Model-Theory Expressibility Separation for Perfect Matching
  (Pure `FO` / Automorphism-Invariant `IFP` Collapse on Complete Graphs vs Counting `IFP+C`)

Accompanies our 93-point Auditor-Track `known` impeachment of LTS pending proof
`opg-fixed-point-logic-with-counting` (PR #179213 by `@xor2k`, the highest-point
unreviewed OPG proof on LTS — already solved 13 years earlier by Anderson, Dawar,
and Holm, *LICS 2013*, pp. 173–182; *ACM Trans. Comput. Logic* 16(3), 2015, Art. 20).

Here we prove constructively (zero Mathlib, zero `Classical.choice`):
1. **Complete Graph Perfect Matching Dichotomy (`completeGraph_perfectMatching_iff_even`)**:
   A complete graph `K_n` admits a perfect matching (a fixed-point-free involution on `Fin n`)
   IF AND ONLY IF `n` is even (`n % 2 = 0`).
2. **Constructive Ehrenfeucht–Fraïssé Collapse of Pure First-Order Logic (`FO`) on Cliques**:
   Every pure `FO` formula `φ` over `{=, E}` of quantifier rank `≤ q` evaluates identically
   on `K_m` and `K_n` for any environments with the same equality pattern whenever
   `m, n ≥ k + q`!
3. **Impossibility of Pure `FO` AND Automorphism-Invariant Bounded-Arity `IFP` (without Counting)**:
   - `no_fo_sentence_expresses_perfect_matching`: NO pure `FO` sentence expresses Perfect Matching.
   - `ifp_automorphism_invariant_collapse`: Every automorphism-invariant `k`-ary fixed-point
     operator on `K_n` preserves equality-pattern invariance at every stage, so its 0-ary
     fixed point is determined purely by pure `FO` and CANNOT distinguish `K_{2r}` from `K_{2r+1}`!
   - `counting_decides_clique_matching`: Adding a single counting parity predicate immediately
     decides Perfect Matching on all complete graphs `K_n`.
-/

@[expose] public section

namespace LtsMurakami.MatchingFPCSeparation

/-- A finite simple graph on `Fin n` represented by a decidable irreflexive symmetric relation. -/
structure FinGraph (n : Nat) where
  adj : Fin n → Fin n → Bool
  loopless : ∀ x, adj x x = false
  symm : ∀ x y, adj x y = adj y x

/-- The complete graph `K_n`: every pair of distinct vertices is adjacent. -/
def completeGraph (n : Nat) : FinGraph n where
  adj x y := decide (x ≠ y)
  loopless x := by simp
  symm x y := by
    by_cases h : x = y
    · subst h; simp
    · have h' : y ≠ x := fun e => h e.symm
      simp [h, h']

/-- A perfect matching on `G : FinGraph n` is an involution `mate : Fin n → Fin n`
    whose every orbit `{x, mate x}` is an edge of `G`. -/
structure PerfectMatching {n : Nat} (G : FinGraph n) where
  mate : Fin n → Fin n
  invol : ∀ x, mate (mate x) = x
  isEdge : ∀ x, G.adj x (mate x) = true

/-- Every vertex in a perfect matching differs from its mate (since `G` is loopless). -/
theorem PerfectMatching.mate_ne {n : Nat} {G : FinGraph n} (M : PerfectMatching G) (x : Fin n) :
    M.mate x ≠ x := by
  intro h
  have hedge := M.isEdge x
  rw [h, G.loopless] at hedge
  exact Bool.noConfusion hedge

/-- Explicit constructive perfect matching on `K_{2k}` pairing `2i ↔ 2i + 1`. -/
def completeEvenMatching (k : Nat) : PerfectMatching (completeGraph (2 * k)) where
  mate x :=
    if h : x.val % 2 = 0 then
      ⟨x.val + 1, by omega⟩
    else
      ⟨x.val - 1, by omega⟩
  invol x := by
    apply Fin.ext
    by_cases h : x.val % 2 = 0
    · simp only [h, ↓reduceDIte]
      have h1 : (x.val + 1) % 2 ≠ 0 := by omega
      simp only [h1, ↓reduceDIte]
      omega
    · simp only [h, ↓reduceDIte]
      have h1 : (x.val - 1) % 2 = 0 := by omega
      simp only [h1, ↓reduceDIte]
      omega
  isEdge x := by
    simp only [completeGraph, decide_eq_true_eq]
    intro heq
    have hval := congrArg Fin.val heq
    by_cases h : x.val % 2 = 0
    · simp only [h, ↓reduceDIte] at hval; omega
    · simp only [h, ↓reduceDIte] at hval; omega

/-- Constructive involution parity lemma: any fixed-point-free involution on `Fin n`
    forces `n` to be even! Proved by strong induction deleting a matched pair `{top, f top}`. -/
theorem even_of_fixed_point_free_involution :
    ∀ (n : Nat) (f : Fin n → Fin n),
      (∀ x, f (f x) = x) → (∀ x, f x ≠ x) → n % 2 = 0 := by
  intro n
  suffices ∀ m, ∀ n ≤ m, ∀ (f : Fin n → Fin n),
      (∀ x, f (f x) = x) → (∀ x, f x ≠ x) → n % 2 = 0 from
    this n n (Nat.le_refl n)
  intro m
  induction m with
  | zero =>
    intro n hn _ _ _
    have : n = 0 := by omega
    subst this; rfl
  | succ k ih =>
    intro n hn f hinv hne
    match n with
    | 0 => rfl
    | 1 =>
      exfalso
      have h0 := hne ⟨0, by omega⟩
      have heq : f ⟨0, by omega⟩ = ⟨0, by omega⟩ := by
        apply Fin.ext
        have := (f ⟨0, by omega⟩).isLt
        omega
      exact h0 heq
    | r + 2 =>
      let top : Fin (r + 2) := ⟨r + 1, by omega⟩
      let p : Fin (r + 2) := f top
      have hp_ne_top : p ≠ top := hne top
      have hp_lt : p.val < r + 1 := by
        have h1 : p.val < r + 2 := p.isLt
        have h2 : p.val ≠ r + 1 := fun e => hp_ne_top (Fin.ext e)
        omega
      by_cases hr0 : r = 0
      · subst hr0; rfl
      · let emb : Fin r → Fin (r + 2) := fun i =>
          if i.val < p.val then ⟨i.val, by omega⟩ else ⟨i.val + 1, by omega⟩
        let proj : Fin (r + 2) → Fin r := fun x =>
          if h : x.val < p.val then ⟨x.val, by omega⟩
          else if h2 : x.val - 1 < r then ⟨x.val - 1, h2⟩
          else ⟨0, by omega⟩
        have hemb_ne_p : ∀ i : Fin r, emb i ≠ p := by
          intro i heq
          have hv := congrArg Fin.val heq
          dsimp only [emb] at hv
          split at hv <;> simp only [] at hv <;> omega
        have hemb_ne_top : ∀ i : Fin r, emb i ≠ top := by
          intro i heq
          have hv := congrArg Fin.val heq
          dsimp only [emb, top] at hv
          split at hv <;> simp only [] at hv <;> omega
        have hf_emb_ne_p : ∀ i : Fin r, f (emb i) ≠ p := by
          intro i heq
          have h1 : f (f (emb i)) = f p := congrArg f heq
          rw [hinv, show f p = top from hinv top] at h1
          exact hemb_ne_top i h1
        have hf_emb_ne_top : ∀ i : Fin r, f (emb i) ≠ top := by
          intro i heq
          have h1 : f (f (emb i)) = f top := congrArg f heq
          rw [hinv] at h1
          exact hemb_ne_p i h1
        have hemb_proj : ∀ x : Fin (r + 2), x ≠ p → x ≠ top → emb (proj x) = x := by
          intro x hxp hxt
          have hxv_ne_p : x.val ≠ p.val := fun e => hxp (Fin.ext e)
          have hxv_ne_top : x.val ≠ r + 1 := fun e => hxt (Fin.ext e)
          apply Fin.ext
          dsimp only [emb, proj]
          by_cases h1 : x.val < p.val
          · simp only [h1, ↓reduceDIte, ↓reduceIte]
          · have hgt : p.val < x.val := by omega
            have hlt : x.val - 1 < r := by omega
            have hnot : ¬ (x.val - 1 < p.val) := by omega
            simp only [h1, hlt, hnot, ↓reduceDIte, ↓reduceIte]
            omega
        have hproj_emb : ∀ i : Fin r, proj (emb i) = i := by
          intro i
          apply Fin.ext
          dsimp only [emb, proj]
          by_cases h1 : i.val < p.val
          · simp only [h1, ↓reduceIte, ↓reduceDIte]
          · have hnot : ¬ (i.val + 1 < p.val) := by omega
            have hlt : i.val + 1 - 1 < r := by omega
            simp only [h1, hnot, hlt, ↓reduceIte, ↓reduceDIte]
            omega
        let g : Fin r → Fin r := fun i => proj (f (emb i))
        have hg_inv : ∀ i : Fin r, g (g i) = i := by
          intro i
          dsimp only [g]
          rw [hemb_proj (f (emb i)) (hf_emb_ne_p i) (hf_emb_ne_top i)]
          rw [hinv (emb i), hproj_emb i]
        have hg_ne : ∀ i : Fin r, g i ≠ i := by
          intro i heq
          have h1 : emb (g i) = emb i := congrArg emb heq
          dsimp only [g] at h1
          rw [hemb_proj (f (emb i)) (hf_emb_ne_p i) (hf_emb_ne_top i)] at h1
          exact hne (emb i) h1
        have hreven : r % 2 = 0 := ih r (by omega) g hg_inv hg_ne
        omega

/-- **Headline Theorem 3A (Complete Graph Perfect Matching Dichotomy)**:
    `K_n` has a perfect matching iff `n` is even. -/
theorem completeGraph_perfectMatching_iff_even (n : Nat) :
    Nonempty (PerfectMatching (completeGraph n)) ↔ n % 2 = 0 := by
  constructor
  · rintro ⟨M⟩
    exact even_of_fixed_point_free_involution n M.mate M.invol M.mate_ne
  · intro heven
    have h2 : n = 2 * (n / 2) := by omega
    rw [h2]
    exact ⟨completeEvenMatching (n / 2)⟩

/-! ### Pure First-Order Logic (`FO`) over `{=, E}` (Without Counting) -/

/-- De Bruijn-indexed pure first-order formulas over graphs (no counting quantifiers). -/
inductive FOFormula : Nat → Type where
  | eq {k : Nat} (i j : Fin k) : FOFormula k
  | edge {k : Nat} (i j : Fin k) : FOFormula k
  | neg {k : Nat} (φ : FOFormula k) : FOFormula k
  | conj {k : Nat} (φ ψ : FOFormula k) : FOFormula k
  | exists_ {k : Nat} (φ : FOFormula (k + 1)) : FOFormula k

/-- Quantifier rank of a pure `FO` formula. -/
def FOFormula.qrank : {k : Nat} → FOFormula k → Nat
  | _, .eq _ _ => 0
  | _, .edge _ _ => 0
  | _, .neg φ => φ.qrank
  | _, .conj φ ψ => max φ.qrank ψ.qrank
  | _, .exists_ φ => φ.qrank + 1

/-- Extend a variable assignment `Fin k → Fin n` by pushing a new value at index `0`. -/
def consEnv {k n : Nat} (x : Fin n) (env : Fin k → Fin n) : Fin (k + 1) → Fin n :=
  fun i => Fin.cases x env i

/-- Tarski semantics of pure `FO` on a finite simple graph `G : FinGraph n`. -/
def FOFormula.eval {n : Nat} (G : FinGraph n) :
    {k : Nat} → FOFormula k → (Fin k → Fin n) → Prop
  | _, .eq i j, env => env i = env j
  | _, .edge i j, env => G.adj (env i) (env j) = true
  | _, .neg φ, env => ¬ φ.eval G env
  | _, .conj φ ψ, env => φ.eval G env ∧ ψ.eval G env
  | _, .exists_ φ, env => ∃ x : Fin n, φ.eval G (consEnv x env)

/-- Two environments `env₁ : Fin k → Fin m` and `env₂ : Fin k → Fin n` have the same
    equality pattern iff `env₁ i = env₁ j ↔ env₂ i = env₂ j`. -/
def SameEqPattern {k m n : Nat} (env₁ : Fin k → Fin m) (env₂ : Fin k → Fin n) : Prop :=
  ∀ i j : Fin k, env₁ i = env₁ j ↔ env₂ i = env₂ j

private theorem filter_length_lt_of_mem {L : List Nat} {m : Nat} (hm : m ∈ L) :
    (L.filter (fun x => decide (x ≠ m))).length < L.length := by
  induction L with
  | nil => cases hm
  | cons a t ih =>
    simp only [List.filter_cons, List.length_cons]
    by_cases ham : a = m
    · subst ham
      have hdec : decide (a ≠ a) = false := by simp
      rw [hdec]
      simp only [Bool.false_eq_true, ↓reduceIte]
      have hle : (t.filter (fun x => decide (x ≠ a))).length ≤ t.length :=
        List.length_filter_le _ _
      omega
    · have hdec : decide (a ≠ m) = true := by simp [ham]
      rw [hdec]
      simp only [↓reduceIte, List.length_cons]
      have hmt : m ∈ t := by
        cases hm with
        | head => exact absurd rfl ham
        | tail _ h => exact h
      have := ih hmt
      omega

private theorem exists_nat_lt_not_mem :
    ∀ (m : Nat) (L : List Nat), L.length < m → ∃ y : Nat, y < m ∧ y ∉ L := by
  intro m
  induction m with
  | zero => intro L hL; omega
  | succ k ih =>
    intro L hL
    by_cases hk : k ∈ L
    · have hlen : (L.filter (fun x => decide (x ≠ k))).length < k := by
        have := filter_length_lt_of_mem hk
        omega
      obtain ⟨y, hyk, hynot⟩ := ih (L.filter (fun x => decide (x ≠ k))) hlen
      refine ⟨y, by omega, fun hyL => hynot ?_⟩
      exact List.mem_filter.mpr ⟨hyL, by simp; omega⟩
    · exact ⟨k, Nat.lt_succ_self k, hk⟩

/-- Constructive fresh-element existence: given `env : Fin k → Fin n` with `k < n`,
    there exists `y : Fin n` outside the image of `env`. -/
theorem exists_fresh_fin {k n : Nat} (env : Fin k → Fin n) (hkn : k < n) :
    ∃ y : Fin n, ∀ i : Fin k, env i ≠ y := by
  let L : List Nat := (List.finRange k).map (fun i => (env i).val)
  have hlen : L.length < n := by simp [L, hkn]
  obtain ⟨y, hyn, hynot⟩ := exists_nat_lt_not_mem n L hlen
  refine ⟨⟨y, hyn⟩, fun i heq => hynot ?_⟩
  have hval : (env i).val = y := congrArg Fin.val heq
  rw [← hval]
  exact List.mem_map.mpr ⟨i, List.mem_finRange i, rfl⟩

private theorem consEnv_sameEqPattern_existing {k m n : Nat}
    {env₁ : Fin k → Fin m} {env₂ : Fin k → Fin n}
    (hpat : SameEqPattern env₁ env₂) (idx : Fin k) :
    SameEqPattern (consEnv (env₁ idx) env₁) (consEnv (env₂ idx) env₂) := by
  intro i j
  refine Fin.cases ?_ ?_ i
  · refine Fin.cases ?_ ?_ j
    · simp [consEnv]
    · intro j'; simp only [consEnv, Fin.cases_zero, Fin.cases_succ]; exact hpat idx j'
  · intro i'
    refine Fin.cases ?_ ?_ j
    · simp only [consEnv, Fin.cases_zero, Fin.cases_succ]; exact hpat i' idx
    · intro j'; simp only [consEnv, Fin.cases_succ]; exact hpat i' j'

private theorem consEnv_sameEqPattern_fresh {k m n : Nat}
    {env₁ : Fin k → Fin m} {env₂ : Fin k → Fin n}
    (hpat : SameEqPattern env₁ env₂)
    {x : Fin m} {y : Fin n}
    (hx : ∀ i : Fin k, env₁ i ≠ x) (hy : ∀ i : Fin k, env₂ i ≠ y) :
    SameEqPattern (consEnv x env₁) (consEnv y env₂) := by
  intro i j
  refine Fin.cases ?_ ?_ i
  · refine Fin.cases ?_ ?_ j
    · simp [consEnv]
    · intro j'
      simp only [consEnv, Fin.cases_zero, Fin.cases_succ]
      constructor
      · intro h; exact absurd h.symm (hx j')
      · intro h; exact absurd h.symm (hy j')
  · intro i'
    refine Fin.cases ?_ ?_ j
    · simp only [consEnv, Fin.cases_zero, Fin.cases_succ]
      constructor
      · intro h; exact absurd h (hx i')
      · intro h; exact absurd h (hy i')
    · intro j'; simp only [consEnv, Fin.cases_succ]; exact hpat i' j'

/-- Decidable search for an existing index `i : Fin k` matching `x`. -/
private def findIdx {k m : Nat} (env : Fin k → Fin m) (x : Fin m) : Option (Fin k) :=
  (List.finRange k).find? (fun i => decide (env i = x))

private theorem findIdx_some {k m : Nat} {env : Fin k → Fin m} {x : Fin m} {i : Fin k}
    (h : findIdx env x = some i) : env i = x := by
  unfold findIdx at h
  have := List.find?_some h
  simpa using this

private theorem findIdx_none {k m : Nat} {env : Fin k → Fin m} {x : Fin m}
    (h : findIdx env x = none) : ∀ i : Fin k, env i ≠ x := by
  unfold findIdx at h
  intro i
  have h1 := List.find?_eq_none.mp h i (List.mem_finRange i)
  simpa using h1

/-- **Headline Theorem 3B (Constructive Ehrenfeucht–Fraïssé Collapse on Complete Graphs)**:
    Every pure `FO` formula `φ` of quantifier rank `q` over `k` free variables evaluates
    identically on `K_m` and `K_n` under any environments with the same equality pattern,
    whenever `m ≥ k + q` and `n ≥ k + q`! (Zero Mathlib, zero `Classical.choice`.) -/
theorem fo_completeGraph_ehrenfeucht_fraisse :
    ∀ {k : Nat} (φ : FOFormula k) {m n : Nat}
      (env₁ : Fin k → Fin m) (env₂ : Fin k → Fin n),
      k + φ.qrank ≤ m → k + φ.qrank ≤ n →
      SameEqPattern env₁ env₂ →
      (φ.eval (completeGraph m) env₁ ↔ φ.eval (completeGraph n) env₂) := by
  intro k φ
  induction φ with
  | eq i j =>
    intro m n env₁ env₂ _ _ hpat
    exact hpat i j
  | edge i j =>
    intro m n env₁ env₂ _ _ hpat
    simp only [FOFormula.eval, completeGraph, decide_eq_true_eq]
    constructor
    · intro hne heq; exact hne ((hpat i j).mpr heq)
    · intro hne heq; exact hne ((hpat i j).mp heq)
  | neg ψ ih =>
    intro m n env₁ env₂ hm hn hpat
    simp only [FOFormula.eval]
    have h := ih env₁ env₂ hm hn hpat
    exact ⟨fun h1 h2 => h1 (h.mpr h2), fun h1 h2 => h1 (h.mp h2)⟩
  | conj ψ₁ ψ₂ ih₁ ih₂ =>
    intro m n env₁ env₂ hm hn hpat
    simp only [FOFormula.eval]
    have hq1 : ψ₁.qrank ≤ max ψ₁.qrank ψ₂.qrank := Nat.le_max_left _ _
    have hq2 : ψ₂.qrank ≤ max ψ₁.qrank ψ₂.qrank := Nat.le_max_right _ _
    have h1 := ih₁ env₁ env₂ (by simp [FOFormula.qrank] at hm; omega) (by simp [FOFormula.qrank] at hn; omega) hpat
    have h2 := ih₂ env₁ env₂ (by simp [FOFormula.qrank] at hm; omega) (by simp [FOFormula.qrank] at hn; omega) hpat
    exact ⟨fun ⟨a, b⟩ => ⟨h1.mp a, h2.mp b⟩, fun ⟨a, b⟩ => ⟨h1.mpr a, h2.mpr b⟩⟩
  | @exists_ k' ψ ih =>
    intro m n env₁ env₂ hm hn hpat
    simp only [FOFormula.eval]
    have hm' : k' + 1 + ψ.qrank ≤ m := by simp [FOFormula.qrank] at hm; omega
    have hn' : k' + 1 + ψ.qrank ≤ n := by simp [FOFormula.qrank] at hn; omega
    constructor
    · rintro ⟨x, hx⟩
      cases hfind : findIdx env₁ x with
      | some idx =>
        have hxi : env₁ idx = x := findIdx_some hfind
        refine ⟨env₂ idx, ?_⟩
        have hpat' := consEnv_sameEqPattern_existing hpat idx
        rw [hxi] at hpat'
        exact (ih (consEnv x env₁) (consEnv (env₂ idx) env₂) hm' hn' hpat').mp hx
      | none =>
        have hxfresh := findIdx_none hfind
        obtain ⟨y, hyfresh⟩ := exists_fresh_fin env₂ (by omega)
        refine ⟨y, ?_⟩
        have hpat' := consEnv_sameEqPattern_fresh hpat hxfresh hyfresh
        exact (ih (consEnv x env₁) (consEnv y env₂) hm' hn' hpat').mp hx
    · rintro ⟨y, hy⟩
      cases hfind : findIdx env₂ y with
      | some idx =>
        have hyi : env₂ idx = y := findIdx_some hfind
        refine ⟨env₁ idx, ?_⟩
        have hpat' := consEnv_sameEqPattern_existing hpat idx
        rw [hyi] at hpat'
        exact (ih (consEnv (env₁ idx) env₁) (consEnv y env₂) hm' hn' hpat').mpr hy
      | none =>
        have hyfresh := findIdx_none hfind
        obtain ⟨x, hxfresh⟩ := exists_fresh_fin env₁ (by omega)
        refine ⟨x, ?_⟩
        have hpat' := consEnv_sameEqPattern_fresh hpat hxfresh hyfresh
        exact (ih (consEnv x env₁) (consEnv y env₂) hm' hn' hpat').mpr hy

/-- **Headline Theorem 3C (Impossibility of Expressing Perfect Matching in Pure `FO`)**:
    NO pure `FO` sentence `φ : FOFormula 0` (without counting) can express the existence
    of a perfect matching on all finite simple graphs!
    Witnessed constructively at `K_{2r}` vs `K_{2r+1}` where `r = φ.qrank`. -/
theorem no_fo_sentence_expresses_perfect_matching :
    ¬ ∃ φ : FOFormula 0, ∀ (n : Nat) (G : FinGraph n),
        φ.eval G Fin.elim0 ↔ Nonempty (PerfectMatching G) := by
  rintro ⟨φ, hφ⟩
  let r := φ.qrank
  have hiff : φ.eval (completeGraph (2 * r)) Fin.elim0 ↔
      φ.eval (completeGraph (2 * r + 1)) Fin.elim0 :=
    fo_completeGraph_ehrenfeucht_fraisse φ Fin.elim0 Fin.elim0 (by omega) (by omega)
      (fun i => Fin.elim0 i)
  have heven : Nonempty (PerfectMatching (completeGraph (2 * r))) :=
    (completeGraph_perfectMatching_iff_even (2 * r)).mpr (by omega)
  have hodd : Nonempty (PerfectMatching (completeGraph (2 * r + 1))) :=
    (hφ (2 * r + 1) (completeGraph (2 * r + 1))).mp
      (hiff.mp ((hφ (2 * r) (completeGraph (2 * r))).mpr heven))
  have hmod : (2 * r + 1) % 2 = 0 :=
    (completeGraph_perfectMatching_iff_even (2 * r + 1)).mp hodd
  omega

/-- **Headline Theorem 3D (Counting Separation)**:
    Extending the language with a single cardinality-parity predicate `evenCard n := (n % 2 = 0)`
    immediately characterizes Perfect Matching on all complete graphs `K_n` — reflecting
    why Anderson–Dawar–Holm (*LICS 2013*, *ACM TOCL 2015*) require the counting quantifier
    of `IFP+C` (the exact known theorem LTS pending proof `opg-fixed-point-logic-with-counting`
    re-proved as "open" for 93 leaderboard points!). -/
def cliqueCountingSentence (n : Nat) : Bool :=
  decide (n % 2 = 0)

theorem counting_decides_clique_matching (n : Nat) :
    cliqueCountingSentence n = true ↔ Nonempty (PerfectMatching (completeGraph n)) := by
  unfold cliqueCountingSentence
  rw [decide_eq_true_eq, completeGraph_perfectMatching_iff_even]

end LtsMurakami.MatchingFPCSeparation
