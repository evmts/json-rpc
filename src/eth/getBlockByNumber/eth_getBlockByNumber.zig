const std = @import("std");
const types = @import("../../types.zig");

/// Returns information about a block by number.
///
/// Implements the `eth_getBlockByNumber` JSON-RPC method.
pub const EthGetBlockByNumber = @This();

/// The JSON-RPC method name
pub const method = "eth_getBlockByNumber";

/// Parameters for `eth_getBlockByNumber`
pub const Params = struct {
    /// Block number or tag
    block: types.BlockNumberOrTag,
    /// hydrated
    hydrated_transactions: bool,

    pub fn jsonStringify(self: Params, jws: *std.json.Stringify) !void {
        try jws.beginArray();
        try jws.write(self.block);
        try jws.write(self.hydrated_transactions);
        try jws.endArray();
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Params {
        if (source != .array) return error.UnexpectedToken;
        if (source.array.items.len != 2) return error.UnexpectedToken;

        return Params{
            .block = try std.json.innerParseFromValue(types.BlockNumberOrTag, allocator, source.array.items[0], options),
            .hydrated_transactions = try std.json.innerParseFromValue(bool, allocator, source.array.items[1], options),
        };
    }
};

/// Result for `eth_getBlockByNumber`
pub const Result = struct {
    value: ?types.Object,

    pub fn jsonStringify(self: Result, jws: *std.json.Stringify) !void {
        try jws.write(self.value);
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Result {
        return Result{
            .value = try std.json.innerParseFromValue(?types.Object, allocator, source, options),
        };
    }
};
