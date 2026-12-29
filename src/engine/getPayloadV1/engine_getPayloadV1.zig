const std = @import("std");
const types = @import("../../types.zig");

/// Obtains execution payload from payload build process
///
/// Implements the `engine_getPayloadV1` JSON-RPC method.
pub const EngineGetPayloadV1 = @This();

/// The JSON-RPC method name
pub const method = "engine_getPayloadV1";

/// Parameters for `engine_getPayloadV1`
pub const Params = struct {
    /// 8 hex encoded bytes
    payload_id: types.PayloadId,

    pub fn jsonStringify(self: Params, jws: *std.json.Stringify) !void {
        try jws.beginArray();
        try jws.write(self.payload_id);
        try jws.endArray();
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Params {
        if (source != .array) return error.UnexpectedToken;
        if (source.array.items.len != 1) return error.UnexpectedToken;

        return Params{
            .payload_id = try std.json.innerParseFromValue(types.PayloadId, allocator, source.array.items[0], options),
        };
    }
};

/// Result for `engine_getPayloadV1`
pub const Result = struct {
    /// Execution payload object V1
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
