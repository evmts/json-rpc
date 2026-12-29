# Ethereum JSON-RPC Type Generator

Type-safe TypeScript and Zig code generated from the [official Ethereum JSON-RPC specification](https://github.com/ethereum/execution-apis).

## What This Is

A code generator that transforms the OpenRPC specification (`execution-apis/openrpc.json`) into:

- **TypeScript**: Type-safe interfaces with brand types and tree-shakable exports
- **Zig**: Strongly-typed structs with JSON serialization
- **Coverage**: All 65 methods across `eth`, `debug`, and `engine` namespaces

The OpenRPC spec defines the wire format. The generator owns the three namespace directories and root combinators. Primitive types, public entry points and tests are maintained separately.

## Installation

```bash
npm install @tevm/json-rpc
# or
bun add @tevm/json-rpc
```

## Build from Source

The release workflow uses Zig 0.17.1, Bun 1.4.5 and Node.js 26.15.1 with npm.
The wire checks also need Go 1.20 or newer and a C compiler for the race detector.
Run these commands from the repository root.

```bash
# Install dependencies and generate execution-apis/openrpc.json
git submodule update --init execution-apis
bun install --frozen-lockfile --ignore-scripts
(cd execution-apis && bun install --frozen-lockfile --ignore-scripts && bun run build:spec)

# Generate types from OpenRPC spec and build everything
zig build generate && zig build

# Or step by step:
zig build generate    # Generate type definitions
zig build test        # Generate, then run Zig and Bun tests
bun run typecheck     # Check the public declarations and consumer fixture
bun run test:wire     # Run Go race tests, Node.js interoperability checks and go vet
bun run test:pack     # Check a fresh tarball with Node, npm and tar
```

Regeneration stages the new outputs and replaces the generated namespaces, including obsolete methods. Use `zig build clean` separately only to remove outputs. Run it without other build steps. On interruption, inspect `.json-rpc-stage/old` before retrying. Restore any missing outputs from that backup and move the staging directory aside once no generator is running.

`npm pack` runs generation and typechecking in `prepack`. It needs the same built specification, Zig, Bun and installed TypeScript compiler as the source build. Both `test:wire` and `test:pack` must pass before the release workflow can publish.

## Uint64 wire checks

Run these from the repository root without generating OpenRPC sources.

```sh
lean verify/Uint64.lean
bun test verify/uint64.test.js
go test ./verify
zig test --dep wire -Mroot=verify/uint64.zig -Mwire=src/types/Wire.zig
```

The Lean 4 model proves both round trips for minimal lowercase `0x` quantities
over `Fin (2^64)` and accepted ASCII sequences. The implementation checks are
finite. JavaScript, Go and Zig read the same [fixture](verify/uint64.txt).
Each row gives the expected decimal value or `-` for rejection, followed by
`|` and the input. The generator checks the numeric bound and exact equality
with a BigInt reprint. Bun also checks that the fixture matches the seed.

To try another unsigned 32-bit seed in a scratch checkout, run
`export UINT64_SEED=42`, then `bun verify/corpus.js > verify/uint64.txt`
and rerun the checks. Repeat with seed `6620192` to restore the default.

## Generated Structure

```
src/
├── types/              # Hand-written core types (Address, Hash, Quantity, BlockTag, BlockSpec)
├── eth/                # 40 methods: getBalance, call, sendTransaction, etc.
├── debug/              # 5 methods: getBadBlocks, getRawBlock, etc.
├── engine/             # 20 methods: newPayload, forkchoiceUpdated, etc.
└── JsonRpc.{zig,js,d.ts}  # Root namespace combinators
```

Each method generates:
- `method_name.json` - Stripped OpenRPC spec
- `method_name.zig` - Zig Params/Result structs
- `method_name.js` - JavaScript module exporting the method name
- `method_name.d.ts` - TypeScript `Params` tuple and `Result` type
- `method_name.go` - Go structs using `github.com/evmts/json-rpc/src/types`

## Type System

The primitive types use these wire formats.

- **Address**: `^0x[0-9a-fA-F]{40}$` (20 bytes)
- **Hash**: `^0x[0-9a-f]{64}$` (32 bytes)
- **Quantity**: `^0x(0|[1-9a-f][0-9a-f]*)$` (minimal hex encoding, no leading zeros except `0x0`)
- **BlockTag**: `earliest` | `finalized` | `safe` | `latest` | `pending`
- **BlockSpec**: Union of Quantity | BlockTag | Hash

### Updating callers

Use `types.Uint64` and `types.Uint256` for bounded TypeScript quantities. For example, both arguments of `engine_getPayloadBodiesByRangeV1` require `types.Uint64('0x1')` or another checked uint64. The general JavaScript and Go quantity types have no digit cap. Zig's `Quantity` holds at most 256 bits.

Zig and Go callers should pass hex data as data strings, use boolean flags and arrays directly, and omit absent trailing arguments. Objects preserve JSON fields, and complex unions may use raw JSON. These representations check the outer wire shape without validating every nested property. Zig decoded data and objects borrow from the source `std.json.Value`. Keep its storage alive until you finish reading the result.

## Usage

### TypeScript

```typescript
import { EthMethod, types } from '@tevm/json-rpc'
import type { JsonRpcParams, JsonRpcRequestFn, JsonRpcResult } from '@tevm/json-rpc'

// Look up params and result by method name. Params are positional tuples.
type Params = JsonRpcParams<'eth_getBalance'> // [address: Address, block: BlockSpec]
type Result = JsonRpcResult<'eth_getBalance'> // Quantity

// Type any EIP-1193 style provider. Params and result follow from the method.
declare const request: JsonRpcRequestFn
const address = types.Address('0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb0')
const block = await request({ method: 'eth_getBlockByNumber', params: ['latest', false] })
const logs = await request({ method: 'eth_getLogs', params: [{ address }] })

// Method enums (tree-shakable)
console.log(EthMethod.eth_getBalance) // 'eth_getBalance'
```

Constructing an `Address`, `Hash` or quantity from a malformed value throws a
`types.JsonRpcError` with `name` set to `InvalidParamsError` and `code` set to
`-32602`. To raise your own, pass a name, message, code and optional cause.

```typescript
import { types } from '@tevm/json-rpc'

const cause = new Error('socket closed')
throw new types.JsonRpcError('InternalError', 'request failed', -32603, cause)
```

`error.cause` holds the cause you passed. Without one, the error has no own
`cause` property.

The declarations describe the specification as written: they are checked at
compile time only, and a schema the generator does not understand is `unknown`.

### Zig

Use a generated local checkout as a Zig path dependency. A Git snapshot can
contain outdated wire types. Follow **Build from Source** through
`zig build generate`, then verify the package from the repository root.

```bash
(cd test/zig-consumer && zig build test)
```

The [consumer project](test/zig-consumer) checks the public modules against
the method union, serializes a block lookup to `["latest",false]` and checks
that nested fields survive a round trip through the block, transaction and
receipt result types. The command exits successfully when all tests pass.

For a sibling checkout named `json-rpc`, add
`.specs = .{ .path = "../json-rpc" },` to `.dependencies` in your
`build.zig.zon`. In `build.zig`, use
`const specs = b.dependency("specs", .{ .target = target, .optimize = optimize });`
and `consumer.addImport("specs", specs.module("specs"));` where `consumer` is
your application or test module.

Import any method as `specs.eth.GetBlockByNumber`, `specs.debug.GetRawBlock`
or `specs.engine.GetPayloadV1`. Each exposes `method`, `Params` and `Result`.
The existing balance, block number and chain ID imports keep their names.
After changing revisions or seeing a stale sources error, update the pinned
submodule, rebuild the specification and regenerate before rebuilding your
consumer.

When generating from a subset of the specification, Zig keeps `specs.eth`,
`specs.debug` and `specs.engine` available. Namespaces with no methods expose
an empty struct and have no entry in `specs.JsonRpc.JsonRpcMethod`. The full
test suite uses the pinned specification. `bun run test:pack` also compiles
[a consumer](test/zig-consumer/eth-only.zig) against a temporary specification
containing only `eth_getBalance`.

```zig
const specs = @import("specs");
const std = @import("std");

test "balance request" {
    const params = specs.eth.GetBalance.Params{
        .address = try specs.types.Address.fromString("0x742d35cc6634c0532925a3b844bc9e7595f0beb0"),
        .block = .{ .tag = .latest },
    };
    const json = try std.json.Stringify.valueAlloc(std.testing.allocator, params, .{});
    defer std.testing.allocator.free(json);
    try std.testing.expectEqualStrings("[\"0x742d35cc6634c0532925a3b844bc9e7595f0beb0\",\"latest\"]", json);
}
```

## Source

- **Spec**: Git submodule at `execution-apis/` (OpenRPC 1.2.4)
- **Generator**: `tools/generate.zig` (900+ lines)
- **License**: CC0-1.0 (Public Domain)

## Tested behavior

Run generation before testing method examples. The [schema tests](src/types/schema.test.ts) compare wire examples with the method schemas and check that generated method documentation omits unaudited raw OpenRPC examples. The [method tests](src/types/methods.test.ts) compare exported method names with the specification.

Run the linked tests from the repository root after the generation step above.

```sh
bun test src/types/validation.test.ts src/types/methods.test.ts src/types/schema.test.ts src/index.test.ts
```

If you change a linked test, update this page in the same change. [How Smithers checks the links](https://github.com/smithersai/action/blob/2c1ef951d3fdb397325333f7c3a26429e5a315af/docs/impact.md)
