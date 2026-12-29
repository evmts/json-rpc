const std = @import("std");
const types = @import("../../types.zig");

/// Generates and returns an estimate of how much gas is necessary to allow the transaction to complete.
///
/// Implements the `eth_estimateGas` JSON-RPC method.
pub const EthEstimateGas = @This();

/// The JSON-RPC method name
pub const method = "eth_estimateGas";

/// Parameters for `eth_estimateGas`
pub const Params = struct {
    /// Transaction object generic to all types
    transaction: types.Object,
    /// Block number or tag
    block: ?types.BlockNumberOrTag = null,

    pub fn jsonStringify(self: Params, jws: *std.json.Stringify) !void {
        try jws.beginArray();
        try jws.write(self.transaction);
        if (self.block) |value| try jws.write(value);
        try jws.endArray();
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Params {
        if (source != .array) return error.UnexpectedToken;
        if (source.array.items.len < 1 or source.array.items.len > 2) return error.UnexpectedToken;

        return Params{
            .transaction = try std.json.innerParseFromValue(types.Object, allocator, source.array.items[0], options),
            .block = if (source.array.items.len > 1) try std.json.innerParseFromValue(types.BlockNumberOrTag, allocator, source.array.items[1], options) else null,
        };
    }
};

/// Result for `eth_estimateGas`
pub const Result = struct {
    /// hex encoded unsigned integer
    value: types.Quantity,

    pub fn jsonStringify(self: Result, jws: *std.json.Stringify) !void {
        try jws.write(self.value);
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Result {
        return Result{
            .value = try std.json.innerParseFromValue(types.Quantity, allocator, source, options),
        };
    }
};
