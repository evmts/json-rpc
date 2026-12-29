const std = @import("std");
const types = @import("../../types.zig");

/// Returns the merkle proof for a given account and optionally some storage keys.
///
/// Implements the `eth_getProof` JSON-RPC method.
pub const EthGetProof = @This();

/// The JSON-RPC method name
pub const method = "eth_getProof";

/// Parameters for `eth_getProof`
pub const Params = struct {
    /// hex encoded address
    address: types.Address,
    /// Storage keys
    storagekeys: []const types.Data32,
    /// Block number, tag, or block hash
    block: types.BlockSpec,

    pub fn jsonStringify(self: Params, jws: *std.json.Stringify) !void {
        try jws.beginArray();
        try jws.write(self.address);
        try jws.write(self.storagekeys);
        try jws.write(self.block);
        try jws.endArray();
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Params {
        if (source != .array) return error.UnexpectedToken;
        if (source.array.items.len != 3) return error.UnexpectedToken;

        return Params{
            .address = try std.json.innerParseFromValue(types.Address, allocator, source.array.items[0], options),
            .storagekeys = try std.json.innerParseFromValue([]const types.Data32, allocator, source.array.items[1], options),
            .block = try std.json.innerParseFromValue(types.BlockSpec, allocator, source.array.items[2], options),
        };
    }
};

/// Result for `eth_getProof`
pub const Result = struct {
    /// Account proof
    value: types.Object,

    pub fn jsonStringify(self: Result, jws: *std.json.Stringify) !void {
        try jws.write(self.value);
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Result {
        return Result{
            .value = try std.json.innerParseFromValue(types.Object, allocator, source, options),
        };
    }
};
