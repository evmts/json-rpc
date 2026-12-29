const std = @import("std");
const types = @import("../../types.zig");

/// Updates the forkchoice state
///
/// Implements the `engine_forkchoiceUpdatedV2` JSON-RPC method.
pub const EngineForkchoiceUpdatedV2 = @This();

/// The JSON-RPC method name
pub const method = "engine_forkchoiceUpdatedV2";

/// Parameters for `engine_forkchoiceUpdatedV2`
pub const Params = struct {
    /// Forkchoice state object V1
    forkchoice_state: types.Object,
    /// Payload attributes object V2
    payload_attributes: ?types.Object = null,

    pub fn jsonStringify(self: Params, jws: *std.json.Stringify) !void {
        try jws.beginArray();
        try jws.write(self.forkchoice_state);
        if (self.payload_attributes) |value| try jws.write(value);
        try jws.endArray();
    }

    pub fn jsonParseFromValue(allocator: std.mem.Allocator, source: std.json.Value, options: std.json.ParseOptions) !Params {
        if (source != .array) return error.UnexpectedToken;
        if (source.array.items.len < 1 or source.array.items.len > 2) return error.UnexpectedToken;

        return Params{
            .forkchoice_state = try std.json.innerParseFromValue(types.Object, allocator, source.array.items[0], options),
            .payload_attributes = if (source.array.items.len > 1) try std.json.innerParseFromValue(types.Object, allocator, source.array.items[1], options) else null,
        };
    }
};

/// Result for `engine_forkchoiceUpdatedV2`
pub const Result = struct {
    /// Forkchoice updated response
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
