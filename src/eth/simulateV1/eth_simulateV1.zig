const std = @import("std");
const types = @import("../../types.zig");

/// Executes a sequence of message calls building on each other's state without creating transactions on the block chain, optionally overriding block and state data
///
/// Implements the `eth_simulateV1` JSON-RPC method.
pub const EthSimulateV1 = @This();

/// The JSON-RPC method name
pub const method = "eth_simulateV1";

/// Parameters for `eth_simulateV1`
pub const Params = struct {
    /// Arguments for eth_simulate
    payload: types.Object,
    /// Block number, tag, or block hash
    block_tag: ?types.BlockSpec = null,

    pub fn jsonStringify(self: Params, jws: *std.json.Stringify) !void {
        try jws.beginArray();
        try jws.write(self.payload);
        if (self.block_tag) |value| try jws.write(value);
        try jws.endArray();
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Params {
        if (source != .array) return error.UnexpectedToken;
        if (source.array.items.len < 1 or source.array.items.len > 2) return error.UnexpectedToken;

        return Params{
            .payload = try std.json.innerParseFromValue(types.Object, allocator, source.array.items[0], options),
            .block_tag = if (source.array.items.len > 1) try std.json.innerParseFromValue(types.BlockSpec, allocator, source.array.items[1], options) else null,
        };
    }
};

/// Result for `eth_simulateV1`
pub const Result = struct {
    /// Full results of eth_simulate
    value: []const types.Object,

    pub fn jsonStringify(self: Result, jws: *std.json.Stringify) !void {
        try jws.write(self.value);
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Result {
        return Result{
            .value = try std.json.innerParseFromValue([]const types.Object, allocator, source, options),
        };
    }
};
