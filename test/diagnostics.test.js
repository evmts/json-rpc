import { describe, expect, test } from 'bun:test'
import { types } from '@tevm/json-rpc'
import * as errors from '../src/types/JsonRpcError.js'

const { formatInvalidValue, InvalidParamsError, ResourceUnavailableError } = errors

function rejected(create, value) {
  try {
    create(value)
  } catch (error) {
    expect(error).toBeInstanceOf(types.JsonRpcError)
    expect(error.name).toBe('InvalidParamsError')
    expect(error.code).toBe(types.JsonRpcErrorCode.INVALID_PARAMS)
    return error
  }
  throw new Error('unexpectedly accepted invalid wire value')
}

describe('validation diagnostics', () => {
  test('identifies the requested bit width when two constructors reject the same quantity', () => {
    const input = '0x1' + '0'.repeat(64)
    expect(rejected(types.Uint64, input).message).toBe('Expected a uint64 quantity, got "' + input + '"')
    expect(rejected(types.Uint256, input).message).toBe('Expected a uint256 quantity, got "' + input + '"')
  })

  test('bounds width diagnostics even for a large canonical quantity', () => {
    const input = '0x' + 'f'.repeat(262144)
    expect(types.isQuantity(input)).toBe(true)
    for (const create of [types.Uint64, types.Uint256]) {
      const { message } = rejected(create, input)
      expect(message.length).toBeLessThan(256)
      expect(message).toContain('0xffff')
      expect(message).toContain('262146 characters')
    }
  })

  test('distinguishes the two fixed-size field requirements for abbreviated input', () => {
    expect(rejected(types.Address, '0x12').message).toContain('20-byte hex string')
    expect(rejected(types.Hash, '0x12').message).toContain('32-byte hash')
  })

  test('explains canonical form for a padded quantity', () => {
    const { message } = rejected(types.Quantity, '0x0001')
    expect(message).toContain('no leading zeros')
    expect(message).toContain('lowercase')
  })

  test('guards do not invoke conversion hooks to classify nonstrings', () => {
    let conversions = 0
    const input = { [Symbol.toPrimitive]() { conversions++; return '0x1' } }
    for (const guard of [types.isAddress, types.isHash, types.isQuantity, types.isUint64, types.isUint256]) {
      expect(guard(input)).toBe(false)
    }
    expect(conversions).toBe(0)
  })

  test('uses string conversion once to display an invalid object', () => {
    const hints = []
    const value = { [Symbol.toPrimitive](hint) { hints.push(hint); return 'draft' } }
    expect(rejected(types.Uint64, value).message).toContain('got "draft"')
    expect(hints).toEqual(['string'])
  })

  test('retains a bounded parameter failure if diagnostic formatting throws', () => {
    const value = { toString() { throw new Error('unavailable') } }
    for (const create of [types.Uint64, types.Uint256]) {
      expect(rejected(create, value).message).toContain('got "<unprintable>"')
    }
  })

  test('formats a symbol in bounded quantity diagnostics without a coercion error', () => {
    expect(rejected(types.Uint256, Symbol('missing')).message).toContain('Symbol(missing)')
  })

  test('falls back to a primitive value when toString returns an object', () => {
    const value = { toString() { return {} }, valueOf() { return 17 } }
    expect(formatInvalidValue(value)).toBe('17')
  })

  test('keeps a printable empty value distinct from an unprintable one', () => {
    expect(formatInvalidValue('')).toBe('')
    expect(formatInvalidValue({ [Symbol.toPrimitive]() { return {} } })).toBe('<unprintable>')
  })

  test('does not turn automatic formatting failures into nested causes', () => {
    const error = rejected(types.Uint64, Object.create(null))
    expect(error.cause).toBeUndefined()
  })
})

describe('public RPC errors', () => {
  for (const [name, code] of Object.entries({
    ParseError: -32700,
    InvalidRequestError: -32600,
    MethodNotFoundError: -32601,
    InvalidParamsError: -32602,
    InternalError: -32603,
    InvalidInputError: -32000,
    ResourceNotFoundError: -32001,
    ResourceUnavailableError: -32002,
    TransactionRejectedError: -32003,
    MethodNotSupportedError: -32004,
    LimitExceededError: -32005,
    VersionNotSupportedError: -32006,
  })) {
    test(`${name} keeps its protocol code and optional cause`, () => {
      const cause = new Error('original')
      const error = errors[name]('request failed', cause)
      expect(error).toBeInstanceOf(types.JsonRpcError)
      expect(error.name).toBe(name)
      expect(error.code).toBe(code)
      expect(error.message).toBe('request failed')
      expect(error.cause).toBe(cause)
      expect(errors[name]('another request').cause).toBeUndefined()
    })
  }

  test('uses the supplied error name in a standard Error description', () => {
    const error = new types.JsonRpcError('BalanceUnavailable', 'no block', types.JsonRpcErrorCode.RESOURCE_UNAVAILABLE)
    expect(String(error)).toBe('BalanceUnavailable: no block')
    expect(error.code).toBe(-32002)
  })

  test('retains the full cause chain when translating a validation error', () => {
    const original = new TypeError('missing field')
    const inner = InvalidParamsError('invalid arguments', original)
    const outer = ResourceUnavailableError('cannot complete request', inner)
    expect(outer.cause).toBe(inner)
    expect(outer.cause.cause).toBe(original)
    expect(outer.code).not.toBe(inner.code)
  })

  test('preserves a multiline Unicode message without wrapping or trimming it', () => {
    const message = '  結果\nsecond line  '
    expect(InvalidParamsError(message).message).toBe(message)
  })

  test('independent failures do not reuse a mutable error instance', () => {
    const a = rejected(types.Uint64, '0x00')
    const b = rejected(types.Uint64, '0x00')
    a.message = 'consumed'
    expect(b.message).toContain('0x00')
  })

  test('exposes distinct numeric codes for every named protocol failure', () => {
    const codes = Object.values(types.JsonRpcErrorCode)
    expect(codes.every(Number.isInteger)).toBe(true)
    expect(new Set(codes).size).toBe(codes.length)
    expect(codes.slice().sort((a, b) => a - b)).toEqual([
      -32700, -32603, -32602, -32601, -32600, -32006, -32005, -32004, -32003, -32002, -32001, -32000,
    ])
  })
})
