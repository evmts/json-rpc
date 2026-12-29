# Claude/Agent Instructions

## Project Overview

The generator produces Ethereum JSON-RPC bindings for JavaScript, TypeScript, Zig and Go. Follow [Build from Source](README.md#build-from-source) to initialize the pinned `execution-apis` submodule and build `execution-apis/openrpc.json`. A Git checkout can contain older generated snapshots and omit declaration files. Regenerate before testing.

## Source and output ownership

- Change the generator in [tools/generate.zig](tools/generate.zig), the shared schema mappings in [tools/schema.zig](tools/schema.zig) and the declaration emitter in [tools/typescript.zig](tools/typescript.zig).
- [tools/outputs.zig](tools/outputs.zig) owns the output list for both generation and cleanup. It replaces `src/eth/`, `src/engine/`, `src/debug/` and the root files `JsonRpc.zig`, `JsonRpc.js`, `JsonRpc.d.ts` and `jsonrpc.go` under `src/`. Keep hand-written code outside those outputs.
- Each method gets a JSON definition, a JavaScript module, a TypeScript declaration, and Zig and Go bindings. For example, `src/eth/getBalance/eth_getBalance.d.ts` defines the positional parameters and result for `eth_getBalance`.
- Maintain the primitive types in `src/types/`, the Zig exports in `src/types.zig` and `src/root.zig`, the package entry points `src/index.js` and `src/index.d.ts`, and the tests directly. These files survive cleanup.

See the [generator guide](tools/README.md) for output examples and recovery after an interrupted generation.

## Zig 0.17.1

The generator and cleaner receive `std.process.Init` in `main`. Use
`init.gpa` for allocations and pass `init.io` to filesystem operations.
Use `std.ArrayList(T).empty` and pass the allocator to its growth methods.
Create buffered writers with `file.writer(io, &buffer)` and flush the
writer interface before closing the file. The installed toolchain's
standard library is the API reference.

Build the pinned specification with `bun run build:spec` from
`execution-apis/` before running `zig build generate`.

## Build System

### Commands

- Run `zig build clean` separately to remove only the owned outputs. Normal regeneration already replaces them.
- `zig build generate` - Generate all method files from OpenRPC spec
- `zig build test` runs the module, generator, declaration emitter and Bun tests.
- `bun run typecheck` checks the declarations. Run `bun run test:wire` and `bun run test:pack` for interoperability and consumer coverage.

### Build Configuration

The `build.zig` defines a "specs" module that external projects can import:

```zig
const mod = b.addModule("specs", .{
    .root_source_file = b.path("src/root.zig"),
    .target = target,
});
```

## Coding Standards & Best Practices

### TypeScript Patterns

**1. Object-as-const Pattern (NOT TypeScript enums)**:

```typescript
// ✅ CORRECT: Use object-as-const
export const BlockTag = {
  earliest: 'earliest',
  finalized: 'finalized',
  safe: 'safe',
  latest: 'latest',
  pending: 'pending',
} as const

export type BlockTag = (typeof BlockTag)[keyof typeof BlockTag]

// ❌ NEVER: Don't use TypeScript enums
enum BlockTag { earliest = 'earliest' }  // DON'T DO THIS
```

**Why object-as-const?**
- **Tree-shakability**: Only used values are bundled
- **Type safety**: No value duplications
- **Flexibility**: Can add helper functions easily
- **Import simplicity**: Better module compatibility

**2. Brand Types for Nominal Typing**:

```typescript
export type Address = Hex & { readonly __brand: 'Address' }
export type Hash = Hex & { readonly __brand: 'Hash' }
export type Quantity = Hex & { readonly __brand: 'Quantity' }
```

This creates compile-time type distinction without runtime overhead.

**3. Method types**

Use the generated `JsonRpcParams<M>` and `JsonRpcResult<M>` mappings. The [declaration tests](src/declarations.test-d.ts) exercise the public types, including invalid argument lists.

### Zig Patterns

**1. Struct Definition Pattern**:

```zig
pub const Address = @This();  // Name the struct type

/// Raw 20-byte address
bytes: [20]u8,

/// JSON serialization (required by std.json)
pub fn jsonStringify(self: Address, jws: anytype) !void { ... }
pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Address { ... }
```

**2. Union Types for Schema Polymorphism**:

```zig
pub const BlockSpec = union(enum) {
    number: Quantity,
    tag: BlockTag,
    hash: Hash,

    pub fn jsonStringify(self: BlockSpec, jws: anytype) !void {
        switch (self) {
            .number => |qty| try qty.jsonStringify(jws),
            .tag => |t| try t.jsonStringify(jws),
            .hash => |h| try h.jsonStringify(jws),
        }
    }
};
```

**3. JSON-RPC Parameter Serialization**:

```zig
pub const Params = struct {
    address: types.Address,
    block: types.BlockSpec,

    // JSON-RPC uses positional arrays
    pub fn jsonStringify(self: Params, jws: anytype) !void {
        try jws.beginArray();
        try jws.write(self.address);
        try jws.write(self.block);
        try jws.endArray();
    }
};
```

### Core Type System

Match the [primitive declarations](src/types/index.d.ts) and [validation tests](src/types/validation.test.ts). Addresses allow mixed-case hex digits. Hashes use 32 bytes of lowercase hex. Quantities use minimal lowercase hex with zero written as `0x0`. Zig quantities fit in a u256. General JavaScript and Go quantities have no digit cap. Use the bounded types for schemas with explicit widths.

### Error Handling

- **Zig**: Use `!` return types, propagate with `try`
- **TypeScript**: Runtime validation with throw on invalid input
- **Validation**: Check the wire fixtures for the target language. TypeScript declarations alone do not validate input at runtime.

### Module Organization

Import methods and types from the public package entry point. The [package manifest](package.json) defines the available exports. Generated namespace modules feed the root exports.

## Development Workflow

### Adding New Methods

1. For a specification update, update the submodule pin and rebuild the specification in `execution-apis/`. Treat the built JSON as an input artifact.
2. Check the schema mappings and add a wire fixture. New namespaces also require an ownership update in `tools/outputs.zig`.
3. Run `zig build generate`, then the checks above. Inspect `src/{namespace}/{method}/` to confirm the generated signatures and wire format.

### Modifying Core Types

1. Edit files in `src/types/` (hand-written, never auto-generated)
2. Run `zig build generate` to regenerate methods using updated types
3. All method files automatically use updated type definitions

### Integration

- **Zig projects**: Add dependency via `build.zig.zon`, import "specs" module
- **TypeScript projects**: Import generated modules, use type-only imports where possible
- **Never commit**: Generated files should not be committed to version control

## Type generation and quality checks

`tools/schema.zig` classifies patterns, enums and supported unions and determines the required positional prefix. The declaration emitter expands object properties and falls back to `unknown` for unsupported schemas. Zig and Go can retain raw JSON for complex values. Check nested properties separately when the outer wire shape alone is insufficient.

Keep generated output deterministic. Test method names, argument order, required and optional parameters and invalid inputs against the built specification. Audit examples with [the schema tests](src/types/schema.test.ts) before using them as fixtures.

Use the allocator supplied by the runtime and release allocations with `defer` or `errdefer`. Keep the source JSON storage alive while decoded Zig values borrow from it.
