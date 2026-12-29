const std = @import("std");
const types = @import("../../types.zig");

/// Returns the current maxPriorityFeePerGas per gas in wei.
///
/// Implements the `eth_maxPriorityFeePerGas` JSON-RPC method.
pub const EthMaxPriorityFeePerGas = @This();

/// The JSON-RPC method name
pub const method = "eth_maxPriorityFeePerGas";

/// Parameters for `eth_maxPriorityFeePerGas`
pub const Params = struct {

    pub fn jsonStringify(self: Params, jws: *std.json.Stringify) !void {
        _ = self;
        try jws.beginArray();
        try jws.endArray();
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Params {
        _ = allocator;
        if (source != .array or source.array.items.len != 0) return error.UnexpectedToken;
        _ = options;
        return Params{};
    }
};

/// Result for `eth_maxPriorityFeePerGas`
pub const Result = struct {
    /// Max priority fee per gas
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
