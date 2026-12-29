const std = @import("std");
const types = @import("../../types.zig");

/// Creates a filter in the node, allowing for later polling. Registers client interest in new transactions, and returns an identifier.
///
/// Implements the `eth_newPendingTransactionFilter` JSON-RPC method.
pub const EthNewPendingTransactionFilter = @This();

/// The JSON-RPC method name
pub const method = "eth_newPendingTransactionFilter";

/// Parameters for `eth_newPendingTransactionFilter`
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

/// Result for `eth_newPendingTransactionFilter`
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
