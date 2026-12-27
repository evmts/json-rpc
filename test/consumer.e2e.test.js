import { describe, expect, test } from 'bun:test'
import {
  DebugMethod, EngineMethod, EthMethod, debug_getRawHeader, engine_exchangeCapabilities,
  engine_getPayloadBodiesByRangeV1, eth_accounts, eth_blockNumber, eth_feeHistory,
  eth_getBalance, eth_getBlockByHash, eth_getLogs, types,
} from '@tevm/json-rpc'

// Model the consumer's JSON boundary with local fixtures. The package exports
// constructors and method descriptors, and leaves transport to its callers.
const wire = value => JSON.parse(JSON.stringify(value))
const account = '0x' + 'aB'.repeat(20)
const blockHash = '0x' + '01'.repeat(32)

describe('offline package consumer', () => {
  test('uses an account list entry in a tagged balance request', () => {
    const incoming = wire({ jsonrpc: '2.0', id: 1, result: [account] })
    const stored = incoming.result.map(types.Address)
    const request = wire({ jsonrpc: '2.0', id: 2, method: eth_getBalance.method, params: [stored[0], types.BlockTag.safe] })
    expect(request).toEqual({ jsonrpc: '2.0', id: 2, method: 'eth_getBalance', params: [account, 'safe'] })
    const balance = types.Quantity(wire({ result: '0xde0b6b3a7640000' }).result)
    expect(BigInt(balance)).toBe(10n ** 18n)
  })

  test('reuses a reported height across eth and debug without numeric conversion', () => {
    const block = types.Quantity(wire({ result: '0x20000000000001' }).result)
    const batch = wire([
      { id: 0, method: eth_getBalance.method, params: [types.Address(account), block] },
      { id: 'header', method: debug_getRawHeader.method, params: [block] },
    ])
    expect(batch[1].method).toBe(DebugMethod.debug_getRawHeader)
    expect(batch[0].params[1]).toBe(batch[1].params[0])
    expect(BigInt(batch[1].params[0])).toBe(9007199254740993n)
  })

  test('carries the leading zero byte of a block identifier through lookup', () => {
    const hash = types.Hash(wire({ result: { hash: blockHash } }).result.hash)
    const request = wire({ method: eth_getBlockByHash.method, params: [hash, false] })
    expect(request).toEqual({ method: 'eth_getBlockByHash', params: [blockHash, false] })
    expect(types.isQuantity(request.params[0])).toBe(false)
  })

  test('retains numeric percentiles beside a hex block count in fee history', () => {
    const request = wire({ method: eth_feeHistory.method, params: [types.Quantity('0xa'), types.BlockTag.latest, [0, 12.5, 100]] })
    expect(request).toEqual({ method: 'eth_feeHistory', params: ['0xa', 'latest', [0, 12.5, 100]] })
  })

  test('retains wildcard and alternative topic slots in a filter object', () => {
    const topic = types.Hash('0x' + '12'.repeat(32))
    const other = types.Hash('0x' + '34'.repeat(32))
    const filter = { address: [types.Address(account)], topics: [null, [topic, other]] }
    const request = wire({ method: eth_getLogs.method, params: [filter] })
    expect(request.method).toBe(EthMethod.eth_getLogs)
    expect(request.params[0].topics[0]).toBeNull()
    expect(request.params[0].topics[1].every(types.isHash)).toBe(true)
    expect(request.params[0].address.every(types.isAddress)).toBe(true)
  })

  test('constructs the engine capability list from public method descriptors', () => {
    const offered = [EngineMethod.engine_newPayloadV3, EngineMethod.engine_forkchoiceUpdatedV3]
    const request = wire({ method: engine_exchangeCapabilities.method, params: [offered] })
    expect(request).toEqual({
      method: 'engine_exchangeCapabilities',
      params: [['engine_newPayloadV3', 'engine_forkchoiceUpdatedV3']],
    })
  })

  test('checks an engine range against uint64 before serializing either field', () => {
    const range = (start, count) => wire({
      method: engine_getPayloadBodiesByRangeV1.method,
      params: [types.Uint64(start), types.Uint64(count)],
    })
    expect(range('0x20000000000001', '0x2')).toEqual({
      method: 'engine_getPayloadBodiesByRangeV1', params: ['0x20000000000001', '0x2'],
    })
    expect(() => range('0x1', '0x10000000000000000')).toThrow(types.JsonRpcError)
  })

  test('validates mixed out-of-order results using the originating method', () => {
    const requests = wire([{ id: 0, method: eth_accounts.method }, { id: 1, method: eth_blockNumber.method }])
    const results = wire([{ id: 1, result: '0xb' }, { id: 0, result: [account] }])
    const validators = new Map([
      [EthMethod.eth_accounts, values => values.map(types.Address)],
      [EthMethod.eth_blockNumber, types.Quantity],
    ])
    const byID = new Map(results.map(({ id, result }) => [id, result]))
    expect(requests.map(({ id, method }) => validators.get(method)(byID.get(id)))).toEqual([[account], '0xb'])
  })

  test('returns a wire-ready parameter failure without losing the request identifier', () => {
    const request = wire({ id: 'balance-1', method: eth_getBalance.method, params: ['0x12', 'latest'] })
    let response
    try {
      types.Address(request.params[0])
    } catch (error) {
      if (!(error instanceof types.JsonRpcError)) throw error
      response = wire({ jsonrpc: '2.0', id: request.id, error: { code: error.code, message: error.message } })
    }
    expect(response).toMatchObject({ jsonrpc: '2.0', id: 'balance-1', error: { code: -32602 } })
    expect(response.error.message).toContain('0x12')
  })

  test('accepts a wire error as the cause of a new local RPC failure', () => {
    const incoming = wire({ id: 4, error: { code: -32001, message: 'Block unavailable' } })
    const upstream = new types.JsonRpcError('MissingBlock', incoming.error.message, incoming.error.code)
    const wrapped = new types.JsonRpcError('BalanceLookup', 'Cannot read balance', types.JsonRpcErrorCode.INTERNAL_ERROR, upstream)
    expect(wrapped.cause.code).toBe(types.JsonRpcErrorCode.RESOURCE_NOT_FOUND)
    expect(wrapped.cause.message).toBe('Block unavailable')
    expect(wrapped.code).toBe(-32603)
  })
})
