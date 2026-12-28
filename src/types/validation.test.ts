import { describe, expect, test } from 'bun:test'
import { types } from '../index.js'
import * as errors from './JsonRpcError.js'

const address = '0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb0'
const hash = `0x${'0123456789abcdef'.repeat(4)}`

// Values that none of the hex validators may accept.
const neverHex: [string, unknown][] = [
  ['undefined', undefined],
  ['null', null],
  ['number', 26],
  ['bigint', 26n],
  ['object', {}],
  ['empty string', ''],
  ['bare prefix', '0x'],
  ['block tag', 'latest'],
]

// The 'array' cases below stringify to valid hex, so a regex without a type check
// would accept them.
type Case = {
  name: string
  is: (value: unknown) => boolean
  create: (value: any) => unknown
  valid: string[]
  invalid: [string, unknown][]
}

const hardToFormat: [string, unknown, string][] = [
  ['shadowed toString', JSON.parse('{"toString":null}'), '<unprintable>'],
  ['no prototype', Object.create(null), '<unprintable>'],
  ['symbol', Symbol('invalid'), 'Symbol(invalid)'],
]

const cases: Case[] = [
  {
    name: 'Address',
    is: types.isAddress,
    create: types.Address,
    valid: [address, address.toLowerCase(), `0x${'0'.repeat(40)}`, `0x${'F'.repeat(40)}`],
    invalid: [
      ['19.5 bytes', address.slice(0, -1)],
      ['20.5 bytes', `${address}0`],
      ['hash sized', hash],
      ['no prefix', address.slice(2)],
      ['uppercase prefix', address.replace('0x', '0X')],
      ['non-hex digit', `${address.slice(0, -1)}g`],
      ['leading space', ` ${address}`],
      ['trailing newline', `${address}\n`],
      ['array', [address]],
    ],
  },
  {
    name: 'Hash',
    is: types.isHash,
    create: types.Hash,
    valid: [hash, `0x${'0'.repeat(64)}`, `0x${'f'.repeat(64)}`],
    invalid: [
      ['31.5 bytes', hash.slice(0, -1)],
      ['32.5 bytes', `${hash}0`],
      ['address sized', address],
      ['no prefix', hash.slice(2)],
      ['uppercase digits', `0x${'ABCDEF0123456789'.repeat(4)}`],
      ['non-hex digit', `${hash.slice(0, -1)}g`],
      ['leading space', ` ${hash}`],
      ['trailing newline', `${hash}\n`],
      ['array', [hash]],
    ],
  },
  {
    name: 'Quantity',
    is: types.isQuantity,
    create: types.Quantity,
    valid: ['0x0', '0x1', '0xa', '0x10', '0x400', `0x${'f'.repeat(64)}`],
    invalid: [
      ['zero with extra digit', '0x00'],
      ['leading zero', '0x0400'],
      ['decimal', '1024'],
      ['negative', '-0x1'],
      ['uppercase digit', '0x1A'],
      ['non-hex digit', '0x1g'],
      ['leading space', ' 0x1'],
      ['trailing newline', '0x1\n'],
      ['array', ['0x1']],
    ],
  },
]

for (const { name, is, create, valid, invalid } of cases) {
  describe(name, () => {
    test.each(valid)('accepts %s and returns it unchanged', (value) => {
      expect(is(value)).toBe(true)
      expect(create(value)).toBe(value)
    })

    test.each(hardToFormat)('preserves the RPC error for %s', (_, value, description) => {
      expect(is(value)).toBe(false)
      let thrown: unknown
      try {
        create(value)
      } catch (error) {
        thrown = error
      }
      expect(thrown).toBeInstanceOf(types.JsonRpcError)
      expect(thrown).toMatchObject({ name: 'InvalidParamsError', code: -32602 })
      expect((thrown as Error).message).toContain(description)
    })

    test.each([...neverHex, ...invalid])('rejects %s', (_label, value) => {
      expect(is(value)).toBe(false)

      let thrown: any
      try {
        create(value)
      } catch (error) {
        thrown = error
      }
      // Servers forward name/code to the client, so the kind of error is contractual.
      expect(thrown).toBeInstanceOf(types.JsonRpcError)
      expect(thrown.name).toBe('InvalidParamsError')
      expect(thrown.code).toBe(-32602)
      expect(thrown.message).toContain(`got "${value}"`)
    })
  })
}

describe('JSON-RPC errors', () => {
  // Codes are written out from JSON-RPC 2.0 section 5.1 and EIP-1474, not read
  // from JsonRpcErrorCode, so that a changed constant is detected.
  test.each([
    ['ParseError', errors.ParseError, -32700],
    ['InvalidRequestError', errors.InvalidRequestError, -32600],
    ['MethodNotFoundError', errors.MethodNotFoundError, -32601],
    ['InvalidParamsError', errors.InvalidParamsError, -32602],
    ['InternalError', errors.InternalError, -32603],
    ['InvalidInputError', errors.InvalidInputError, -32000],
    ['ResourceNotFoundError', errors.ResourceNotFoundError, -32001],
    ['ResourceUnavailableError', errors.ResourceUnavailableError, -32002],
    ['TransactionRejectedError', errors.TransactionRejectedError, -32003],
    ['MethodNotSupportedError', errors.MethodNotSupportedError, -32004],
    ['LimitExceededError', errors.LimitExceededError, -32005],
    ['VersionNotSupportedError', errors.VersionNotSupportedError, -32006],
  ] as const)('%s has its standard code and keeps the cause', (name, create, code) => {
    const cause = new Error('socket closed')
    const error = create('request failed', cause)

    expect(error).toBeInstanceOf(Error)
    expect(error).toBeInstanceOf(types.JsonRpcError)
    expect(error.name).toBe(name)
    expect(error.code).toBe(code)
    expect(error.message).toBe('request failed')
    expect(error.cause).toBe(cause)
  })

  test('has no own cause unless one is supplied', () => {
    const constructed = new types.JsonRpcError('InternalError', 'request failed', -32603)
    expect(Object.hasOwn(constructed, 'cause')).toBe(false)
    expect(Object.hasOwn(errors.InternalError('request failed'), 'cause')).toBe(false)

    const cause = new Error('socket closed')
    expect(Object.hasOwn(errors.InternalError('request failed', cause), 'cause')).toBe(true)
  })
})

test('bounded quantities enforce their exact width', () => {
  expect(types.Uint64('0xffffffffffffffff')).toBe('0xffffffffffffffff')
  expect(() => types.Uint64('0x10000000000000000')).toThrow(types.JsonRpcError)
  expect(types.Uint256('0x10000000000000000')).toBe('0x10000000000000000')
  const wide = ('0x1' + '0'.repeat(64)) as types.Hex
  expect(() => types.Uint256(wide)).toThrow(types.JsonRpcError)
  expect(types.Quantity(wide)).toBe(wide)
})
