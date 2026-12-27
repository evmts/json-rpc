const std = @import("std");
const specs = @import("specs");

test "all public modules match the method union" {
    @setEvalBranchQuota(100000);
    const root = @typeInfo(specs.JsonRpc.JsonRpcMethod).@"union";
    inline for (root.field_names, root.field_types) |ns, Namespace| {
        const methods = @field(specs, ns);
        const names = @typeInfo(Namespace).@"union".field_names;
        inline for (names) |wire_name| {
            const suffix = wire_name[ns.len + 1 ..];
            const alias = comptime [1]u8{std.ascii.toUpper(suffix[0])} ++ suffix[1..];
            const Method = @field(methods, alias);
            const Fields = @FieldType(Namespace, wire_name);
            try std.testing.expectEqualStrings(wire_name, Method.method);
            try std.testing.expect(Method.Params == @FieldType(Fields, "params"));
            try std.testing.expect(Method.Result == @FieldType(Fields, "result"));
        }
    }
}

test "a generated path dependency accepts a tag and boolean" {
    const Block = specs.eth.GetBlockByNumber;
    const params = Block.Params{ .block = .{ .tag = .latest }, .hydrated_transactions = false };
    const json = try std.json.Stringify.valueAlloc(std.testing.allocator, params, .{});
    defer std.testing.allocator.free(json);
    try std.testing.expectEqualStrings("[\"latest\",false]", json);
    try std.testing.expectEqualStrings("debug_getRawBlock", specs.debug.GetRawBlock.method);
    try std.testing.expectEqualStrings("engine_getPayloadV1", specs.engine.GetPayloadV1.method);
}
