import { describe, expect, test } from 'bun:test'
import { existsSync } from 'node:fs'
import { fileURLToPath } from 'node:url'

const root = fileURLToPath(new URL('..', import.meta.url))
const strict = ['--ignoreConfig', '--noEmit', '--strict', '--target', 'esnext', '--module', 'nodenext', '--types', '']

function tsc(file: string) {
  const { exitCode, stdout } = Bun.spawnSync(['bun', 'x', '--no-install', 'tsc', ...strict, file], { cwd: root })
  return { exitCode, output: stdout.toString() }
}

describe('TypeScript declarations', () => {
  test('are generated', () => {
    // If this fails, run `zig build generate`.
    expect(existsSync(`${root}/src/JsonRpc.d.ts`)).toBe(true)
  })

  test('the public typecheck script checks the declaration fixture', () => {
    const { exitCode } = Bun.spawnSync(['bun', 'run', 'typecheck'], { cwd: root })
    expect(exitCode).toBe(0)
  }, 60_000)

  test('typecheck for a consumer', () => {
    expect(tsc('src/declarations.test-d.ts')).toEqual({ exitCode: 0, output: '' })
  }, 60_000)
})
