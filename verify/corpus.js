// No production imports. BigInt supplies an independent numeric oracle.
export const defaultSeed = 6620192

export function corpus(seed = defaultSeed) {
  if (!Number.isInteger(seed) || seed < 0 || seed > 0xffffffff) throw new RangeError('expected a uint32 seed')
  const inputs = new Set([
    '', '0x', '0x0', '0x00', '0x01', '0xa', '0xA', '0X1', '1', '-0x1', '0x+1',
    '0x1_0', '0x1g', ' 0x1', '0xffffffffffffffff', '0x10000000000000000',
    '0x' + 'f'.repeat(65),
  ])
  let state = seed
  function word() {
    state = (Math.imul(state, 1664525) + 1013904223) >>> 0
    return BigInt(state)
  }
  for (let width = 1; width <= 17; width++) {
    const min = 16n ** BigInt(width - 1)
    const max = 16n * min - 1n
    inputs.add('0x' + min.toString(16))
    inputs.add('0x' + max.toString(16))
    for (let i = 0; i < 4; i++) {
      const bits = (word() << 64n) | (word() << 32n) | word()
      const digits = (min + bits % (max - min + 1n)).toString(16)
      inputs.add('0x' + digits)
      inputs.add('0x0' + digits)
      const j = Number(word() >> 16n) % width
      inputs.add('0x' + digits.slice(0, j) + (i % 2 ? 'A' : 'g') + digits.slice(j + 1))
    }
  }
  return Array.from(inputs, input => {
    let expected = '-'
    try {
      const n = BigInt(input)
      if (n >= 0n && n < 2n ** 64n && '0x' + n.toString(16) === input) expected = n.toString()
    } catch (error) {
      if (!(error instanceof SyntaxError)) throw error
    }
    return expected + '|' + input
  }).join('\n') + '\n'
}

if (import.meta.main) process.stdout.write(corpus(Number(process.env.UINT64_SEED ?? defaultSeed)))
