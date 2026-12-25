// Compiled, never run, by declarations.test.ts. Imports the package by name so
// that its `exports` map is resolved the way a consumer resolves it.
import type { Address, Hash, Hex, JsonRpcParams, JsonRpcRequestFn, JsonRpcResult, Quantity } from '@tevm/json-rpc'
import { EthMethod, eth_getBalance, types } from '@tevm/json-rpc'

declare const request: JsonRpcRequestFn
declare const address: Address
declare const hash: Hash

type Equal<A, B> = (<T>() => T extends A ? 1 : 2) extends <T>() => T extends B ? 1 : 2 ? true : false
const assert = <T extends true>(): T | void => {}

assert<Equal<JsonRpcResult<'eth_getBalance'>, Quantity>>()
assert<Equal<JsonRpcParams<'eth_chainId'>, []>>()
assert<Equal<eth_getBalance.Params, JsonRpcParams<'eth_getBalance'>>>()
assert<Equal<typeof eth_getBalance.method, 'eth_getBalance'>>()

export async function objectParamsAndResults() {
  const logs = await request({ method: 'eth_getLogs', params: [{ address, topics: [hash, [hash, hash]] }] })
  for (const log of logs) {
    // The specification allows hashes or logs here.
    if (typeof log === 'string') continue
    assert<Equal<typeof log.transactionHash, Hash>>()
    assert<Equal<typeof log.data, Hex | undefined>>()
    // @ts-expect-error - not a log property
    log.txHash
  }

  // @ts-expect-error - misspelled filter property
  await request({ method: 'eth_getLogs', params: [{ adress: address }] })
  // @ts-expect-error - a filter is an object, not a quantity
  await request({ method: 'eth_getLogs', params: [types.Quantity('0x1')] })
}

export async function nullableResults() {
  const block = await request({ method: EthMethod.eth_getBlockByNumber, params: ['latest', false] })
  // @ts-expect-error - the block may not exist
  block.hash
  if (block) assert<Equal<typeof block.hash, Hash>>()
  // @ts-expect-error - hydratedTransactions is a boolean
  await request({ method: 'eth_getBlockByNumber', params: ['latest', 'false'] })
}

export async function optionalParams() {
  await request({ method: 'eth_chainId' })
  await request({ method: 'eth_call', params: [{ to: address }] })
  await request({ method: 'eth_call', params: [{ to: address }, 'latest'] })
  // @ts-expect-error - eth_call requires a transaction
  await request({ method: 'eth_call' })
  // @ts-expect-error - block is required
  await request({ method: 'eth_getBalance', params: [address] })
  // @ts-expect-error - unknown method
  await request({ method: 'eth_getBalanc', params: [address, 'latest'] })
  // @ts-expect-error - an unbranded string is not an address
  await request({ method: 'eth_getBalance', params: ['0x1', 'latest'] })
}

export async function engineEnums() {
  const { status } = await request({ method: 'engine_newPayloadV4', params: {} as JsonRpcParams<'engine_newPayloadV4'> })
  assert<Equal<typeof status, 'VALID' | 'INVALID' | 'SYNCING' | 'ACCEPTED'>>()
}
