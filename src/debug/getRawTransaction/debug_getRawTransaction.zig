const std = @import("std");
const types = @import("../../types.zig");

/// Returns an array of EIP-2718 binary-encoded transactions.
///
/// Implements the `debug_getRawTransaction` JSON-RPC method.
pub const DebugGetRawTransaction = @This();

/// The JSON-RPC method name
pub const method = "debug_getRawTransaction";

/// Parameters for `debug_getRawTransaction`
pub const Params = struct {
    /// 32 byte hex value
    transaction_hash: types.Hash,

    pub fn jsonStringify(self: Params, jws: *std.json.Stringify) !void {
        try jws.beginArray();
        try jws.write(self.transaction_hash);
        try jws.endArray();
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Params {
        if (source != .array) return error.UnexpectedToken;
        if (source.array.items.len != 1) return error.UnexpectedToken;

        return Params{
            .transaction_hash = try std.json.innerParseFromValue(types.Hash, allocator, source.array.items[0], options),
        };
    }
};

/// Result for `debug_getRawTransaction`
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
