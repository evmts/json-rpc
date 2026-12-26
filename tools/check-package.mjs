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
    import { types, EthMethod, eth_getBalance } from '@tevm/json-rpc'
    if (EthMethod.eth_getBalance !== 'eth_getBalance' || eth_getBalance.method !== EthMethod.eth_getBalance ||
        types.Uint64('0x1') !== '0x1') throw new Error('Invalid runtime exports')
  `], { cwd: consumer, stdio: 'inherit' })

  appendFileSync(join(source, 'src/index.d.ts'), "\nexport { MissingForTypecheck } from './JsonRpc.js'\n")
  const failure = spawnSync('bun', ['run', 'typecheck'], { cwd: source, env, encoding: 'utf8' })
  assert.notEqual(failure.status, 0)
  assert.match(failure.stdout + failure.stderr, /MissingForTypecheck/)
} finally {
  rmSync(temp, { recursive: true, force: true })
}
