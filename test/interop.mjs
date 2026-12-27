// Executed by the Go interop test. Produce real package-consumer requests
// interleaved with single-field errors against the same method.
import assert from 'node:assert/strict'
import {
  engine_getPayloadBodiesByRangeV1 as range,
  eth_getBalance as balance,
  eth_getBlockByHash as block,
  types,
} from '@tevm/json-rpc'

let state = Number(process.env.FUZZ_SEED ?? 0x650420) >>> 0
const runs = Number(process.env.FUZZ_RUNS ?? 250)
if (!Number.isSafeInteger(runs) || runs < 1) throw new RangeError('FUZZ_RUNS must be a positive integer')

function hex(length) {
  return Array.from({ length }, () => {
    state = (Math.imul(state, 1664525) + 1013904223) >>> 0
    return (state >>> 28).toString(16)
  }).join('')
}

const tags = Object.values(types.BlockTag)
const guards = new Map([
  [balance, (address, selector) => types.isAddress(address) &&
    (tags.includes(selector) || types.isQuantity(selector) || types.isHash(selector))],
  [block, (hash, hydrated) => types.isHash(hash) && typeof hydrated === 'boolean'],
  [range, (start, count) => types.isUint64(start) && types.isUint64(count)],
])

let id = 0
function issue(descriptor, params, valid) {
  assert.equal(guards.get(descriptor)(...params), valid, JSON.stringify(params))
  const request = { jsonrpc: '2.0', id: ++id, method: descriptor.method, params }
  process.stdout.write(JSON.stringify({ request, valid }) + '\n')
}

for (let i = 0; i < runs; i++) {
  const address = types.Address('0x' + hex(20).toUpperCase() + hex(20))
  const hash = types.Hash('0x' + (i % 2 ? '0' : 'f') + hex(63))
  const height = types.Quantity('0x1' + hex(65))
  const selector = [tags[i % tags.length], height, hash][i % 3]
  issue(balance, [address, selector], true)
  issue(balance, [address.slice(0, -1), selector], false)
  issue(balance, [address, ['0x00', null, 'Latest'][i % 3]], false)

  issue(block, [hash, Boolean(i % 2)], true)
  issue(block, ['0xF' + hash.slice(3), false], false)
  issue(block, [hash, 'true'], false)

  const start = types.Uint64('0x' + BigInt('0x' + hex(16)).toString(16))
  const count = types.Uint64(i % 2 ? '0x0' : '0xffffffffffffffff')
  issue(range, [start, count], true)
  issue(range, ['0x1' + hex(16), count], false)
  issue(range, [start, '0x0' + count.slice(2)], false)
}
