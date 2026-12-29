const std = @import("std");
const types = @import("../../types.zig");

/// Fetches blobs from the blob pool
///
/// Implements the `engine_getBlobsV1` JSON-RPC method.
pub const EngineGetBlobsV1 = @This();

/// The JSON-RPC method name
pub const method = "engine_getBlobsV1";

/// Parameters for `engine_getBlobsV1`
pub const Params = struct {
    blob_versioned_hashes: []const types.Hash,

    pub fn jsonStringify(self: Params, jws: *std.json.Stringify) !void {
        try jws.beginArray();
        try jws.write(self.blob_versioned_hashes);
        try jws.endArray();
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Params {
        if (source != .array) return error.UnexpectedToken;
        if (source.array.items.len != 1) return error.UnexpectedToken;

        return Params{
            .blob_versioned_hashes = try std.json.innerParseFromValue([]const types.Hash, allocator, source.array.items[0], options),
        };
    }
};

/// Result for `engine_getBlobsV1`
pub const Result = struct {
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
