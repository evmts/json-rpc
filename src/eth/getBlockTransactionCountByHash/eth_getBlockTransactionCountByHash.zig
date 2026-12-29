const std = @import("std");
const types = @import("../../types.zig");

/// Returns the number of transactions in a block from a block matching the given block hash.
///
/// Implements the `eth_getBlockTransactionCountByHash` JSON-RPC method.
pub const EthGetBlockTransactionCountByHash = @This();

/// The JSON-RPC method name
pub const method = "eth_getBlockTransactionCountByHash";

/// Parameters for `eth_getBlockTransactionCountByHash`
pub const Params = struct {
    /// 32 byte hex value
    block_hash: ?types.Hash = null,

    pub fn jsonStringify(self: Params, jws: *std.json.Stringify) !void {
        try jws.beginArray();
        if (self.block_hash) |value| try jws.write(value);
        try jws.endArray();
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Params {
        if (source != .array) return error.UnexpectedToken;
        if (source.array.items.len > 1) return error.UnexpectedToken;

        return Params{
            .block_hash = if (source.array.items.len > 0) try std.json.innerParseFromValue(types.Hash, allocator, source.array.items[0], options) else null,
        };
    }
};

/// Result for `eth_getBlockTransactionCountByHash`
pub const Result = struct {
    value: ?types.Quantity,

    pub fn jsonStringify(self: Result, jws: *std.json.Stringify) !void {
        try jws.write(self.value);
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Result {
        return Result{
            .value = try std.json.innerParseFromValue(?types.Quantity, allocator, source, options),
        };
    }
};
