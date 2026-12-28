# Code Generation Tools

This directory contains the Zig programs that generate type-safe Ethereum JSON-RPC method definitions from the official OpenRPC specification.

## Overview

The code generation process transforms the [Ethereum Execution API OpenRPC specification](../execution-apis/openrpc.json) into type-safe TypeScript interfaces and Zig structs. This ensures that all 65+ JSON-RPC methods have consistent, validated type definitions across both languages.

## Architecture

```
execution-apis/openrpc.json (15,598 lines)
            ↓
    tools/generate.zig (900+ lines)
            ↓
    src/
    ├── eth/      - 40 methods
    ├── debug/    - 5 methods
    └── engine/   - 20 methods
```

## Files

### `generate.zig`

The main code generator that:
1. Parses the OpenRPC specification (`execution-apis/openrpc.json`)
2. Groups methods by namespace (eth, debug, engine)
3. Generates five files per method:
   - `{method}.json` - Stripped OpenRPC definition
   - `{method}.zig` - Zig struct with Params/Result types
   - `{method}.js` - JavaScript method name
   - `{method}.d.ts` - Positional TypeScript declarations
   - `{method}.go` - Go Params/Result structs
4. Generates namespace aggregators (`methods.zig`, `methods.d.ts`)
5. Generates root combinators (`JsonRpc.zig`, `JsonRpc.d.ts`)

**Key Features:**
- Pattern-based type inference (recognizes Address, Hash, Quantity by regex)
- Enum detection for BlockTag
- Union type generation for BlockSpec (anyOf schemas)
- Inline schema expansion (no $refs)
- Cross-language JSON serialization consistency

### `clean.zig`

Shares the output list in `outputs.zig` with the generator. Any deletion failure fails the command.
- Deletes: `src/eth/`, `src/debug/`, `src/engine/`, the four generated root combinators
- Preserves: all other source entries

## Usage

```bash
# Clean generated code
zig build clean

# Generate all method files
zig build generate

# Generate and run tests in order
zig build test
```

## Generation Process

The generator checks all methods, parameters, result schemas and normalized identifiers before creating output. It stages files under `.json-rpc-stage/src`, moves previous outputs into `.json-rpc-stage/old`, and rolls back on rename errors. Interrupted operations leave their staging directory for inspection. The shared staging directory prevents overlapping writers. Invoke clean separately.

The supported namespaces are `eth`, `engine` and `debug`. Extend the ownership list in `outputs.zig` before adding a namespace. Every supported namespace gets a `methods.zig` file because `src/root.zig` imports all three. An absent namespace exposes an empty `Methods` struct. Only populated namespaces contribute to the generated method unions and registries.

`schema.zig` classifies patterns and unions and computes the required positional prefix. The TypeScript emitter expands object properties. Zig and Go retain nested JSON fields. Raw upstream examples are audited in `src/types/schema.test.ts` and excluded from generated comments.

### Generated code

#### Zig Output Example (`eth_getBalance.zig`):

```zig
pub const EthGetBalance = @This();

pub const method = "eth_getBalance";

pub const Params = struct {
    address: types.Address,
    block: types.BlockSpec,

    pub fn jsonStringify(self: Params, jws: *std.json.Stringify) !void {
        try jws.beginArray();
        try jws.write(self.address);
        try jws.write(self.block);
        try jws.endArray();
    }
};

pub const Result = struct {
    value: types.Quantity,

    pub fn jsonStringify(self: Result, jws: *std.json.Stringify) !void {
        try jws.write(self.value);
    }
};
```

#### TypeScript declaration example

```typescript
import type { Address, BlockSpec, Quantity } from '../../types/index.js'

export declare const method: 'eth_getBalance'
export type Params = [address: Address, block: BlockSpec]
export type Result = Quantity
```

## Zig 0.17.1

The tools receive `std.process.Init` from the runtime. They use `init.io`
for file operations, `init.gpa` for allocations, and buffered
`std.Io.Writer` interfaces for generated files.

## Extending the Generator

Update shared patterns and kinds in `schema.zig`, add any primitive implementations and exports in `src/types/` and `src/types.zig`, and cover the new schema with a wire fixture. Unknown types fall back to raw JSON in Zig and Go and to `unknown` in TypeScript.

## Testing

See `../src/root.zig` for comprehensive tests covering:
- Type serialization/deserialization
- Method parameter encoding
- JSON roundtrip validation
- Error handling

Run tests with:
```bash
zig build test
```

## References

- [Ethereum Execution API Specification](https://github.com/ethereum/execution-apis)
- [OpenRPC Specification](https://spec.open-rpc.org/)
- [Zig 0.17.1 Documentation](https://ziglang.org/documentation/0.17.1/)
- [JSON-RPC 2.0 Specification](https://www.jsonrpc.org/specification)
