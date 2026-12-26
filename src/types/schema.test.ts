import { expect, test } from 'bun:test'
import { existsSync, readFileSync } from 'node:fs'
import { join } from 'node:path'
import { DebugMethod, EngineMethod, EthMethod } from '../index.js'

function spec(name: string) {
  const [namespace, method] = name.split('_')
  const path = join(import.meta.dir, '..', namespace, method, name + '.json')
  return JSON.parse(readFileSync(path, 'utf8'))
}

// The inline schema keywords used by these wire fixtures. This is a test
// oracle for the supplied documents, not a general JSON Schema validator.
function matches(s: any, value: any): boolean {
  if (s.oneOf && s.oneOf.filter((member: any) => matches(member, value)).length !== 1) return false
  if (s.anyOf && !s.anyOf.some((member: any) => matches(member, value))) return false
  if (s.allOf && !s.allOf.every((member: any) => matches(member, value))) return false
  if (s.enum && !s.enum.includes(value)) return false
  if ('const' in s && s.const !== value) return false
  const kind = value === null ? 'null' : Array.isArray(value) ? 'array' : typeof value
  if (s.type && ![s.type].flat().some(t => t === kind || (t === 'integer' && Number.isInteger(value)))) return false
  if (kind === 'string' && s.pattern && !new RegExp(s.pattern).test(value)) return false
  if (kind === 'number' && (value < s.minimum || value > s.maximum)) return false
  if (kind === 'array' && (value.length < s.minItems || value.length > s.maxItems)) return false
  if (kind === 'array' && s.items && !value.every((item: unknown) => matches(s.items, item))) return false
  if (kind === 'object') {
    if (s.required?.some((key: string) => !Object.hasOwn(value, key))) return false
    for (const [key, item] of Object.entries(value)) {
      const property = s.properties?.[key]
      if (property && !matches(property, item)) return false
      if (!property && s.additionalProperties === false && !Object.keys(s.patternProperties ?? {}).some(p => new RegExp(p).test(key))) return false
    }
  }
  return true
}

function accepts(method: any, params: unknown[]) {
  const min = method.params.reduce((n: number, p: any, i: number) => p.required ? i + 1 : n, 0)
  return params.length >= min && params.length <= method.params.length &&
    params.every((v, i) => matches(method.params[i].schema, v))
}

test('raw OpenRPC examples are audited and kept out of method documentation', () => {
  const conflicts: string[] = []
  for (const name of Object.keys({ ...EthMethod, ...DebugMethod, ...EngineMethod })) {
    const method = spec(name)
    for (const [i, example] of (method.examples ?? []).entries()) {
      if (!accepts(method, example.params.map((p: any) => p.value))) conflicts.push(name + '[' + i + '].params')
      if (!matches(method.result.schema, example.result.value)) conflicts.push(name + '[' + i + '].result')
    }
    const [ns, part] = name.split('_')
    for (const ext of ['js', 'zig', 'go']) {
      const file = join(import.meta.dir, '..', ns, part, name + '.' + ext)
      if (ext === 'go' && !existsSync(file)) continue // a source snapshot may omit generated Go
      const code = readFileSync(file, 'utf8')
      expect(code).not.toMatch(/@example|\/\/\/? Example:/)
    }
  }
  if (conflicts.length) console.warn('OpenRPC examples conflicting with their schemas', conflicts)
})

test('examples distinguish canonical numbers, required keys, and nullability', () => {
  const filter = spec('eth_newBlockFilter').result.schema
  expect(matches(filter, '0x01')).toBe(false)
  expect(matches(filter, '0x1')).toBe(true)
  const header = spec('debug_getRawHeader')
  expect(accepts(header, ['0x32026E'])).toBe(false)
  expect(accepts(header, ['0x32026e'])).toBe(true)
  const fees = spec('eth_feeHistory').result.schema
  const history = { baseFeePerGas: ['0x1'], gasUsedRatio: [0.5] }
  expect(matches(fees, { ...history, oldestblock: '0x1' })).toBe(false)
  expect(matches(fees, { ...history, oldestBlock: '0x1' })).toBe(true)
  const status = spec('engine_newPayloadV1').result.schema
  expect(matches(status, { status: 'VALID', validationError: null })).toBe(false)
  expect(matches(status, { status: 'VALID' })).toBe(true)
  expect(matches(status, { status: 'INVALID', validationError: 'Invalid payload' })).toBe(true)
  expect(matches(spec('eth_getTransactionByHash').result.schema, null)).toBe(true)
})

test('wire examples satisfy the corresponding method schemas', () => {
  const hash = '0x' + '00'.repeat(32)
  const address = '0x' + '00'.repeat(20)
  const fixtures: [string, unknown[], unknown][] = [
    ['eth_getBlockByNumber', ['latest', false], null],
    ['eth_getLogs', [{ topics: [hash] }], [hash]],
    ['eth_accounts', [], [address]],
    ['eth_uninstallFilter', ['0x1'], true],
    ['eth_getTransactionByHash', [hash], null],
    ['engine_exchangeCapabilities', [['engine_newPayloadV1']], ['engine_newPayloadV1']],
    ['eth_call', [{}], '0x'],
    ['eth_getStorageAt', [address, '0x00', 'safe'], hash],
    ['eth_sendRawTransaction', ['0x00' + 'ab'.repeat(64)], hash],
    ['engine_getPayloadBodiesByRangeV1', ['0xffffffffffffffff', '0xffffffffffffffff'], []],
  ]
  for (const [name, params, result] of fixtures) {
    const method = spec(name)
    expect(accepts(method, params)).toBe(true)
    expect(matches(method.result.schema, result)).toBe(true)
  }
  expect(accepts(spec('engine_getPayloadV1'), ['0x0000000021f32cc1'])).toBe(true)
})
