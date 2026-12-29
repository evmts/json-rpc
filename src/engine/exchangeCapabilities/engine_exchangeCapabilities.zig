const std = @import("std");
const types = @import("../../types.zig");

/// Exchanges list of supported Engine API methods
///
/// Implements the `engine_exchangeCapabilities` JSON-RPC method.
pub const EngineExchangeCapabilities = @This();

/// The JSON-RPC method name
pub const method = "engine_exchangeCapabilities";

/// Parameters for `engine_exchangeCapabilities`
pub const Params = struct {
    consensus_client_methods: []const []const u8,

    pub fn jsonStringify(self: Params, jws: *std.json.Stringify) !void {
        try jws.beginArray();
        try jws.write(self.consensus_client_methods);
        try jws.endArray();
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Params {
        if (source != .array) return error.UnexpectedToken;
        if (source.array.items.len != 1) return error.UnexpectedToken;

        return Params{
            .consensus_client_methods = try std.json.innerParseFromValue([]const []const u8, allocator, source.array.items[0], options),
        };
    }
};

/// Result for `engine_exchangeCapabilities`
pub const Result = struct {
    value: []const []const u8,

    pub fn jsonStringify(self: Result, jws: *std.json.Stringify) !void {
        try jws.write(self.value);
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Result {
        return Result{
            .value = try std.json.innerParseFromValue([]const []const u8, allocator, source, options),
        };
    }
};
