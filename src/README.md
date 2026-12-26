# Generated Source Code

This directory contains **auto-generated** type definitions for all Ethereum JSON-RPC methods. The code is generated from the OpenRPC specification at `execution-apis/openrpc.json` by the `tools/generate.zig` program.

The three method namespaces and root combinators are generated. Edit the emitter for changes to those files. The public entry points, tests and core types are hand-written.

## Folder Structure

```
src/
├── types/                     # Hand-written core types (NEVER auto-generated)
│   ├── Address.{zig,js,go}      # 20-byte addresses (^0x[0-9a-fA-F]{40}$)
│   ├── Hash.{zig,js,go}         # 32-byte hashes (^0x[0-9a-f]{64}$)
│   ├── Quantity.{zig,js,go}     # u256 values (^0x(0|[1-9a-f][0-9a-f]*)$)
│   ├── BlockTag.{zig,js,go}     # earliest|finalized|safe|latest|pending
│   ├── BlockSpec.{zig,js,go}    # Union: Quantity | BlockTag | Hash
│   └── Hex.js                # Base hex string type (TypeScript only)
│
├── eth/                       # Ethereum namespace (40 methods) [GENERATED]
│   ├── getBalance/
│   │   ├── eth_getBalance.json    # Stripped OpenRPC spec for this method
│   │   ├── eth_getBalance.zig     # Zig Params/Result structs
│   │   ├── eth_getBalance.js      # Method name
│   │   ├── eth_getBalance.go      # Go Params/Result structs
│   │   └── eth_getBalance.d.ts    # TypeScript declarations
│   ├── call/
│   ├── sendTransaction/
│   ├── ... (37 more methods)
│   ├── methods.zig           # Zig namespace aggregator
│   └── methods.d.ts            # TypeScript namespace aggregator
│
├── debug/                     # Debug namespace (5 methods) [GENERATED]
│   ├── getBadBlocks/
│   ├── getRawBlock/
│   ├── ... (3 more methods)
│   ├── methods.zig
│   └── methods.d.ts
│
├── engine/                    # Engine API namespace (20 methods) [GENERATED]
│   ├── newPayloadV1/
│   ├── forkchoiceUpdatedV1/
│   ├── ... (18 more methods)
│   ├── methods.zig
│   └── methods.d.ts
│
├── types.zig                  # Re-exports all core types (Zig)
├── index.d.ts                   # Re-exports all types (TypeScript)
├── JsonRpc.zig                # Root union type combining all namespaces
└── JsonRpc.d.ts                 # Generic JSON-RPC 2.0 helpers
```

## What Gets Generated

Each method directory contains the original OpenRPC method JSON, a JavaScript module exporting the method name, a declaration file with a positional `Params` tuple and `Result` alias, and Zig and Go structs with positional codecs. The namespace aggregators and root combinators link the methods together. Run `zig build generate` after building the pinned specification.

The raw specifications include upstream examples that can conflict with their schemas. Use the checked fixtures in `src/types/schema.test.ts` for sample wire data.

## Usage Examples

### TypeScript

```typescript
import { eth_getBalance, types } from '@tevm/json-rpc'

const params: eth_getBalance.Params = [
  types.Address('0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb0'),
  'latest',
]
const result: eth_getBalance.Result = types.Quantity('0x1a')
console.log(eth_getBalance.method, params, result)
```

### Zig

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
