import { describe, expect, test } from 'bun:test'
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'

const root = join(import.meta.dir, '..')

/**
 * Type-checks `source` against the package as a user sees it: the import of '@tevm/json-rpc' is
 * resolved through package.json "exports", so it needs the declarations that
 * `zig build generate` (or `bun run build:types`) writes. Returns the compiler output.
 */
function typecheck(name: string, source: string): string {
  const dir = join(root, 'dist', 'consumer-tests', name)
  mkdirSync(dir, { recursive: true })
  writeFileSync(join(dir, 'index.ts'), source)
  writeFileSync(
    join(dir, 'tsconfig.json'),
    JSON.stringify({
      compilerOptions: {
        target: 'ES2022',
        lib: ['ES2022', 'DOM'],
        module: 'NodeNext',
        moduleResolution: 'NodeNext',
        strict: true,
        noEmit: true,
        skipLibCheck: false,
        types: [],
      },
      files: ['index.ts'],
    }),
  )
  const tsc = Bun.spawnSync([process.execPath, 'run', 'tsc', '-p', dir, '--pretty', 'false'], { cwd: root })
  return tsc.stdout.toString() + (tsc.exitCode === 0 ? '' : tsc.stderr.toString())
}

describe('published type declarations', () => {
  test('the README TypeScript example type-checks', () => {
    const readme = readFileSync(join(root, 'README.md'), 'utf8')
    const example = readme.match(/### TypeScript\s+```typescript\n([\s\S]*?)```/)?.[1]
    expect(example).toContain("from '@tevm/json-rpc'")

    expect(typecheck('readme', example!)).toBe('')
  })

  test('branded types and block tags are checked instead of widening to any or string', () => {
    // An unused @ts-expect-error is itself an error, so this fails if a type widens.
    const source = `
      import { eth_getBalance, types } from '@tevm/json-rpc'
      import type { Address, Hash, Quantity } from '@tevm/json-rpc'

      declare const hash: Hash
      // @ts-expect-error a Hash is not an Address
      export const fromHash: Address = hash
      // @ts-expect-error an unvalidated string is not a Quantity
      export const unvalidated: Quantity = '0x1a'

      export const params: eth_getBalance.Params = {
        address: types.Address('0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb0'),
        block: 'latest',
      }
      // @ts-expect-error 'newest' is not a block tag
      export const badTag: eth_getBalance.Params = { address: params.address, block: 'newest' }
    `
    expect(typecheck('brands', source)).toBe('')
  })
})
