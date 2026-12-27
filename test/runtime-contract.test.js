import { describe, expect, test } from 'bun:test'
import { readFileSync } from 'node:fs'
import * as rpc from '@tevm/json-rpc'
import * as primitives from '../src/types/index.js'

const { types, EthMethod, EngineMethod, DebugMethod } = rpc
const methods = [...Object.values(EthMethod), ...Object.values(EngineMethod), ...Object.values(DebugMethod)]

function document(module) {
  const [group, label] = module.method.split('_')
  const url = new URL('../src/' + group + '/' + label + '/' + module.method + '.json', import.meta.url)
  return JSON.parse(readFileSync(url, 'utf8'))
}

describe('runtime entry point', () => {
  test('provides a named method module for every namespace entry', () => {
    for (const method of methods) expect(rpc[method]?.method).toBe(method)
  })

  test('has no unregistered wire method exports', () => {
    const exports = Object.keys(rpc).filter(name => name.includes('_'))
    expect(exports.sort()).toEqual(methods.slice().sort())
  })

  test('keeps all method namespaces disjoint', () => {
    expect(new Set(methods).size).toBe(methods.length)
  })

  test('retains separate method modules for different protocol versions', () => {
    const versions = Object.entries(EngineMethod).filter(([name]) => /^engine_getPayloadV\d+$/.test(name))
    expect(versions.length).toBeGreaterThan(1)
    const modules = versions.map(([key]) => rpc[key])
    expect(new Set(modules).size).toBe(versions.length)
  })

  test('keeps generated method modules free of runtime schema and example data', () => {
    for (const name of methods) expect(Object.keys(rpc[name])).toEqual(['method'])
  })

  test('keeps primitive constructors and guards available as paired namespace members', () => {
    for (const name of ['Address', 'Hash', 'Quantity', 'Uint64', 'Uint256']) {
      expect(typeof types[name]).toBe('function')
      expect(typeof types['is' + name]).toBe('function')
      expect(types[name]).toBe(primitives[name])
      expect(types['is' + name]).toBe(primitives['is' + name])
    }
  })

  test('exposes compile-time wire aliases only as types', () => {
    for (const alias of ['Hex', 'BlockSpec', 'JsonRpcParams', 'JsonRpcResult', 'JsonRpcRequestFn']) {
      expect(Object.hasOwn(rpc, alias)).toBe(false)
      expect(Object.hasOwn(types, alias)).toBe(false)
    }
  })

  test('uses the canonical runtime wire names as block tag keys', () => {
    expect(types.BlockTag).toEqual({
      earliest: 'earliest', finalized: 'finalized', safe: 'safe', latest: 'latest', pending: 'pending',
    })
  })
})

// Compare the public guards to the corresponding generated schema constraints.
// The examples deliberately straddle field widths and encoding categories.
function compare(schema, guard, values) {
  expect(schema.type).toBe('string')
  expect(typeof schema.pattern).toBe('string')
  const allowed = new RegExp(schema.pattern)
  for (const value of values) expect(guard(value)).toBe(typeof value === 'string' && allowed.test(value))
}

const numbers = [
  '0x0', '0x00', '0xb', '0xB', '0xffffffffffffffff', '0x10000000000000000',
  '0x' + 'f'.repeat(64), '0x1' + '0'.repeat(64), 0, null,
]
const fixed = [
  '0x' + '00'.repeat(20), '0x' + 'Aa'.repeat(20), '0x' + '00'.repeat(32),
  '0x' + 'AB'.repeat(32), '0x' + 'ab'.repeat(32), '0x1', 0, null,
]

describe('runtime and OpenRPC agreement', () => {
  test('exposes exactly the block choices shared by debug and eth tag selectors', () => {
    const selectors = [
      document(rpc.eth_getBalance).params[1].schema.anyOf,
      document(rpc.debug_getRawHeader).params[0].schema.oneOf,
      document(rpc.eth_feeHistory).params[1].schema.oneOf,
    ]
    for (const variants of selectors) {
      expect(variants.find(field => field.enum).enum.slice().sort()).toEqual(Object.values(types.BlockTag).sort())
    }
  })

  test('recognizes every supported variant of a balance block selector', () => {
    const variants = document(rpc.eth_getBalance).params[1].schema.anyOf
    for (const input of [...fixed, ...numbers, 'safe', 'final', 'pending']) {
      const supported = typeof input === 'string' && variants.some(item =>
        item.enum ? item.enum.includes(input) : new RegExp(item.pattern).test(input))
      expect(types.isQuantity(input) || types.isHash(input) || Object.values(types.BlockTag).includes(input))
        .toBe(supported)
    }
  })

  test('shares the address domain between an account list result and the balance input', () => {
    compare(document(rpc.eth_accounts).result.schema.items, types.isAddress, fixed)
    compare(document(rpc.eth_getBalance).params[0].schema, types.isAddress, fixed)
  })

  test('uses the same quantity domain for the returned height and fee-history block count', () => {
    compare(document(rpc.eth_blockNumber).result.schema, types.isQuantity, numbers)
    compare(document(rpc.eth_feeHistory).params[0].schema, types.isQuantity, numbers)
  })

  test('aligns a scalar block hash with the engine payload hash array items', () => {
    compare(document(rpc.eth_getBlockByHash).params[0].schema, types.isHash, fixed)
    compare(document(rpc.engine_getPayloadBodiesByHashV1).params[0].schema.items, types.isHash, fixed)
  })

  test('checks both ends of a payload range using the same uint64 domain', () => {
    const range = document(rpc.engine_getPayloadBodiesByRangeV1)
    expect(range.params).toHaveLength(2)
    for (const param of range.params) compare(param.schema, types.isUint64, numbers)
  })

  test('distinguishes execution header counters from the wider base fee', () => {
    const fields = document(rpc.engine_newPayloadV1).params[0].schema.properties
    for (const key of ['timestamp', 'gasUsed', 'gasLimit', 'blockNumber']) {
      compare(fields[key], types.isUint64, numbers)
    }
    compare(fields.baseFeePerGas, types.isUint256, numbers)
  })

  test('accepts the same addresses in single and multi-account log filters', () => {
    const options = document(rpc.eth_getLogs).params[0].schema.properties.address.oneOf
    compare(options.find(option => option.type === 'string'), types.isAddress, fixed)
    compare(options.find(option => option.type === 'array').items, types.isAddress, fixed)
  })
})
