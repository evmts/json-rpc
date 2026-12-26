//! TypeScript declaration emitter.
//!
//! Translates the JSON Schemas embedded in the OpenRPC specification into
//! TypeScript types. A schema this emitter does not understand becomes
//! `unknown`, never a more specific type that would be wrong.

const std = @import("std");
const Value = std.json.Value;
const Writer = std.Io.Writer;

pub const Error = Writer.Error || error{ InvalidMethod, InvalidParameter };

const wire = @import("schema.zig");

/// Write the declaration file for a single method.
pub fn writeMethod(writer: *Writer, method: Value) Error!void {
    if (method != .object) return error.InvalidMethod;
    const name = stringField(method, "name") orelse return error.InvalidMethod;

    try writer.writeAll("import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'\n\n");
    try writer.writeAll("/** The JSON-RPC method name */\n");
    try writer.print("export declare const method: '{s}'\n\n", .{name});

    try writer.writeAll("/**\n * ");
    if (stringField(method, "summary")) |summary| {
        try writeCommentText(writer, summary);
        try writer.writeAll("\n *\n * ");
    }
    try writer.print("Positional parameters for `{s}`\n */\n", .{name});
    try writer.writeAll("export type Params = ");
    try writeParams(writer, method.object.get("params"));

    try writer.print("\n\n/** Result for `{s}` */\nexport type Result = ", .{name});
    const result = method.object.get("result");
    if (result != null and result.? == .object) {
        try writeType(writer, result.?.object.get("schema") orelse .null, 0);
    } else {
        try writer.writeAll("unknown");
    }
    try writer.writeAll("\n");
}

/// Write the params as a labeled tuple, because JSON-RPC params are positional.
fn writeParams(writer: *Writer, params: ?Value) Error!void {
    const items = if (params != null and params.? == .array) params.?.array.items else &.{};
    if (items.len == 0) return writer.writeAll("[]");

    // A tuple element may only be optional when every later element is too.
    const first_optional = wire.minArity(items);

    try writer.writeAll("[\n");
    for (items, 0..) |param, i| {
        if (param != .object) return error.InvalidParameter;
        const name = stringField(param, "name") orelse return error.InvalidParameter;
        try writeIndent(writer, 1);
        try writeLabel(writer, name);
        try writer.writeAll(if (i >= first_optional) "?: " else ": ");
        try writeType(writer, param.object.get("schema") orelse .null, 1);
        try writer.writeAll(",\n");
    }
    try writer.writeAll("]");
}

/// Write the TypeScript type for a JSON Schema.
pub fn writeType(writer: *Writer, schema: Value, depth: usize) Error!void {
    if (schema != .object) return writer.writeAll("unknown");
    const object = schema.object;

    if (object.get("const")) |constant| return writeLiteral(writer, constant);
    if (object.get("enum")) |values| {
        if (values == .array) return writeEnum(writer, values.array.items);
    }

    // Combinators constrain the sibling keywords, so they are intersected with them.
    var wrote_any = false;
    if (hasBaseType(schema)) {
        const combined = hasCombinator(schema);
        const parenthesize = combined and isUnion(schema);
        if (parenthesize) try writer.writeAll("(");
        try writeBaseType(writer, schema, depth);
        if (parenthesize) try writer.writeAll(")");
        wrote_any = true;
    }
    for ([_][]const u8{ "oneOf", "anyOf" }) |keyword| {
        const members = arrayField(schema, keyword) orelse continue;
        if (wrote_any) try writer.writeAll(" & ");
        try writer.writeAll("(");
        for (members, 0..) |member, i| {
            if (i > 0) try writer.writeAll(" | ");
            try writeType(writer, member, depth);
        }
        try writer.writeAll(")");
        wrote_any = true;
    }
    if (arrayField(schema, "allOf")) |members| {
        for (members) |member| {
            if (wrote_any) try writer.writeAll(" & ");
            try writer.writeAll("(");
            try writeType(writer, member, depth);
            try writer.writeAll(")");
            wrote_any = true;
        }
    }
    if (!wrote_any) try writer.writeAll("unknown");
}

fn hasBaseType(schema: Value) bool {
    return schema.object.contains("type") or schema.object.contains("properties");
}

fn hasCombinator(schema: Value) bool {
    for ([_][]const u8{ "oneOf", "anyOf", "allOf" }) |keyword| {
        if (arrayField(schema, keyword) != null) return true;
    }
    return false;
}

fn isUnion(schema: Value) bool {
    const kind = schema.object.get("type") orelse return false;
    return kind == .array and kind.array.items.len > 1;
}

fn writeBaseType(writer: *Writer, schema: Value, depth: usize) Error!void {
    const kind = schema.object.get("type") orelse return writeObject(writer, schema, depth);
    switch (kind) {
        .string => |name| try writeNamedType(writer, schema, name, depth),
        .array => |names| {
            if (names.items.len == 0) return writer.writeAll("unknown");
            for (names.items, 0..) |name, i| {
                if (i > 0) try writer.writeAll(" | ");
                if (name == .string) {
                    try writeNamedType(writer, schema, name.string, depth);
                } else {
                    try writer.writeAll("unknown");
                }
            }
        },
        else => try writer.writeAll("unknown"),
    }
}

fn writeNamedType(writer: *Writer, schema: Value, name: []const u8, depth: usize) Error!void {
    if (std.mem.eql(u8, name, "string")) return writeString(writer, stringField(schema, "pattern"));
    if (std.mem.eql(u8, name, "object")) return writeObject(writer, schema, depth);
    if (std.mem.eql(u8, name, "array")) {
        try writer.writeAll("Array<");
        try writeType(writer, schema.object.get("items") orelse .null, depth);
        return writer.writeAll(">");
    }
    if (std.mem.eql(u8, name, "boolean") or std.mem.eql(u8, name, "null")) return writer.writeAll(name);
    if (std.mem.eql(u8, name, "number") or std.mem.eql(u8, name, "integer")) return writer.writeAll("number");
    try writer.writeAll("unknown");
}

fn writeString(writer: *Writer, maybe_pattern: ?[]const u8) Error!void {
    const pattern = maybe_pattern orelse return writer.writeAll("string");
    const kind = wire.stringKind(pattern);
    switch (kind) {
        .Address, .Hash, .Quantity, .Uint64, .Uint256 => return writer.writeAll(@tagName(kind)),
        else => {},
    }
    if (hexLiteral(pattern)) |literal| return writer.print("'{s}'", .{literal});
    try writer.writeAll(if (std.mem.startsWith(u8, pattern, "^0x")) "Hex" else "string");
}

/// Returns the only string `pattern` can match, such as `0x2` for `^0x2$`.
/// The specification uses these patterns to discriminate transaction types.
fn hexLiteral(pattern: []const u8) ?[]const u8 {
    if (pattern.len < "^0x0$".len) return null;
    if (!std.mem.startsWith(u8, pattern, "^0x") or !std.mem.endsWith(u8, pattern, "$")) return null;
    const literal = pattern[1 .. pattern.len - 1];
    for (literal[2..]) |c| {
        if (!std.ascii.isHex(c)) return null;
    }
    return literal;
}

fn writeObject(writer: *Writer, schema: Value, depth: usize) Error!void {
    const properties = objectField(schema, "properties");
    if (properties == null or properties.?.count() == 0) {
        return writeDictionary(writer, schema, depth);
    }

    try writer.writeAll("{\n");
    var it = properties.?.iterator();
    while (it.next()) |entry| {
        const name = entry.key_ptr.*;
        const property = entry.value_ptr.*;
        if (property == .object) {
            if (stringField(property, "title")) |title| {
                try writeIndent(writer, depth + 1);
                try writer.writeAll("/** ");
                try writeCommentText(writer, title);
                try writer.writeAll(" */\n");
            }
        }
        try writeIndent(writer, depth + 1);
        try writePropertyName(writer, name);
        try writer.writeAll(if (contains(arrayField(schema, "required"), name)) ": " else "?: ");
        try writeType(writer, property, depth + 1);
        try writer.writeAll("\n");
    }
    try writeIndent(writer, depth);
    try writer.writeAll("}");
}

/// Write an object whose keys are data, such as state overrides keyed by address.
fn writeDictionary(writer: *Writer, schema: Value, depth: usize) Error!void {
    try writer.writeAll("Record<string, ");
    const patterns = objectField(schema, "patternProperties");
    const additional = schema.object.get("additionalProperties") orelse .null;
    if (patterns != null and patterns.?.count() > 0) {
        for (patterns.?.values(), 0..) |value, i| {
            if (i > 0) try writer.writeAll(" | ");
            try writeType(writer, value, depth);
        }
    } else {
        try writeType(writer, additional, depth);
    }
    try writer.writeAll(">");
}

fn writeEnum(writer: *Writer, values: []const Value) Error!void {
    if (values.len == 0) return writer.writeAll("never");
    if (wire.isBlockTagEnum(values)) return writer.writeAll("BlockTag");
    try writer.writeAll("(");
    for (values, 0..) |value, i| {
        if (i > 0) try writer.writeAll(" | ");
        try writeLiteral(writer, value);
    }
    try writer.writeAll(")");
}

fn writeLiteral(writer: *Writer, value: Value) Error!void {
    switch (value) {
        .null, .bool, .integer, .float, .number_string, .string => try std.json.Stringify.value(value, .{}, writer),
        .array, .object => try writer.writeAll("unknown"),
    }
}

fn writePropertyName(writer: *Writer, name: []const u8) Error!void {
    if (isIdentifier(name)) return writer.writeAll(name);
    try std.json.Stringify.value(name, .{}, writer);
}

fn isIdentifier(name: []const u8) bool {
    if (name.len == 0 or std.ascii.isDigit(name[0])) return false;
    for (name) |c| {
        if (!std.ascii.isAlphanumeric(c) and c != '_' and c != '$') return false;
    }
    return true;
}

/// Write a tuple label in camelCase: `Hydrated transactions` becomes `hydratedTransactions`.
pub fn writeLabel(writer: *Writer, name: []const u8) Error!void {
    // Tuple labels may be keywords, but prefix reserved binding names for
    // consumers that generate function signatures from the labels.
    for ([_][]const u8{ "class", "const", "default", "function", "new", "return", "var", "let", "this", "type" }) |word| {
        if (std.ascii.eqlIgnoreCase(name, word)) try writer.writeByte('_');
    }
    var wrote_any = false;
    var at_boundary = false;
    for (name) |c| {
        if (!std.ascii.isAlphanumeric(c)) {
            at_boundary = true;
            continue;
        }
        if (!wrote_any) {
            if (std.ascii.isDigit(c)) try writer.writeByte('_');
            try writer.writeByte(std.ascii.toLower(c));
        } else {
            try writer.writeByte(if (at_boundary) std.ascii.toUpper(c) else c);
        }
        wrote_any = true;
        at_boundary = false;
    }
    if (!wrote_any) try writer.writeAll("param");
}

/// Write text on one line, without letting it close the surrounding comment.
pub fn writeCommentText(writer: *Writer, text: []const u8) Error!void {
    var previous: u8 = 0;
    for (text) |c| {
        if (previous == '*' and c == '/') try writer.writeByte('\\');
        try writer.writeByte(if (c == '\n' or c == '\r') ' ' else c);
        previous = c;
    }
}

fn writeIndent(writer: *Writer, depth: usize) Error!void {
    for (0..depth) |_| try writer.writeAll("  ");
}

fn stringField(value: Value, name: []const u8) ?[]const u8 {
    const field = value.object.get(name) orelse return null;
    return if (field == .string) field.string else null;
}

fn arrayField(value: Value, name: []const u8) ?[]const Value {
    const field = value.object.get(name) orelse return null;
    return if (field == .array and field.array.items.len > 0) field.array.items else null;
}

fn objectField(value: Value, name: []const u8) ?std.json.ObjectMap {
    const field = value.object.get(name) orelse return null;
    return if (field == .object) field.object else null;
}

fn contains(values: ?[]const Value, needle: []const u8) bool {
    for (values orelse return false) |value| {
        if (value == .string and std.mem.eql(u8, value.string, needle)) return true;
    }
    return false;
}

fn expectType(expected: []const u8, schema_json: []const u8) !void {
    const parsed = try std.json.parseFromSlice(Value, std.testing.allocator, schema_json, .{});
    defer parsed.deinit();
    var out: Writer.Allocating = .init(std.testing.allocator);
    defer out.deinit();
    try writeType(&out.writer, parsed.value, 0);
    try std.testing.expectEqualStrings(expected, out.written());
}

fn expectParams(expected: []const u8, params_json: []const u8) !void {
    const parsed = try std.json.parseFromSlice(Value, std.testing.allocator, params_json, .{});
    defer parsed.deinit();
    var out: Writer.Allocating = .init(std.testing.allocator);
    defer out.deinit();
    try writeParams(&out.writer, parsed.value);
    try std.testing.expectEqualStrings(expected, out.written());
}

test "string patterns map to the narrowest known type" {
    try expectType("Address", "{\"type\":\"string\",\"pattern\":\"^0x[0-9a-fA-F]{40}$\"}");
    try expectType("Hash", "{\"type\":\"string\",\"pattern\":\"^0x[0-9a-f]{64}$\"}");
    try expectType("Quantity", "{\"type\":\"string\",\"pattern\":\"^0x(0|[1-9a-f][0-9a-f]*)$\"}");
    try expectType("Uint64", "{\"type\":\"string\",\"pattern\":\"^0x(0|[1-9a-f][0-9a-f]{0,15})$\"}");
    try expectType("Uint256", "{\"type\":\"string\",\"pattern\":\"^0x(0|[1-9a-f][0-9a-f]{0,63})$\"}");
    try expectType("'0x2'", "{\"type\":\"string\",\"pattern\":\"^0x2$\"}");
    // Same digit counts as Address and Hash in a range: arbitrary bytes, not a hash.
    try expectType("Hex", "{\"type\":\"string\",\"pattern\":\"^0x[0-9a-f]{0,64}$\"}");
    try expectType("string", "{\"type\":\"string\",\"pattern\":\"^execution reverted.*\"}");
    try expectType("string", "{\"type\":\"string\"}");
}

test "enums, constants and nullable types" {
    try expectType("BlockTag", "{\"enum\":[\"latest\",\"earliest\",\"safe\",\"finalized\",\"pending\"]}");
    try expectType("(\"VALID\" | \"INVALID\")", "{\"type\":\"string\",\"enum\":[\"VALID\",\"INVALID\"]}");
    try expectType("-32000", "{\"const\":-32000}");
    try expectType("Array<boolean> | null", "{\"type\":[\"array\",\"null\"],\"items\":{\"type\":\"boolean\"}}");
}

test "objects keep required and optional properties" {
    try expectType(
        \\{
        \\  /** closes *\/ early */
        \\  id: number
        \\  "not-an-identifier"?: string
        \\}
    ,
        \\{"type":"object","required":["id"],"properties":{
        \\"id":{"title":"closes */ early","type":"integer"},"not-an-identifier":{"type":"string"}}}
    );
    try expectType("Record<string, boolean>",
        \\{"type":"object","additionalProperties":false,"patternProperties":{"^0x":{"type":"boolean"}}}
    );
}

test "combinators are unioned and intersected with sibling properties" {
    try expectType("(null | boolean)", "{\"oneOf\":[{\"type\":\"null\"},{\"type\":\"boolean\"}]}");
    try expectType("{\n  a: boolean\n} & (null | number)",
        \\{"properties":{"a":{"type":"boolean"}},"required":["a"],"oneOf":[{"type":"null"},{"type":"number"}]}
    );
}

test "unsupported schemas are unknown" {
    try expectType("unknown", "{}");
    try expectType("unknown", "true");
    try expectType("unknown", "{\"$ref\":\"#/components/schemas/X\"}");
    try expectType("Array<unknown>", "{\"type\":\"array\"}");
}

test "params are labeled tuples and only trailing params are optional" {
    try expectParams("[]", "[]");
    try expectParams("[\n  hydratedTransactions: boolean,\n  _2ndParam?: number,\n]",
        \\[{"name":"Hydrated transactions","required":true,"schema":{"type":"boolean"}},
        \\{"name":"2nd param","schema":{"type":"number"}}]
    );
    try expectParams("[\n  a: boolean,\n  b: number,\n]",
        \\[{"name":"a","required":false,"schema":{"type":"boolean"}},
        \\{"name":"b","required":true,"schema":{"type":"number"}}]
    );
}

test "tuple labels handle punctuation, digits and reserved names" {
    try expectParams("[\n  param?: boolean,\n  _2ndParam?: number,\n  _return?: string,\n]",
        \\[{"name":"---","schema":{"type":"boolean"}},
        \\{"name":"2nd param","schema":{"type":"number"}},
        \\{"name":"return","schema":{"type":"string"}}]
    );
}
