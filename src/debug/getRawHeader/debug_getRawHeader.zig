const std = @import("std");
const types = @import("../../types.zig");

/// Returns an RLP-encoded header.
///
/// Implements the `debug_getRawHeader` JSON-RPC method.
pub const DebugGetRawHeader = @This();

/// The JSON-RPC method name
pub const method = "debug_getRawHeader";

/// Parameters for `debug_getRawHeader`
pub const Params = struct {
    /// Block number or tag
    block: types.BlockNumberOrTag,

    pub fn jsonStringify(self: Params, jws: *std.json.Stringify) !void {
        try jws.beginArray();
        try jws.write(self.block);
        try jws.endArray();
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Params {
        if (source != .array) return error.UnexpectedToken;
        if (source.array.items.len != 1) return error.UnexpectedToken;

        return Params{
            .block = try std.json.innerParseFromValue(types.BlockNumberOrTag, allocator, source.array.items[0], options),
        };
    }
};

/// Result for `debug_getRawHeader`
pub const Result = struct {
    /// hex encoded bytes
    value: types.Data,

    pub fn jsonStringify(self: Result, jws: *std.json.Stringify) !void {
        try jws.write(self.value);
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Result {
        return Result{
            .value = try std.json.innerParseFromValue(types.Data, allocator, source, options),
        };
    }
};
