const std = @import("std");
const types = @import("../../types.zig");

/// Returns a list of addresses owned by client.
///
/// Implements the `eth_accounts` JSON-RPC method.
pub const EthAccounts = @This();

/// The JSON-RPC method name
pub const method = "eth_accounts";

/// Parameters for `eth_accounts`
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

/// Result for `eth_accounts`
pub const Result = struct {
    /// Accounts
    value: []const types.Address,

    pub fn jsonStringify(self: Result, jws: *std.json.Stringify) !void {
        try jws.write(self.value);
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Result {
        return Result{
            .value = try std.json.innerParseFromValue([]const types.Address, allocator, source, options),
        };
    }
};
