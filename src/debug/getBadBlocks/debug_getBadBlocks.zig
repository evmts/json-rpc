const std = @import("std");
const types = @import("../../types.zig");

/// Returns an array of recent bad blocks that the client has seen on the network.
///
/// Implements the `debug_getBadBlocks` JSON-RPC method.
pub const DebugGetBadBlocks = @This();

/// The JSON-RPC method name
pub const method = "debug_getBadBlocks";

/// Parameters for `debug_getBadBlocks`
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

/// Result for `debug_getBadBlocks`
pub const Result = struct {
    /// Bad block array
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
