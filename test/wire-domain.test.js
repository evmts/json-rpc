import { expect, test } from 'bun:test'
import { types } from '@tevm/json-rpc'

// Exhaust a single ASCII substitution at every offset, including both prefix
// bytes. The reference language uses a literal alphabet, independent of the
// regular expressions in the implementation.
function checkAlphabet(guard, width, alphabet, allowZero) {
  const base = '0x' + '1'.repeat(width)
  let accepted = 0
  for (let i = 0; i < base.length; i++) {
    for (let code = 0; code < 128; code++) {
      const char = String.fromCharCode(code)
      const candidate = base.slice(0, i) + char + base.slice(i + 1)
      const allowed = i < 2 ? base[i] === char
        : alphabet.includes(char) && (allowZero || i !== 2 || char !== '0')
      const result = guard(candidate)
      if (result !== allowed) throw new Error(JSON.stringify({ candidate, i, code, allowed, result }))
      if (result) accepted++
    }
  }
  expect(accepted).toBe(2 + width * alphabet.length - (allowZero ? 0 : 1))
}

const hex = '0123456789abcdef'
test('all single-byte ASCII substitutions in a full address', () => {
  checkAlphabet(types.isAddress, 40, hex + 'ABCDEF', true)
})

test('all single-byte ASCII substitutions in a full hash', () => {
  checkAlphabet(types.isHash, 64, hex, true)
})

test('all single-byte ASCII substitutions at the 64-bit boundary', () => {
  checkAlphabet(types.isUint64, 16, hex, false)
})

test('all single-byte ASCII substitutions at the 256-bit boundary', () => {
  checkAlphabet(types.isUint256, 64, hex, false)
})

test('every 16-bit integer has exactly one accepted spelling among its zero-extended forms', () => {
  let accepted = 0
  for (let n = 0; n <= 65535; n++) {
    const canonical = '0x' + n.toString(16)
    for (let width = 1; width <= 5; width++) {
      const word = '0x' + n.toString(16).padStart(width, '0')
      if (width < word.length - 2) continue
      const result = types.isQuantity(word)
      if (result !== (word === canonical)) throw new Error(word)
      if (result) accepted++
    }
  }
  expect(accepted).toBe(65536)
})
