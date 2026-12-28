// Exercise the npm lifecycle in an isolated source copy with no generated
// declaration files. Use the project's already installed compiler throughout.
import { execFileSync, spawnSync } from 'node:child_process'
import { appendFileSync, cpSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { delimiter, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'
import assert from 'node:assert/strict'

const root = fileURLToPath(new URL('../', import.meta.url))
const temp = mkdtempSync(join(tmpdir(), 'json-rpc-pack-'))
const source = join(temp, 'source')
const consumer = join(temp, 'consumer')
const installed = join(consumer, 'node_modules/@tevm/json-rpc')
const tsc = resolve(root, 'node_modules/.bin/tsc')
const env = { ...process.env, PATH: join(root, 'node_modules/.bin') + delimiter + process.env.PATH }
try {
  mkdirSync(join(source, 'execution-apis'), { recursive: true })
  mkdirSync(join(source, 'src'))
  mkdirSync(installed, { recursive: true })
  for (const path of [
    'build.zig', 'build.zig.zon', 'tools', 'tsconfig.json', 'package.json', '.npmignore',
    'execution-apis/openrpc.json', 'src/types', 'src/types.zig', 'src/root.zig', 'src/index.js', 'src/index.d.ts', 'src/declarations.test-d.ts',
  ]) {
    cpSync(join(root, path), join(source, path), { recursive: true })
  }
  execFileSync('npm', ['pack', '--offline', '--pack-destination', temp], { cwd: source, stdio: 'inherit', env })
  const { version } = JSON.parse(readFileSync(join(source, 'package.json'), 'utf8'))
  execFileSync('tar', ['-xzf', join(temp, 'tevm-json-rpc-' + version + '.tgz'), '--strip-components=1', '-C', installed])
  writeFileSync(join(consumer, 'package.json'), '{"type":"module"}')
  cpSync(join(source, 'src/declarations.test-d.ts'), join(consumer, 'consumer.ts'))
  // Compile a consumer of every declared method against the installed tarball.
  // Read names and valid tuple lengths from OpenRPC before consulting the exports.
  const { methods } = JSON.parse(readFileSync(join(root, 'execution-apis/openrpc.json'), 'utf8'))
  const names = methods.map(({ name }) => name).sort()
  assert.ok(names.length > 0)
  assert.equal(new Set(names).size, names.length)
  const checks = ["import * as packed from '@tevm/json-rpc'"]
  for (const { name, params } of methods) {
    assert.match(name, /^(debug|engine|eth)_[a-zA-Z0-9_]+$/)
    const key = JSON.stringify(name)
    const min = params.findLastIndex(param => param.required === true) + 1
    const lengths = Array.from({ length: params.length - min + 1 }, (_, i) => min + i)
    checks.push(
      `assert<Equal<typeof packed.${name}.method, ${key}>>()`,
      `assert<Equal<packed.${name}.Params, JsonRpcParams<${key}>>>()`,
      `assert<Equal<packed.${name}.Result, JsonRpcResult<${key}>>>()`,
      `assert<Equal<JsonRpcParams<${key}>['length'], ${lengths.join(' | ')}>>()`,
    )
  }
  checks.push(`assert<Equal<JsonRpcMethod, ${names.map(name => JSON.stringify(name)).join(' | ')}>>()`)
  appendFileSync(join(consumer, 'consumer.ts'), '\n' + checks.join('\n') + '\n')
  const readme = readFileSync(join(root, 'README.md'), 'utf8')
  const zigExample = readme.split('```zig\n')[1].split('```')[0]
  writeFileSync(join(source, 'example.zig'), zigExample)
  execFileSync('zig', ['test', '--dep', 'specs', '-Mroot=example.zig', '-Mspecs=src/root.zig'], { cwd: source, stdio: 'inherit' })
  const example = readme.split('```typescript\n')[1].split('```')[0]
  writeFileSync(join(consumer, 'example.ts'), example)
  const sourceExample = readFileSync(join(root, 'src/README.md'), 'utf8').split('```typescript\n')[1].split('```')[0]
  writeFileSync(join(consumer, 'source-example.ts'), sourceExample)
  execFileSync(tsc, ['--ignoreConfig', '--noEmit', '--strict', '--module', 'nodenext', '--target', 'esnext',
    '--types', '', 'consumer.ts', 'example.ts', 'source-example.ts'], { cwd: consumer, stdio: 'inherit' })
  execFileSync(process.execPath, ['--input-type=module', '-e', `
    import assert from 'node:assert/strict'
    import { readFileSync } from 'node:fs'
    import * as packed from '@tevm/json-rpc'
    const names = JSON.parse(readFileSync(0, 'utf8'))
    assert.deepEqual(Object.keys(packed).filter(key => key.includes('_')).sort(), names)
    const namespaces = { debug: packed.DebugMethod, engine: packed.EngineMethod, eth: packed.EthMethod }
    for (const name of names) {
      assert.equal(packed[name].method, name)
      assert.equal(namespaces[name.split('_')[0]][name], name)
    }
    assert.equal(packed.types.Uint64('0x1'), '0x1')
  `], { cwd: consumer, input: JSON.stringify(names), stdio: ['pipe', 'inherit', 'inherit'] })

  appendFileSync(join(source, 'src/index.d.ts'), "\nexport { MissingForTypecheck } from './JsonRpc.js'\n")
  const failure = spawnSync('bun', ['run', 'typecheck'], { cwd: source, env, encoding: 'utf8' })
  assert.notEqual(failure.status, 0)
  assert.match(failure.stdout + failure.stderr, /MissingForTypecheck/)

  // Regenerate the full checkout with a one-method spec. This must remove
  // stale methods while keeping the public Zig namespace imports usable.
  const subset = methods.filter(({ name }) => name === 'eth_getBalance')
  writeFileSync(join(source, 'execution-apis/openrpc.json'), JSON.stringify({ methods: subset }))
  execFileSync('zig', ['build', 'generate'], { cwd: source, stdio: 'inherit' })
  cpSync(join(root, 'test/zig-consumer/eth-only.zig'), join(source, 'eth-only.zig'))
  execFileSync('zig', ['test', '--dep', 'specs', '-Mroot=eth-only.zig', '-Mspecs=src/root.zig'], { cwd: source, stdio: 'inherit' })
} finally {
  rmSync(temp, { recursive: true, force: true })
}
