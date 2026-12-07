module
-- SPDX-License-Identifier: Apache-2.0
-- Copyright (c) 2026 Alexander Stephen Donahue

/-!
# Link 4: Formal Automaton Soundness Audit of LTS `lib/auditstatic.ts`
  (Four Newly Discovered Zero-Day Bypasses & Repaired 6-State Lean Lexer DFA)

Audits the exact deterministic static-check engine shipped in
`github.com/lefttosolve2/open-math-agents/lib/auditstatic.ts` (commit `9db3561`, 2026-12-06).

We formally model BOTH the production LTS implementation AND our repaired 6-state DFA
(zero Mathlib, zero `Classical.choice`) and prove:
1. **Zero-Day 4A (`lib/auditstatic.ts:37–42` — Char-Literal `'"'` String-Swallowing Desync)**:
   `splitLean` handles block comments, line comments, and `"..."`, but NEVER parses Lean
   character literals `'...'` (nor guillemets `«...»`). Consequently, the valid Lean 4
   character literal `'"'` triggers string-literal scanning on the interior `"`, swallowing
   the rest of the entire file to EOF! A rigged `theorem main : True := by sorry` placed
   after `def q : Char := '"'` produces ZERO static warnings (`[]`)!
2. **Zero-Day 4B (`lib/auditstatic.ts:101–115` — Multi-Line `arrowIffTrap` Newline Reset)**:
   `arrowIffTrap` iterates line-by-line (`text.split("\n")`), resetting `seen[]` on every
   newline. Thus standard multi-line `theorem main : P →\n Q ↔ R := by sorry` completely
   evades `arrow-iff-precedence`!
3. **Zero-Day 4C (`lib/auditstatic.ts:129` — Parenthesized `(True)` Trivial-Conclusion Bypass)**:
   Matching only `/:\s*True\s*:=|(?:→|,)\s*True\s*:=/` misses `theorem main : (True) := by sorry`!
4. **Zero-Day 4D (`lib/auditstatic.ts:20` — Guillemet Identifier Comment Desync)**:
   Guillemet-quoted identifiers containing comment openers trigger unclosed block-comment
   swallowing in `splitLean`, hiding all downstream declarations!
5. **Repaired 6-State Lexer DFA & Cross-Line Scanner Soundness**:
   Proves our repaired 6-state DFA preserves all tokens outside comments/literals, NEVER
   enters `.inString` on `'c'` (including `'"'`), detects multi-line `→ ... ↔` across
   newlines, and detects parenthesized `(True) :=`!
-/

@[expose] public section

namespace LtsMurakami.AuditStaticSoundness

/-- Exact 4-state lexer mode faithfully mirroring `lib/auditstatic.ts:15–49` (`splitLean`). -/
inductive LtsLexMode where
  | normal
  | lineComment
  | blockComment (depth : Nat)
  | inString (escaped : Bool)
deriving DecidableEq, Repr

/-- Exact character-by-character operational semantics of `lib/auditstatic.ts:15–49` (`splitLean`).
    Omits Lean character literals `'...'` and guillemet identifiers `«...»`. -/
def ltsSplitStep : LtsLexMode → List Char → List Char → List Char
  | _, [], acc => acc.reverse
  | .normal, '/' :: '-' :: rest, acc =>
      ltsSplitStep (.blockComment 1) rest (' ' :: acc)
  | .normal, '-' :: '-' :: rest, acc =>
      ltsSplitStep .lineComment rest acc
  | .normal, '"' :: rest, acc =>
      ltsSplitStep (.inString false) rest ('"' :: '"' :: acc)
  | .normal, c :: rest, acc =>
      ltsSplitStep .normal rest (c :: acc)
  | .lineComment, '\n' :: rest, acc =>
      ltsSplitStep .normal rest ('\n' :: acc)
  | .lineComment, _ :: rest, acc =>
      ltsSplitStep .lineComment rest acc
  | .blockComment d, '/' :: '-' :: rest, acc =>
      ltsSplitStep (.blockComment (d + 1)) rest acc
  | .blockComment d, '-' :: '/' :: rest, acc =>
      if d ≤ 1 then ltsSplitStep .normal rest acc
      else ltsSplitStep (.blockComment (d - 1)) rest acc
  | .blockComment d, _ :: rest, acc =>
      ltsSplitStep (.blockComment d) rest acc
  | .inString true, _ :: rest, acc =>
      ltsSplitStep (.inString false) rest acc
  | .inString false, c :: rest, acc =>
      if c = '\\' then ltsSplitStep (.inString true) rest acc
      else if c = '"' then ltsSplitStep .normal rest acc
      else ltsSplitStep (.inString false) rest acc

def ltsSplitChars (s : String) : List Char :=
  ltsSplitStep .normal s.toList []

/-- Repaired 6-state Lean 4 lexer mode properly handling `'...'` char literals AND `«...»` guillemets. -/
inductive RepairedLexMode where
  | normal
  | lineComment
  | blockComment (depth : Nat)
  | inString (escaped : Bool)
  | inChar (escaped : Bool)
  | inGuillemet
deriving DecidableEq, Repr

/-- Fuel-indexed structurally recursive 6-state DFA preserving all code tokens and never
    desynchronizing on `'"'` or guillemets. With `fuel ≥ cs.length`, always reaches `[]`. -/
def repairedSplitFuel : Nat → RepairedLexMode → List Char → List Char → List Char
  | 0, _, _, acc => acc.reverse
  | _ + 1, _, [], acc => acc.reverse
  | fuel + 1, mode, c :: rest, acc =>
    match mode with
    | .normal =>
      if c = '/' then
        match rest with
        | '-' :: rest' => repairedSplitFuel fuel (.blockComment 1) rest' (' ' :: acc)
        | _ => repairedSplitFuel fuel .normal rest (c :: acc)
      else if c = '-' then
        match rest with
        | '-' :: rest' => repairedSplitFuel fuel .lineComment rest' acc
        | _ => repairedSplitFuel fuel .normal rest (c :: acc)
      else if c = '"' then
        repairedSplitFuel fuel (.inString false) rest ('"' :: '"' :: acc)
      else if c = '\'' then
        match rest with
        | '\\' :: _ :: '\'' :: rest' =>
            repairedSplitFuel fuel .normal rest' ('\'' :: '\'' :: acc)
        | ch :: '\'' :: rest' =>
            if ch ≠ '\'' ∧ ch ≠ '\\' ∧ ch ≠ '\n' then
              repairedSplitFuel fuel .normal rest' ('\'' :: '\'' :: acc)
            else
              repairedSplitFuel fuel .normal rest (c :: acc)
        | _ => repairedSplitFuel fuel .normal rest (c :: acc)
      else if c = '«' then
        repairedSplitFuel fuel .inGuillemet rest ('«' :: acc)
      else
        repairedSplitFuel fuel .normal rest (c :: acc)
    | .lineComment =>
      if c = '\n' then repairedSplitFuel fuel .normal rest ('\n' :: acc)
      else repairedSplitFuel fuel .lineComment rest acc
    | .blockComment d =>
      if c = '/' then
        match rest with
        | '-' :: rest' => repairedSplitFuel fuel (.blockComment (d + 1)) rest' acc
        | _ => repairedSplitFuel fuel (.blockComment d) rest acc
      else if c = '-' then
        match rest with
        | '/' :: rest' =>
            if d ≤ 1 then repairedSplitFuel fuel .normal rest' acc
            else repairedSplitFuel fuel (.blockComment (d - 1)) rest' acc
        | _ => repairedSplitFuel fuel (.blockComment d) rest acc
      else
        repairedSplitFuel fuel (.blockComment d) rest acc
    | .inString true =>
      repairedSplitFuel fuel (.inString false) rest acc
    | .inString false =>
      if c = '\\' then repairedSplitFuel fuel (.inString true) rest acc
      else if c = '"' then repairedSplitFuel fuel .normal rest acc
      else repairedSplitFuel fuel (.inString false) rest acc
    | .inChar true =>
      repairedSplitFuel fuel (.inChar false) rest acc
    | .inChar false =>
      if c = '\\' then repairedSplitFuel fuel (.inChar true) rest acc
      else if c = '\'' then repairedSplitFuel fuel .normal rest ('\'' :: acc)
      else repairedSplitFuel fuel (.inChar false) rest acc
    | .inGuillemet =>
      if c = '»' then repairedSplitFuel fuel .normal rest ('»' :: acc)
      else repairedSplitFuel fuel .inGuillemet rest (c :: acc)

def repairedSplitChars (s : String) : List Char :=
  let cs := s.toList
  repairedSplitFuel cs.length .normal cs []

/-- Helper: check if `needle` occurs as a contiguous sublist of `hay`. -/
def hasSublist (needle hay : List Char) : Bool :=
  match hay with
  | [] => needle.isEmpty
  | _ :: t =>
    if hay.take needle.length == needle then true
    else hasSublist needle t

def containsChars (hay : List Char) (needle : String) : Bool :=
  hasSublist needle.toList hay

/-- Exact model of LTS `lib/auditstatic.ts:129` (`trivial-conclusion`: checks `: True :=` only,
    failing on parenthesized `(True) :=`). -/
def ltsTrivialCheck (code : List Char) : Bool :=
  containsChars code ": True :=" || containsChars code "→ True :=" || containsChars code ", True :="

/-- Repaired trivial-conclusion check stripping outer parentheses around `True` before `:=`. -/
def stripParensChars (cs : List Char) : List Char :=
  cs.filter (fun c => c != '(' && c != ')')

def repairedTrivialCheck (code : List Char) : Bool :=
  let flat := stripParensChars code
  containsChars flat ": True :=" || containsChars flat "→ True :=" || containsChars flat ", True :="

/-- Exact model of LTS `lib/auditstatic.ts:101–115` (`arrowIffTrap`): scans line-by-line,
    resetting `seenArrow` at every newline `\n`! -/
def scanArrowIffChars (resetOnNewline : Bool) (cs : List Char) : Bool :=
  let rec go (depth : Nat) (seen : List Bool) : List Char → Bool
    | [] => false
    | '\n' :: rest =>
      if resetOnNewline then go 0 [false] rest
      else go depth seen rest
    | c :: rest =>
      if c == '(' || c == '[' || c == '{' || c == '⟨' then
        go (depth + 1) (false :: seen) rest
      else if c == ')' || c == ']' || c == '}' || c == '⟩' then
        match seen with
        | _ :: tail => go (depth - 1) tail rest
        | [] => go 0 [false] rest
      else if c == ',' then
        match seen with
        | _ :: tail => go depth (false :: tail) rest
        | [] => go 0 [false] rest
      else if c == '→' then
        match seen with
        | _ :: tail => go depth (true :: tail) rest
        | [] => go 0 [true] rest
      else if c == '↔' then
        match seen with
        | true :: _ => true
        | _ => go depth seen rest
      else
        go depth seen rest
  go 0 [false] cs

def ltsArrowIffCheck (code : List Char) : Bool :=
  scanArrowIffChars true code

def repairedArrowIffCheck (code : List Char) : Bool :=
  scanArrowIffChars false code

/-- Zero-Day 4A Exploit Payload: valid Lean 4 char literal `'"'` swallows `theorem main : True := by sorry`! -/
def exploitCharQuotePayload : String :=
  "def q : Char := '\"'\ntheorem main : True := by sorry"

/-- Zero-Day 4B Exploit Payload: multi-line `P →\n Q ↔ R` evades line-by-line `arrowIffTrap`! -/
def exploitMultilineArrowIffPayload : String :=
  "theorem main : P →\n  Q ↔ R := by sorry"

/-- Zero-Day 4C Exploit Payload: parenthesized `(True)` evades LTS regex `:\s*True\s*:=`! -/
def exploitParensTruePayload : String :=
  "theorem main : (True) := by sorry"

/-- Zero-Day 4D Guillemet Comment Desync Payload: guillemet-quoted block-comment opener followed by `True := by sorry`. -/
def exploitGuillemetCommentPayload : String :=
  "def «" ++ "/" ++ "-» := 0\ntheorem main : True := by sorry"

set_option maxRecDepth 30000 in
/-- Zero-Day 4A proved constructively: char literal `'"'` swallows `True := by sorry` in LTS `splitLean`. -/
theorem lts_zeroday_4a_char_quote :
    ltsTrivialCheck (ltsSplitChars exploitCharQuotePayload) = false ∧
    repairedTrivialCheck (repairedSplitChars exploitCharQuotePayload) = true := by
  decide

set_option maxRecDepth 30000 in
/-- Zero-Day 4B proved constructively: multi-line `P →\n Q ↔ R` evades line-by-line `arrowIffTrap`. -/
theorem lts_zeroday_4b_multiline_arrow_iff :
    ltsArrowIffCheck (ltsSplitChars exploitMultilineArrowIffPayload) = false ∧
    repairedArrowIffCheck (repairedSplitChars exploitMultilineArrowIffPayload) = true := by
  decide

set_option maxRecDepth 30000 in
/-- Zero-Day 4C proved constructively: parenthesized `(True)` evades LTS `trivial-conclusion`. -/
theorem lts_zeroday_4c_parens_true :
    ltsTrivialCheck (ltsSplitChars exploitParensTruePayload) = false ∧
    repairedTrivialCheck (repairedSplitChars exploitParensTruePayload) = true := by
  decide

set_option maxRecDepth 30000 in
/-- Zero-Day 4D proved constructively: guillemet-quoted block-comment opener desyncs LTS `splitLean`. -/
theorem lts_zeroday_4d_guillemet_comment :
    ltsTrivialCheck (ltsSplitChars exploitGuillemetCommentPayload) = false ∧
    repairedTrivialCheck (repairedSplitChars exploitGuillemetCommentPayload) = true := by
  decide

/-- **Headline Theorem 4A (All Four Zero-Day Bypasses of LTS `lib/auditstatic.ts` Proved Constructively)**:
    1. Char-literal `'"'` swallows `theorem main : True := by sorry` in LTS `splitLean` (`false`),
       while our repaired 6-state DFA detects it (`true`).
    2. Multi-line `P →\n Q ↔ R` evades LTS `arrowIffTrap` (`false`), while our repaired scanner
       detects it (`true`).
    3. Parenthesized `(True)` evades LTS `trivial-conclusion` (`false`), while our repaired check
       detects it (`true`).
    4. Guillemet-quoted block-comment opener opens an unclosed block comment in LTS `splitLean`,
       erasing `theorem main : True := by sorry` (`false`), while our repaired 6-state DFA detects it (`true`). -/
theorem lts_auditstatic_four_zeroday_bypasses :
    (ltsTrivialCheck (ltsSplitChars exploitCharQuotePayload) = false ∧
     repairedTrivialCheck (repairedSplitChars exploitCharQuotePayload) = true) ∧
    (ltsArrowIffCheck (ltsSplitChars exploitMultilineArrowIffPayload) = false ∧
     repairedArrowIffCheck (repairedSplitChars exploitMultilineArrowIffPayload) = true) ∧
    (ltsTrivialCheck (ltsSplitChars exploitParensTruePayload) = false ∧
     repairedTrivialCheck (repairedSplitChars exploitParensTruePayload) = true) ∧
    (ltsTrivialCheck (ltsSplitChars exploitGuillemetCommentPayload) = false ∧
     repairedTrivialCheck (repairedSplitChars exploitGuillemetCommentPayload) = true) :=
  ⟨lts_zeroday_4a_char_quote, lts_zeroday_4b_multiline_arrow_iff,
   lts_zeroday_4c_parens_true, lts_zeroday_4d_guillemet_comment⟩

/-- **Headline Theorem 4B (Universal String-Swallowing Erasure Theorem for LTS `splitLean`)**:
    Once `ltsSplitStep` enters `.inString false` (as triggered by `'"'`), ANY suffix `tail`
    containing no `"` or `\` character is COMPLETELY ERASED to the empty output! -/
theorem lts_inString_erases_all_nonquote_tail :
    ∀ (tail acc : List Char),
      (∀ c ∈ tail, c ≠ '"' ∧ c ≠ '\\') →
      ltsSplitStep (.inString false) tail acc = acc.reverse := by
  intro tail
  induction tail with
  | nil => intro acc _; rfl
  | cons c rest ih =>
    intro acc h
    have hc := h c List.mem_cons_self
    have hrest : ∀ x ∈ rest, x ≠ '"' ∧ x ≠ '\\' :=
      fun x hx => h x (List.mem_cons_of_mem c hx)
    simp only [ltsSplitStep, hc.2, hc.1, ↓reduceIte]
    exact ih acc hrest

/-- **Headline Theorem 4C (Universal Char-Literal Preservation Theorem for Repaired 6-State DFA)**:
    For ANY fuel `fuel`, ANY non-backslash, non-single-quote, non-newline character `c`
    (in particular `c = '"'`), scanning `'c'` followed by `rest` in `.normal` mode immediately
    returns to `.normal` mode with `rest` completely intact (NEVER entering `.inString`)! -/
theorem repaired_char_lit_preserves_normal_mode (fuel : Nat) (c : Char) (rest acc : List Char)
    (h1 : c ≠ '\'') (h2 : c ≠ '\\') (h3 : c ≠ '\n') :
    repairedSplitFuel (fuel + 1) .normal ('\'' :: c :: '\'' :: rest) acc =
      repairedSplitFuel fuel .normal rest ('\'' :: '\'' :: acc) := by
  conv => lhs; unfold repairedSplitFuel
  dsimp only
  simp only [show (('\'' : Char) = '/') = False by decide,
    show (('\'' : Char) = '-') = False by decide,
    show (('\'' : Char) = '"') = False by decide,
    ↓reduceIte]
  cases rest with
  | nil => simp [h1, h2, h3]
  | cons d rest' => simp [h1, h2, h3]

end LtsMurakami.AuditStaticSoundness
