import { describe, expect, test } from 'bun:test'
import { readdirSync, readFileSync } from 'node:fs'
import { join } from 'node:path'
import { DebugMethod, EngineMethod, EthMethod } from '../index.js'

// Lives in src/types because `zig build clean` deletes the namespace directories.
const src = join(import.meta.dir, '..')

describe.each([
  ['debug', DebugMethod],
  ['engine', EngineMethod],
  ['eth', EthMethod],
] as [string, Record<string, string>][])('%s methods', (namespace, methods) => {
  const directories = readdirSync(join(src, namespace), { withFileTypes: true })
    .filter((entry) => entry.isDirectory())
    .map((entry) => entry.name)

  // The per-method OpenRPC document is the source of truth for the wire name.
  const specNames = directories.map((directory) => {
    const file = join(src, namespace, directory, `${namespace}_${directory}.json`)
    return JSON.parse(readFileSync(file, 'utf8')).name as string
  })

  test('enum maps every specified method, and nothing else, to its wire name', () => {
    expect(specNames.length).toBeGreaterThan(0)
    expect(methods).toEqual(Object.fromEntries(specNames.map((name) => [name, name])))
  })

  test('each method module exports the wire name from its specification', async () => {
    const exported = await Promise.all(
      directories.map(async (directory) => {
        const file = join(src, namespace, directory, `${namespace}_${directory}.js`)
        return (await import(file)).method
      }),
    )
    expect(exported).toEqual(specNames)
  })
})
