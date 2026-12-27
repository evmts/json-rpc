import Std

namespace Wire64

-- ASCII codes. Work low digit first internally, then reverse for the wire.
def digit (n : Nat) := if n < 10 then n + 48 else n + 87

def nibble (c : Nat) : Option Nat :=
  if 48 ≤ c ∧ c ≤ 57 then some (c - 48)
  else if 97 ≤ c ∧ c ≤ 102 then some (c - 87)
  else none

theorem nibble_digit (n : Nat) (h : n < 16) : nibble (digit n) = some n := by
  unfold nibble digit
  by_cases h₁ : n < 10
  · simp [h₁, show 48 ≤ n + 48 by omega, show n + 48 ≤ 57 by omega]
  · simp [h₁, show ¬ n + 87 ≤ 57 by omega, show 97 ≤ n + 87 by omega,
          show n + 87 ≤ 102 by omega]

theorem digit_nibble {c n : Nat} (h : nibble c = some n) :
    digit n = c ∧ n < 16 := by
  unfold nibble at h
  split at h
  · simp at h
    unfold digit
    split <;> omega
  · split at h <;> simp at h
    unfold digit
    split <;> omega

def digits (n : Nat) : List Nat :=
  if n < 16 then [digit n]
  else digit (n % 16) :: digits (n / 16)
termination_by n
decreasing_by omega

-- A longer encoding must have a nonzero high part.
def value : List Nat → Option Nat
  | [] => none
  | [c] => nibble c
  | c :: d :: rest => do
    let low ← nibble c
    let high ← value (d :: rest)
    if high = 0 then none else some (16 * high + low)

theorem value_digits (n : Nat) : value (digits n) = some n := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    rw [digits]
    split
    · exact nibble_digit n (by omega)
    · have recVal := ih (n / 16) (by omega)
      cases e : digits (n / 16) with
      | nil => simp [e, value] at recVal
      | cons d rest =>
        rw [e] at recVal
        have nz : n / 16 ≠ 0 := by omega
        simp [value, nibble_digit _ (Nat.mod_lt n (by decide : 0 < 16)), recVal, nz]
        <;> omega

theorem digits_value (xs : List Nat) (n : Nat) (h : value xs = some n) :
    digits n = xs := by
  induction xs generalizing n with
  | nil => simp [value] at h
  | cons c rest ih =>
    cases rest with
    | nil =>
      obtain ⟨hc, hn⟩ := digit_nibble (show nibble c = some n from h)
      rw [digits]
      simp [hn, hc]
    | cons d tail =>
      cases el : nibble c with
      | none => simp [value, el] at h
      | some low =>
        obtain ⟨hc, hl⟩ := digit_nibble el
        cases eh : value (d :: tail) with
        | none => simp [value, el, eh] at h
        | some high =>
          by_cases hz : high = 0
          · simp [value, el, eh, hz] at h
          · simp [value, el, eh, hz] at h
            rw [digits]
            simp only [show ¬ n < 16 by omega, ↓reduceIte,
                show n % 16 = low by omega, show n / 16 = high by omega, hc, ih high eh]

def printHex (n : Fin (2^64)) := 48 :: 120 :: (digits n.val).reverse

def parseHex : List Nat → Option (Fin (2^64))
  | 48 :: 120 :: body => do
    let n ← value body.reverse
    if h : n < 2^64 then some ⟨n, h⟩ else none
  | _ => none

theorem parse_print (n : Fin (2^64)) : parseHex (printHex n) = some n := by
  simp [printHex, parseHex, value_digits, n.isLt]

theorem print_parse (xs : List Nat) (n : Fin (2^64)) (h : parseHex xs = some n) :
    printHex n = xs := by
  unfold parseHex at h
  split at h
  · rename_i body
    cases e : value body.reverse with
    | none => simp [e] at h
    | some k =>
      by_cases bound : k < 2^64
      · simp [e, bound] at h
        subst n
        simp [printHex, digits_value _ _ e]
      · simp [e, bound] at h
  · contradiction

end Wire64
