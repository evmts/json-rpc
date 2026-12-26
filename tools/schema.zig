//! Shared rules for the positional wire format. Input structure is checked
//! before emission. Unknown shapes are carried as JSON, never as quantities.
const std = @import("std");
const Value = std.json.Value;
const Writer = std.Io.Writer;

pub fn minArity(params: []const Value) usize {
    var end = params.len;
    while (end > 0) : (end -= 1) {
        if (params[end - 1] != .object) break;
        const required = params[end - 1].object.get("required") orelse continue;
        if (required == .bool and required.bool) break;
    }
    return end;
}

const Kind = enum {
    Address, Hash, Quantity, Uint64, Uint256, Data, Data32, PayloadId, Signature,
    BlockTag, BlockSpec, BlockNumberOrTag, Object, ObjectOrBool, Json,
    boolean, string, number, array, array_union, nullable, none,
};

pub fn stringKind(pattern: []const u8) Kind {
    const patterns = .{
        .{ "^0x[0-9a-fA-F]{40}$", Kind.Address },
        .{ "^0x[0-9a-f]{64}$", Kind.Hash },
        .{ "^0x(0|[1-9a-f][0-9a-f]*)$", Kind.Quantity },
        .{ "^0x(0|[1-9a-f][0-9a-f]{0,15})$", Kind.Uint64 },
        .{ "^0x(0|[1-9a-f][0-9a-f]{0,63})$", Kind.Uint256 },
        .{ "^0x[0-9a-f]*$", Kind.Data },
        .{ "^0x[0-9a-f]{0,64}$", Kind.Data32 },
        .{ "^0x[0-9a-f]{16}$", Kind.PayloadId },
        .{ "^0x[0-9a-f]{130}$", Kind.Signature },
    };
    inline for (patterns) |entry| {
        if (std.mem.eql(u8, pattern, entry[0])) return entry[1];
    }
    return .string;
}

pub fn isBlockTagEnum(values: []const Value) bool {
    const tags = [_][]const u8{ "earliest", "finalized", "safe", "latest", "pending" };
    if (values.len != tags.len) return false;
    for (tags) |tag| {
        for (values) |value| {
            if (value == .string and std.mem.eql(u8, value.string, tag)) break;
        } else return false;
    }
    return true;
}

fn alternatives(schema: Value) ?[]const Value {
    const union_value = schema.object.get("oneOf") orelse schema.object.get("anyOf") orelse return null;
    if (union_value != .array or union_value.array.items.len == 0) return null;
    return union_value.array.items;
}

fn classify(schema: Value) Kind {
    if (schema != .object) return .Json;
    if (alternatives(schema)) |members| {
        var tags = false;
        var quantity = false;
        var hash = false;
        var has_object = false;
        var has_boolean = false;
        var objects = true;
        var arrays = true;
        for (members) |member| {
            const kind = classify(member);
            if (kind == .none and members.len == 2) return .nullable;
            tags = tags or kind == .BlockTag;
            quantity = quantity or kind == .Quantity;
            hash = hash or kind == .Hash;
            has_object = has_object or kind == .Object;
            has_boolean = has_boolean or kind == .boolean;
            objects = objects and kind == .Object;
            arrays = arrays and kind == .array;
        }
        if (tags and quantity and hash and members.len == 3) return .BlockSpec;
        if (tags and quantity and members.len == 2) return .BlockNumberOrTag;
        if (has_object and has_boolean and members.len == 2) return .ObjectOrBool;
        if (objects) return .Object;
        if (arrays) return .array_union;
        return .Json;
    }
    if (schema.object.get("enum")) |values| {
        if (values == .array and isBlockTagEnum(values.array.items)) return .BlockTag;
    }
    if (schema.object.get("type")) |kind| {
        if (kind != .string) return .Json;
        const name = kind.string;
        if (std.mem.eql(u8, name, "string")) {
            const pattern = schema.object.get("pattern") orelse return .string;
            return if (pattern == .string) stringKind(pattern.string) else .string;
        }
        if (std.mem.eql(u8, name, "array")) return .array;
        if (std.mem.eql(u8, name, "boolean")) return .boolean;
        if (std.mem.eql(u8, name, "number")) return .number;
        if (std.mem.eql(u8, name, "object")) return .Object;
        if (std.mem.eql(u8, name, "null")) return .none;
    }
    if (schema.object.contains("properties")) return .Object;
    return .Json;
}

pub fn isBlockSpec(schema: Value) bool {
    return classify(schema) == .BlockSpec;
}

pub fn nullable(schema: Value) bool {
    if (schema != .object) return true;
    return switch (classify(schema)) {
        .nullable, .none => true,
        .Json => if (alternatives(schema)) |members| blk: {
            for (members) |member| if (nullable(member)) break :blk true;
            break :blk false;
        } else true,
        else => false,
    };
}

pub const Language = enum { zig, go };

pub fn writeType(w: *Writer, schema: Value, lang: Language) Writer.Error!void {
    const kind = classify(schema);
    switch (kind) {
        .nullable => {
            const members = alternatives(schema).?;
            try w.writeAll(if (lang == .zig) "?" else "*");
            try writeType(w, if (classify(members[0]) == .none) members[1] else members[0], lang);
        },
        .array, .array_union => {
            try w.writeAll(if (lang == .zig) "[]const " else "[]");
            try writeType(w, schema.object.get("items") orelse .null, lang);
        },
        .string => try w.writeAll(if (lang == .zig) "[]const u8" else "string"),
        .number => try w.writeAll(if (lang == .zig) "f64" else "float64"),
        .boolean => try w.writeAll("bool"),
        .none => try w.writeAll("types.Json"),
        else => try w.print("types.{s}", .{@tagName(kind)}),
    }
}

test "recursive wire types and explicit fallback" {
    const cases = [_]struct { input: []const u8, zig: []const u8, go: []const u8 }{
        .{ .input = "{\"oneOf\":[{\"type\":\"array\",\"items\":{\"type\":\"boolean\"}},{\"type\":\"null\"}]}", .zig = "?[]const bool", .go = "*[]bool" },
        .{ .input = "{\"anyOf\":[{\"type\":\"boolean\"},{\"type\":\"object\"}]}", .zig = "types.ObjectOrBool", .go = "types.ObjectOrBool" },
        .{ .input = "{\"properties\":{}}", .zig = "types.Object", .go = "types.Object" },
        .{ .input = "{\"type\":\"string\",\"pattern\":\"^0x[0-9a-f]{16}$\"}", .zig = "types.PayloadId", .go = "types.PayloadId" },
        .{ .input = "{}", .zig = "types.Json", .go = "types.Json" },
    };
    for (cases) |case| {
        const parsed = try std.json.parseFromSlice(Value, std.testing.allocator, case.input, .{});
        defer parsed.deinit();
        for ([_]Language{ .zig, .go }) |lang| {
            var out: Writer.Allocating = .init(std.testing.allocator);
            defer out.deinit();
            try writeType(&out.writer, parsed.value, lang);
            try std.testing.expectEqualStrings(if (lang == .zig) case.zig else case.go, out.written());
        }
    }
}
