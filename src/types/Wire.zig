//! Wire formats for data, constrained quantities and structured JSON.
//! Slices and object fields borrow the source std.json.Value.
const std = @import("std");
const Quantity = @import("Quantity.zig");
const BlockTag = @import("BlockTag.zig").BlockTag;

pub fn HexData(comptime min: usize, comptime max: ?usize) type {
    return struct {
        const Self = @This();
        hex: []const u8,

        pub fn fromString(s: []const u8) !Self {
            if (!std.mem.startsWith(u8, s, "0x")) return error.MissingHexPrefix;
            const digits = s[2..];
            if (digits.len < min or (max != null and digits.len > max.?)) return error.InvalidDataLength;
            for (digits) |c| switch (c) {
                '0'...'9', 'a'...'f' => {},
                else => return error.InvalidHexCharacter,
            };
            return .{ .hex = s };
        }

        pub fn jsonStringify(self: Self, jws: *std.json.Stringify) !void {
            _ = fromString(self.hex) catch return error.WriteFailed;
            try jws.write(self.hex);
        }

        pub fn jsonParseFromValue(_: std.mem.Allocator, source: std.json.Value, _: std.json.ParseOptions) !Self {
            if (source != .string) return error.UnexpectedToken;
            return fromString(source.string) catch error.UnexpectedToken;
        }
    };
}

pub const Uint64 = struct {
    value: u64,

    pub fn fromString(s: []const u8) !Uint64 {
        const q = try Quantity.fromString(s);
        if (q.value > std.math.maxInt(u64)) return error.QuantityOverflow;
        return .{ .value = @intCast(q.value) };
    }

    pub fn jsonStringify(self: Uint64, jws: *std.json.Stringify) !void {
        try jws.write(Quantity{ .value = self.value });
    }

    pub fn jsonParseFromValue(_: std.mem.Allocator, source: std.json.Value, _: std.json.ParseOptions) !Uint64 {
        if (source != .string) return error.UnexpectedToken;
        return fromString(source.string) catch error.UnexpectedToken;
    }
};

pub const BlockNumberOrTag = union(enum) {
    number: Quantity,
    tag: BlockTag,

    pub fn jsonStringify(self: BlockNumberOrTag, jws: *std.json.Stringify) !void {
        switch (self) {
            .number => |q| try jws.write(q),
            .tag => |tag| try jws.write(tag),
        }
    }

    pub fn jsonParseFromValue(_: std.mem.Allocator, source: std.json.Value, _: std.json.ParseOptions) !BlockNumberOrTag {
        if (source != .string) return error.UnexpectedToken;
        if (BlockTag.fromString(source.string)) |tag| {
            return .{ .tag = tag };
        } else |_| {}
        return .{ .number = Quantity.fromString(source.string) catch return error.UnexpectedToken };
    }
};

/// Preserve arbitrary object properties, including nested arrays and nulls.
pub const Object = struct {
    fields: std.json.ObjectMap,

    pub fn jsonStringify(self: Object, jws: *std.json.Stringify) !void {
        try jws.write(std.json.Value{ .object = self.fields });
    }

    pub fn jsonParseFromValue(_: std.mem.Allocator, source: std.json.Value, _: std.json.ParseOptions) !Object {
        if (source != .object) return error.UnexpectedToken;
        return .{ .fields = source.object };
    }
};

/// Use a wrapper to preserve the original JSON value without asking
/// innerParseFromValue to decode std.json.Value as a tagged union.
pub const Json = struct {
    raw: std.json.Value,

    pub fn jsonStringify(self: Json, jws: *std.json.Stringify) !void {
        try jws.write(self.raw);
    }

    pub fn jsonParseFromValue(_: std.mem.Allocator, source: std.json.Value, _: std.json.ParseOptions) !Json {
        return .{ .raw = source };
    }
};

pub const ObjectOrBool = union(enum) {
    object: Object,
    boolean: bool,

    pub fn jsonStringify(self: ObjectOrBool, jws: *std.json.Stringify) !void {
        switch (self) {
            .object => |value| try jws.write(value),
            .boolean => |value| try jws.write(value),
        }
    }

    pub fn jsonParseFromValue(_: std.mem.Allocator, source: std.json.Value, _: std.json.ParseOptions) !ObjectOrBool {
        return switch (source) {
            .object => |fields| .{ .object = .{ .fields = fields } },
            .bool => |value| .{ .boolean = value },
            else => error.UnexpectedToken,
        };
    }
};
