const std = @import("std");
const types = @import("../../types.zig");

/// Returns an RLP encoded transaction signed by the specified account.
///
/// Implements the `eth_signTransaction` JSON-RPC method.
pub const EthSignTransaction = @This();

/// The JSON-RPC method name
pub const method = "eth_signTransaction";

/// Parameters for `eth_signTransaction`
pub const Params = struct {
    /// Transaction object generic to all types
    transaction: types.Object,

    pub fn jsonStringify(self: Params, jws: *std.json.Stringify) !void {
        try jws.beginArray();
        try jws.write(self.transaction);
        try jws.endArray();
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Params {
        if (source != .array) return error.UnexpectedToken;
        if (source.array.items.len != 1) return error.UnexpectedToken;

        return Params{
            .transaction = try std.json.innerParseFromValue(types.Object, allocator, source.array.items[0], options),
        };
    }
};

/// Result for `eth_signTransaction`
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
