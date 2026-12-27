import { expect, test } from 'bun:test'
import { isUint64, Uint64 } from '../src/types/Quantity.js'
import { corpus, defaultSeed } from './corpus.js'

test('shared Uint64 corpus agrees with the guard and constructor', async () => {
  const data = await Bun.file(new URL('./uint64.txt', import.meta.url)).text()
  const seed = Number(process.env.UINT64_SEED ?? defaultSeed)
  expect(data).toBe(corpus(seed))
  for (const [i, line] of data.split('\n').slice(0, -1).entries()) {
    const [expected, input] = line.split('|')
    try {
      expect(isUint64(input)).toBe(expected !== '-')
      if (expected === '-') {
        expect(() => Uint64(input)).toThrow()
      } else {
        expect(Uint64(input)).toBe(input)
        expect(BigInt(Uint64(input)).toString()).toBe(expected)
      }
    } catch (cause) {
      throw new Error('UINT64_SEED=' + seed + ' line=' + (i + 1) + ' input=' + JSON.stringify(input), { cause })
    }
  }
})
