// Opt in with bun test/runtime.bench.js [--quick]. No requests leave this process.
import { types } from '@tevm/json-rpc'

const quick = Bun.argv.includes('--quick')
const rounds = quick ? 5 : 25

function measure(name, operation, expected, size = 256) {
  const output = new Array(size)
  const times = []
  for (let round = -3; round < rounds; round++) {
    const start = Bun.nanoseconds()
    for (let i = 0; i < size; i++) output[i] = operation(i)
    const duration = Bun.nanoseconds() - start
    for (let i = 0; i < size; i++) {
      if (output[i] !== expected(i)) throw new Error(name + ' returned an unexpected value at ' + i)
    }
    if (round >= 0) times.push(duration / size)
  }
  times.sort((a, b) => a - b)
  const percentile = p => Math.round(times[Math.ceil(p * rounds) - 1])
  return { name, rounds, medianNs: percentile(0.5), p95Ns: percentile(0.95) }
}

const addresses = Array.from({ length: 256 }, (_, i) => '0xAa' + i.toString(16).padStart(38, '0'))
const words = Array.from({ length: 256 }, (_, i) => '0x' + i.toString(16).padStart(64, '0'))
const fees = Array.from({ length: 256 }, (_, i) => '0x' + ((1n << 256n) - 1n - BigInt(i)).toString(16))
const counts = Array.from({ length: 256 }, (_, i) => '0x' + ((1n << 63n) + BigInt(i)).toString(16))
const mixed = ['0x0', '0x00', null, '0xf', '0x10000000000000000', '0x1g', '0xffffffffffffffff', '0x1A']
const valid = [true, false, false, true, false, false, true, false]
const failures = ['0x01', '0x1' + '0'.repeat(64), '0xA', '42']

function invalidParameter(i) {
  try {
    types.Uint256(failures[i % failures.length])
  } catch (error) {
    if (!(error instanceof types.JsonRpcError)) throw error
    return error.code
  }
  throw new Error('expected parameter failure')
}

console.table([
  measure('address construction', i => types.Address(addresses[i]), i => addresses[i]),
  measure('fixed-size hash validation', i => types.isHash(words[i]), () => true),
  measure('mixed uint64 filtering', i => types.isUint64(mixed[i % mixed.length]), i => valid[i % valid.length]),
  measure('uint64 range construction', i => types.Uint64(counts[i]), i => counts[i]),
  measure('full-width fee construction', i => types.Uint256(fees[i]), i => fees[i]),
  measure('invalid parameter reporting', invalidParameter, () => -32602, 32),
])
