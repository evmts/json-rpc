import { describe, expect, test } from 'bun:test'
import { types } from '@tevm/json-rpc'

const seed = Number(process.env.FUZZ_SEED ?? 0x650420) >>> 0
const runs = Number(process.env.FUZZ_RUNS ?? 250)
if (!Number.isSafeInteger(runs) || runs < 1) throw new RangeError('FUZZ_RUNS must be a positive integer')

function sample(offset, check) {
  let state = (seed + offset) >>> 0
  const int = limit => {
    state = (Math.imul(state, 1664525) + 1013904223) >>> 0
    return Math.floor(state / 4294967296 * limit)
  }
  const hex = length => Array.from({ length }, () => int(16).toString(16)).join('')
  for (let i = 0; i < runs; i++) {
    try {
      check(hex, int)
    } catch (cause) {
      throw new Error('FUZZ_SEED=' + seed + ' iteration=' + i, { cause })
    }
  }
}

describe('seeded wire invariants', () => {
  test('canonical quantities agree with numeric round trips across all three width domains', () => {
    sample(1, (hex, int) => {
      const digits = hex(1 + int(80))
      const input = '0x' + digits
      const value = BigInt(input)
      const canonical = value.toString(16) === digits
      expect(types.isQuantity(input)).toBe(canonical)
      expect(types.isUint64(input)).toBe(canonical && value < (1n << 64n))
      expect(types.isUint256(input)).toBe(canonical && value < (1n << 256n))
    })
  })

  test('adding a zero digit to a canonical quantity always breaks minimal encoding', () => {
    sample(2, (hex, int) => {
      const canonical = BigInt('0x' + hex(1 + int(63))).toString(16)
      expect(types.isQuantity('0x' + canonical)).toBe(true)
      const padded = '0x0' + canonical
      expect(types.isQuantity(padded) || types.isUint64(padded) || types.isUint256(padded)).toBe(false)
    })
  })

  test('address constructors preserve arbitrary digit casing and leading zeros', () => {
    sample(3, (hex, int) => {
      const input = '0x' + Array.from(hex(40), digit => int(2) ? digit : digit.toUpperCase()).join('')
      expect(types.Address(input)).toBe(input)
      expect(types.isAddress(JSON.parse(JSON.stringify(input)))).toBe(true)
    })
  })

  test('fixed-width guards reject an invalid digit at any interior position', () => {
    sample(4, (hex, int) => {
      for (const [size, guard] of [[40, types.isAddress], [64, types.isHash]]) {
        const digits = hex(size)
        const index = int(size)
        const bad = ['_', 'g', ' ', '.', 'x'][int(5)]
        expect(guard('0x' + digits)).toBe(true)
        expect(guard('0x' + digits.slice(0, index) + bad + digits.slice(index + 1))).toBe(false)
      }
    })
  })

  test('a valid lowercase hash doubles as a uint256 precisely when its first digit is nonzero', () => {
    sample(5, hex => {
      const digits = hex(64)
      const input = types.Hash('0x' + digits)
      expect(types.isUint256(input)).toBe(digits[0] !== '0')
      expect(BigInt(input)).toBe(BigInt('0x' + digits))
    })
  })

  test('every constructor agrees with its guard on a mixed wire corpus', () => {
    sample(6, (hex, int) => {
      const digits = hex(int(69))
      const input = [digits, '0x' + digits, '0x' + digits.toUpperCase(), ['0x' + digits], null, int(100)][int(6)]
      for (const kind of ['Address', 'Hash', 'Quantity', 'Uint64', 'Uint256']) {
        if (types['is' + kind](input)) {
          expect(types[kind](input)).toBe(input)
        } else {
          expect(() => types[kind](input)).toThrow(types.JsonRpcError)
        }
      }
    })
  })

  test('widening a uint64 to uint256 preserves the exact JSON representation', () => {
    sample(7, (hex, int) => {
      const value = BigInt('0x' + hex(1 + int(16)))
      const input = '0x' + value.toString(16)
      const small = types.Uint64(input)
      expect(JSON.stringify(types.Uint256(small))).toBe('"' + input + '"')
    })
  })

  test('substituting an uppercase letter invalidates a hash without changing its length', () => {
    sample(8, (hex, int) => {
      const i = int(64)
      const payload = hex(i) + 'a' + hex(63 - i)
      expect(types.isHash('0x' + payload)).toBe(true)
      expect(types.isHash('0x' + payload.slice(0, i) + 'A' + payload.slice(i + 1))).toBe(false)
    })
  })
})
