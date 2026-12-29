const std = @import("std");
const types = @import("../../types.zig");

/// Returns the client coinbase address.
///
/// Implements the `eth_coinbase` JSON-RPC method.
pub const EthCoinbase = @This();

/// The JSON-RPC method name
pub const method = "eth_coinbase";

/// Parameters for `eth_coinbase`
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

/// Result for `eth_coinbase`
pub const Result = struct {
    /// hex encoded address
    value: types.Address,

    pub fn jsonStringify(self: Result, jws: *std.json.Stringify) !void {
        try jws.write(self.value);
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Result {
        return Result{
            .value = try std.json.innerParseFromValue(types.Address, allocator, source, options),
        };
    }
};
