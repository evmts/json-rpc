import { describe, expect, test } from 'bun:test'
import { types } from '@tevm/json-rpc'

const { Quantity, Uint64, Uint256, isQuantity, isUint64, isUint256 } = types

function rejectsBoth(value) {
  for (const [guard, create] of [[isUint64, Uint64], [isUint256, Uint256]]) {
    expect(guard(value)).toBe(false)
    expect(() => create(value)).toThrow(types.JsonRpcError)
  }
}

describe('bounded wire quantities', () => {
  test('accepts the single zero digit at either width', () => {
    expect(Uint64('0x0')).toBe('0x0')
    expect(Uint256('0x0')).toBe('0x0')
  })

  test('preserves an odd number of hex digits without byte padding', () => {
    expect(Uint64('0xabc')).toBe('0xabc')
    expect(Uint256('0xabc')).toBe('0xabc')
  })

  test('keeps adjacent values above the JavaScript safe integer boundary distinct', () => {
    const a = Uint64('0x20000000000000')
    const b = Uint64('0x20000000000001')
    expect(BigInt(b) - BigInt(a)).toBe(1n)
  })

  test('accepts the unsigned high bit without a sign conversion', () => {
    expect(BigInt(Uint64('0x8000000000000000'))).toBe(1n << 63n)
    expect(BigInt(Uint256('0x8' + '0'.repeat(63)))).toBe(1n << 255n)
  })

  test('accepts the exact uint256 maximum', () => {
    const max = '0x' + 'f'.repeat(64)
    expect(isUint256(max)).toBe(true)
    expect(BigInt(Uint256(max))).toBe((1n << 256n) - 1n)
  })

  test('allows widening an already validated maximum uint64', () => {
    const value = Uint64('0xffffffffffffffff')
    expect(isUint256(value)).toBe(true)
    expect(Uint256(value)).toBe(value)
  })

  test('classifies wide but canonical input independently of syntax', () => {
    const classify = value => [isQuantity(value), isUint64(value), isUint256(value)]
    expect(classify('0x1' + '0'.repeat(16))).toEqual([true, false, true])
    expect(classify('0x1' + '0'.repeat(64))).toEqual([true, false, false])
  })

  test('rejects a padded zero despite having enough room in both widths', () => {
    rejectsBoth('0x00')
  })

  test('rejects a padded nonzero value even at the exact smaller width', () => {
    rejectsBoth('0x0' + 'f'.repeat(15))
  })

  test('does not normalize uppercase hexadecimal input', () => {
    rejectsBoth('0x1B')
  })

  test('does not accept signed values', () => {
    rejectsBoth('-0x1')
    rejectsBoth('+0x1')
  })

  test('rejects JavaScript numeric separators in wire text', () => {
    rejectsBoth('0x1_000')
  })

  test('does not parse a partial quantity before a decimal point', () => {
    rejectsBoth('0x1.5')
  })

  test('requires the prefix and at least one digit even for empty byte data', () => {
    rejectsBoth('0x')
    rejectsBoth('1')
  })

  test('distinguishes prefixed data from a decimal number string', () => {
    rejectsBoth('123')
    expect(BigInt(Uint64('0x123'))).toBe(291n)
  })

  test('does not strip text whitespace during validation', () => {
    rejectsBoth('\t0x10')
    rejectsBoth('0x10\r\n')
  })

  test('requires ASCII digits even for visually similar numerals', () => {
    rejectsBoth('0x１')
  })

  test('does not treat a one-element JSON array as a scalar', () => {
    rejectsBoth(['0x1'])
  })

  test('rejects boxed strings even though they expose a numeric length', () => {
    rejectsBoth(Object('0x1'))
  })

  test('distinguishes a JSON number from its canonical wire encoding', () => {
    rejectsBoth(JSON.parse('0'))
    expect(Uint256(JSON.parse('"0x0"'))).toBe('0x0')
  })

  test('does not auto-encode a native bigint', () => {
    rejectsBoth(1n)
  })

  test('returns false on omitted optional values without reading their length', () => {
    for (const guard of [isUint64, isUint256]) {
      expect(guard()).toBe(false)
      expect(guard(null)).toBe(false)
    }
  })

  test('preserves canonical input beyond the bounded domains as a Quantity', () => {
    const value = '0x' + 'ab'.repeat(128)
    expect(Quantity(value)).toBe(value)
    expect(isUint64(value) || isUint256(value)).toBe(false)
  })
})

describe('wire shapes shared by multiple fields', () => {
  test('a canonical lower-case address can also represent an unsigned integer', () => {
    const value = types.Address('0x' + 'a1'.repeat(20))
    expect(isUint64(value)).toBe(false)
    expect(Uint256(value)).toBe(value)
  })

  test('address padding is significant even for an all-zero address', () => {
    const zero = types.Address('0x' + '0'.repeat(40))
    expect(isQuantity(zero)).toBe(false)
    expect(isUint256(zero)).toBe(false)
  })

  test('a mixed-case address retains its spelling and is not a canonical quantity', () => {
    const value = '0x' + 'aB'.repeat(20)
    expect(types.Address(value)).toBe(value)
    expect(isUint256(value)).toBe(false)
  })

  test('a full-width hexadecimal value can satisfy both hash and quantity fields', () => {
    const value = Uint256('0x' + 'ab'.repeat(32))
    expect(types.Hash(value)).toBe(value)
    expect(isUint64(value)).toBe(false)
  })

  test('a padded block hash must not be converted into a block number', () => {
    const value = types.Hash('0x' + '0'.repeat(63) + '1')
    expect(isQuantity(value)).toBe(false)
    expect(isUint256(value)).toBe(false)
    expect(Uint64('0x1')).not.toBe(value)
  })

  test('block tag constants are separate from every numeric selection', () => {
    for (const tag of Object.values(types.BlockTag)) {
      expect([isQuantity(tag), isUint64(tag), isUint256(tag), types.isHash(tag)]).toEqual([false, false, false, false])
    }
  })
})
