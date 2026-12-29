// Ethereum JSON-RPC types and methods

pub const types = @import("types.zig");

/// Root method union, covering every generated method in every namespace
pub const JsonRpc = @import("JsonRpc.zig");

/// Generated method modules expose the wire name, Params and Result.
pub const eth = publicMethods(@import("eth/methods.zig"));
pub const debug = publicMethods(@import("debug/methods.zig"));
pub const engine = publicMethods(@import("engine/methods.zig"));

fn publicMethods(comptime namespace: type) type {
    if (!@hasDecl(namespace, "Methods"))
        @compileError("Stale JSON-RPC sources. Build the pinned OpenRPC specification and run 'zig build generate' in the json-rpc checkout before importing specs.");
    return namespace.Methods;
}

const std = @import("std");
const testing = std.testing;

test "Address - fromString and toString" {
    const addr = try types.Address.fromString("0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb0");
    const addr_str = try addr.toString(testing.allocator);
    defer testing.allocator.free(addr_str);
    try testing.expectEqualStrings("0x742d35cc6634c0532925a3b844bc9e7595f0beb0", addr_str);
}

test "Address - invalid length" {
    const result = types.Address.fromString("0x742d35Cc");
    try testing.expectError(error.InvalidAddressLength, result);
}

test "Address - invalid hex" {
    const result = types.Address.fromString("0xZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ");
    try testing.expectError(error.InvalidHexCharacter, result);
}

test "Address - JSON serialization" {
    var out: std.Io.Writer.Allocating = .init(testing.allocator);
    defer out.deinit();
    const writer = &out.writer;

    const addr = try types.Address.fromString("0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb0");
    var stringify: std.json.Stringify = .{ .writer = writer };
    try addr.jsonStringify(&stringify);

    try testing.expectEqualStrings("\"0x742d35cc6634c0532925a3b844bc9e7595f0beb0\"", out.written());
}

test "Hash - fromString and toString" {
    const hash = try types.Hash.fromString("0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef");
    const hash_str = try hash.toString(testing.allocator);
    defer testing.allocator.free(hash_str);
    try testing.expectEqualStrings("0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef", hash_str);
}

test "Hash - invalid length" {
    const result = types.Hash.fromString("0x1234");
    try testing.expectError(error.InvalidHashLength, result);
}

test "Hash - JSON serialization" {
    var out: std.Io.Writer.Allocating = .init(testing.allocator);
    defer out.deinit();
    const writer = &out.writer;

    const hash = try types.Hash.fromString("0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef");
    var stringify: std.json.Stringify = .{ .writer = writer };
    try hash.jsonStringify(&stringify);

    try testing.expectEqualStrings("\"0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef\"", out.written());
}

test "Quantity - fromString and toString" {
    const qty = try types.Quantity.fromString("0x1a");
    try testing.expectEqual(@as(u256, 26), qty.value);
    const qty_str = try qty.toString(testing.allocator);
    defer testing.allocator.free(qty_str);
    try testing.expectEqualStrings("0x1a", qty_str);
}

test "Quantity - zero value" {
    const qty = try types.Quantity.fromString("0x0");
    try testing.expectEqual(@as(u256, 0), qty.value);
    const qty_str = try qty.toString(testing.allocator);
    defer testing.allocator.free(qty_str);
    try testing.expectEqualStrings("0x0", qty_str);
}

test "Quantity - large value" {
    const qty = try types.Quantity.fromString("0xfffffffffffffff");
    try testing.expectEqual(@as(u256, 0xfffffffffffffff), qty.value);
}

test "Quantity - no leading zeros" {
    const qty = types.Quantity{ .value = 26 };
    const qty_str = try qty.toString(testing.allocator);
    defer testing.allocator.free(qty_str);
    try testing.expectEqualStrings("0x1a", qty_str);
}

test "Quantity - JSON serialization" {
    var out: std.Io.Writer.Allocating = .init(testing.allocator);
    defer out.deinit();
    const writer = &out.writer;

    const qty = try types.Quantity.fromString("0x1a");
    var stringify: std.json.Stringify = .{ .writer = writer };
    try qty.jsonStringify(&stringify);

    try testing.expectEqualStrings("\"0x1a\"", out.written());
}

test "BlockTag - all variants" {
    try testing.expectEqual(types.BlockTag.earliest, try types.BlockTag.fromString("earliest"));
    try testing.expectEqual(types.BlockTag.finalized, try types.BlockTag.fromString("finalized"));
    try testing.expectEqual(types.BlockTag.safe, try types.BlockTag.fromString("safe"));
    try testing.expectEqual(types.BlockTag.latest, try types.BlockTag.fromString("latest"));
    try testing.expectEqual(types.BlockTag.pending, try types.BlockTag.fromString("pending"));
}

test "BlockTag - invalid tag" {
    const result = types.BlockTag.fromString("invalid");
    try testing.expectError(error.InvalidBlockTag, result);
}

test "BlockTag - JSON serialization" {
    var out: std.Io.Writer.Allocating = .init(testing.allocator);
    defer out.deinit();
    const writer = &out.writer;

    const tag = types.BlockTag.latest;
    var stringify: std.json.Stringify = .{ .writer = writer };
    try tag.jsonStringify(&stringify);

    try testing.expectEqualStrings("\"latest\"", out.written());
}

test "BlockSpec - number variant" {
    const spec = types.BlockSpec{ .number = .{ .value = 42 } };
    var out: std.Io.Writer.Allocating = .init(testing.allocator);
    defer out.deinit();
    const writer = &out.writer;

    var stringify: std.json.Stringify = .{ .writer = writer };
    try spec.jsonStringify(&stringify);

    try testing.expectEqualStrings("\"0x2a\"", out.written());
}

test "BlockSpec - tag variant" {
    const spec = types.BlockSpec{ .tag = .latest };
    var out: std.Io.Writer.Allocating = .init(testing.allocator);
    defer out.deinit();
    const writer = &out.writer;

    var stringify: std.json.Stringify = .{ .writer = writer };
    try spec.jsonStringify(&stringify);

    try testing.expectEqualStrings("\"latest\"", out.written());
}

test "BlockSpec - hash variant" {
    const hash = try types.Hash.fromString("0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef");
    const spec = types.BlockSpec{ .hash = hash };
    var out: std.Io.Writer.Allocating = .init(testing.allocator);
    defer out.deinit();
    const writer = &out.writer;

    var stringify: std.json.Stringify = .{ .writer = writer };
    try spec.jsonStringify(&stringify);

    try testing.expectEqualStrings("\"0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef\"", out.written());
}

test "eth_getBalance - Params JSON serialization" {
    const addr = try types.Address.fromString("0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb0");
    const params = eth.GetBalance.Params{
        .address = addr,
        .block = .{ .tag = .latest },
    };

    var out: std.Io.Writer.Allocating = .init(testing.allocator);
    defer out.deinit();
    const writer = &out.writer;

    var stringify: std.json.Stringify = .{ .writer = writer };
    try params.jsonStringify(&stringify);

    try testing.expectEqualStrings("[\"0x742d35cc6634c0532925a3b844bc9e7595f0beb0\",\"latest\"]", out.written());
}

test "eth_getBalance - Result JSON serialization" {
    const result = eth.GetBalance.Result{ .value = .{ .value = 1000000000000000000 } };

    var out: std.Io.Writer.Allocating = .init(testing.allocator);
    defer out.deinit();
    const writer = &out.writer;

    var stringify: std.json.Stringify = .{ .writer = writer };
    try result.jsonStringify(&stringify);

    try testing.expectEqualStrings("\"0xde0b6b3a7640000\"", out.written());
}

fn roundTrip(comptime T: type, input: []const u8) !void {
    const source = try std.json.parseFromSlice(std.json.Value, testing.allocator, input, .{});
    defer source.deinit();
    const decoded = try std.json.parseFromValue(T, testing.allocator, source.value, .{});
    defer decoded.deinit();
    const encoded = try std.json.Stringify.valueAlloc(testing.allocator, decoded.value, .{});
    defer testing.allocator.free(encoded);
    try testing.expectEqualStrings(input, encoded);
}

fn reject(comptime T: type, input: []const u8) !void {
    const source = try std.json.parseFromSlice(std.json.Value, testing.allocator, input, .{});
    defer source.deinit();
    try testing.expectError(error.UnexpectedToken, std.json.parseFromValue(T, testing.allocator, source.value, .{}));
}

// Minimal wire shapes for exercising every generated decoder. Dedicated
// fixtures below also pin the type choices independently of reflection.
fn sample(comptime T: type) []const u8 {
    if (T == types.Quantity or T == types.Uint64) return "\"0x1\"";
    if (T == types.Address) return "\"0x00112233445566778899aabbccddeeffff102030\"";
    if (T == types.Hash) return "\"0x000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f\"";
    if (T == types.BlockSpec or T == types.BlockNumberOrTag) return "\"latest\"";
    if (T == types.Data or T == types.Data32) return "\"0x00\"";
    if (T == types.PayloadId) return "\"0x0000000021f32cc1\"";
    if (T == types.Signature) return "\"0x0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000\"";
    if (T == types.Object) return "{}";
    if (T == types.ObjectOrBool or T == bool) return "false";
    if (@typeInfo(T) == .optional) return "null";
    if (@typeInfo(T) == .pointer) return "[]";
    @compileError("Add wire fixture for " ++ @typeName(T));
}

fn sampleParams(comptime T: type) []const u8 {
    comptime var json: []const u8 = "[";
    inline for (@typeInfo(T).@"struct".field_names, 0..) |name, i| {
        const Field = @FieldType(T, name);
        if (@typeInfo(Field) == .optional) break;
        if (i > 0) json = json ++ ",";
        json = json ++ sample(Field);
    }
    return json ++ "]";
}

test "every generated method decodes params and results through std.json" {
    @setEvalBranchQuota(100000);
    const namespaces = @typeInfo(JsonRpc.JsonRpcMethod).@"union".field_types;
    try testing.expect(namespaces.len > 0);
    inline for (namespaces) |Namespace| {
        const methods = @typeInfo(Namespace).@"union";
        try testing.expect(methods.field_names.len > 0);
        inline for (methods.field_names, methods.field_types) |name, Method| {
            const Params = @FieldType(Method, "params");
            const Result = @FieldType(Method, "result");
            try roundTrip(Params, comptime sampleParams(Params));
            try roundTrip(Result, comptime sample(@FieldType(Result, "value")));
            try reject(Params, "null");
            if (comptime @typeInfo(Params).@"struct".field_names.len == 0) {
                try reject(Params, "[1]");
            }
            try reject(Result, "-1");
            const tag = try Namespace.fromMethodName(name);
            try testing.expectEqualStrings(name, @tagName(tag));
        }
    }
}

test "zero-argument ETH methods use the expected result types" {
    inline for (.{ eth.BlobBaseFee, eth.BlockNumber, eth.ChainId, eth.GasPrice }) |Method| {
        try testing.expect(@FieldType(Method.Result, "value") == types.Quantity);
        try roundTrip(Method.Result, "\"0x1\"");
    }
    try testing.expect(@FieldType(eth.Coinbase.Result, "value") == types.Address);
    try testing.expect(@FieldType(eth.Accounts.Result, "value") == []const types.Address);
    const address = comptime sample(types.Address);
    try roundTrip(eth.Coinbase.Result, address);
    try roundTrip(eth.Accounts.Result, "[" ++ address ++ "," ++ address ++ "]");
    try reject(eth.Accounts.Result, "[" ++ address ++ ",false]");
}

test "positional arrays, data, nullable results and nested objects retain their wire format" {
    const block = eth.GetBlockByNumber;
    try roundTrip(block.Params, "[\"latest\",false]");
    try reject(block.Params, "[\"0x01\",false]");
    try reject(block.Params, "[\"latest\",\"false\"]");
    try roundTrip(block.Result, "null");
    try roundTrip(eth.GetTransactionByHash.Result, "null");
    try roundTrip(eth.UninstallFilter.Result, "true");
    try roundTrip(eth.Accounts.Result, "[" ++ (comptime sample(types.Address)) ++ "]");
    const logs = eth.GetLogs;
    try roundTrip(logs.Params, "[{\"topics\":[" ++ (comptime sample(types.Hash)) ++ "]}]");
    try roundTrip(logs.Result, "[" ++ (comptime sample(types.Hash)) ++ "]");
    const caps = engine.ExchangeCapabilities;
    try roundTrip(caps.Params, "[[\"engine_newPayloadV1\"]]");
    try roundTrip(caps.Result, "[\"engine_newPayloadV1\"]");
    try roundTrip(eth.Call.Result, "\"0x\"");
    try roundTrip(eth.GetStorageAt.Result, "\"0x0000000000000000000000000000000000000000000000000000000000000000\"");
    try roundTrip(eth.SendRawTransaction.Params, "[\"0x000000000000000000000000000000000000000000000000000000000000000000ab\"]");
    const payload = engine.GetPayloadV1;
    try roundTrip(payload.Params, "[\"0x0000000021f32cc1\"]");
    try reject(payload.Params, "[\"0x21f32cc1\"]");
    try reject(types.Data32, "\"0x000000000000000000000000000000000000000000000000000000000000000000\"");
    try reject(types.Data, "\"0xg0\"");
}

test "optional suffixes accept exactly the allowed positional arrays" {
    inline for (.{
        eth.EstimateGas,
        eth.Call,
        eth.CreateAccessList,
        eth.SimulateV1,
        engine.ForkchoiceUpdatedV1,
        engine.ForkchoiceUpdatedV2,
        engine.ForkchoiceUpdatedV3,
    }) |Method| {
        const fork = comptime std.mem.startsWith(u8, Method.method, "engine_");
        const full = if (fork) "[{},{}]" else "[{},\"latest\"]";
        try roundTrip(Method.Params, "[{}]");
        try roundTrip(Method.Params, full);
        try reject(Method.Params, "[]");
        try reject(Method.Params, "[{},null]");
        try reject(Method.Params, "[{},{},{}]");
    }
    // A missing required flag follows the same rule as the TS tuple.
    const count = eth.GetBlockTransactionCountByNumber;
    try roundTrip(count.Params, "[]");
    try roundTrip(count.Params, "[\"latest\"]");
    try reject(count.Params, "[null]");
    try reject(count.Params, "[\"latest\",\"latest\"]");
    try roundTrip(eth.ChainId.Params, "[]");
    for ([_][]const u8{ "[1]", "1", "\"latest\"", "{}", "true", "null" }) |bad| {
        try reject(eth.ChainId.Params, bad);
    }
}

test "canonical lowercase, quantity overflow and width bounds" {
    try roundTrip(types.Quantity, "\"0xffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff\"");
    for ([_][]const u8{
        "0x10000000000000000000000000000000000000000000000000000000000000000",
        "0xfffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff",
        "0x10000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000",
    }) |oversized| {
        try testing.expectError(error.QuantityOverflow, types.Quantity.fromString(oversized));
        try testing.expectError(error.UnexpectedToken, std.json.parseFromValue(types.Quantity, testing.allocator, .{ .string = oversized }, .{}));
    }
    try testing.expectError(error.LeadingZero, types.Quantity.fromString("0x00"));
    try testing.expectError(error.InvalidHexCharacter, types.Quantity.fromString("0x1A"));
    try testing.expectError(error.InvalidHexCharacter, types.Hash.fromString("0xABCDEF0123456789ABCDEF0123456789ABCDEF0123456789ABCDEF0123456789"));
    for ([_][]const u8{ "0x00", "0x01", "0x0400", "0x1A", "0x1g", "1024", "-0x1", " 0x1", "0x1\n" }) |bad| {
        try testing.expectError(error.UnexpectedToken, std.json.parseFromValue(types.Quantity, testing.allocator, .{ .string = bad }, .{}));
    }
    try reject(types.Hash, "\"0xABCDEF0123456789ABCDEF0123456789ABCDEF0123456789ABCDEF0123456789\"");
    const range = engine.GetPayloadBodiesByRangeV1;
    try roundTrip(range.Params, "[\"0xffffffffffffffff\",\"0xffffffffffffffff\"]");
    try reject(range.Params, "[\"0x10000000000000000\",\"0x1\"]");
    try reject(range.Params, "[\"0x1\",\"0x10000000000000000\"]");
}

test "multi-word parameter names - Params JSON serialization" {
    const Method = @FieldType(@FieldType(JsonRpc.JsonRpcMethod, "eth"), "eth_getTransactionByBlockHashAndIndex");
    const block_hash = "0xbf137c3a7a1ebdfac21252765e5d7f40d115c2757e4a4abee929be88c624fdb7";
    const params: @FieldType(Method, "params") = .{
        .block_hash = try types.Hash.fromString(block_hash),
        .transaction_index = .{ .value = 2 },
    };

    const json = try std.json.Stringify.valueAlloc(testing.allocator, params, .{});
    defer testing.allocator.free(json);

    try testing.expectEqualStrings("[\"" ++ block_hash ++ "\",\"0x2\"]", json);
}

test "eth_blockNumber - empty Params JSON serialization" {
    const params = eth.BlockNumber.Params{};

    var out: std.Io.Writer.Allocating = .init(testing.allocator);
    defer out.deinit();
    const writer = &out.writer;

    var stringify: std.json.Stringify = .{ .writer = writer };
    try params.jsonStringify(&stringify);

    try testing.expectEqualStrings("[]", out.written());
}

test "JSON roundtrip - Address" {
    const original = try types.Address.fromString("0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb0");

    // Serialize
    const json_str = try std.json.Stringify.valueAlloc(testing.allocator, original, .{});
    defer testing.allocator.free(json_str);

    try testing.expectEqualStrings("\"0x742d35cc6634c0532925a3b844bc9e7595f0beb0\"", json_str);

    try roundTrip(types.Address, json_str);
}

test "JSON roundtrip - Quantity" {
    const original = types.Quantity{ .value = 42 };

    // Serialize
    const json_str = try std.json.Stringify.valueAlloc(testing.allocator, original, .{});
    defer testing.allocator.free(json_str);

    try testing.expectEqualStrings("\"0x2a\"", json_str);

    try roundTrip(types.Quantity, json_str);
}

test "Quantity - encodes minimal hex at digit boundaries up to u256 max" {
    const max = "0xffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff";
    const cases = [_]struct { value: u256, hex: []const u8 }{
        .{ .value = 0, .hex = "0x0" },
        .{ .value = 1, .hex = "0x1" },
        .{ .value = 15, .hex = "0xf" },
        .{ .value = 16, .hex = "0x10" },
        .{ .value = 255, .hex = "0xff" },
        .{ .value = 256, .hex = "0x100" },
        .{ .value = 1 << 64, .hex = "0x10000000000000000" },
        .{ .value = std.math.maxInt(u256), .hex = max },
    };

    for (cases) |case| {
        const qty = types.Quantity{ .value = case.value };

        const str = try qty.toString(testing.allocator);
        defer testing.allocator.free(str);
        try testing.expectEqualStrings(case.hex, str);

        // jsonStringify has its own fixed-size encoder, so check it separately.
        const json = try std.json.Stringify.valueAlloc(testing.allocator, qty, .{});
        defer testing.allocator.free(json);
        try testing.expectEqualStrings(case.hex, json[1 .. json.len - 1]);

        try testing.expectEqual(case.value, (try types.Quantity.fromString(case.hex)).value);
    }
}

test "BlockSpec - fromString selects tag, number or hash" {
    inline for (@typeInfo(types.BlockTag).@"enum".field_names) |name| {
        const spec = try types.BlockSpec.fromString(name);
        try testing.expectEqual(@field(types.BlockTag, name), spec.tag);
    }

    try testing.expectEqual(@as(u256, 0), (try types.BlockSpec.fromString("0x0")).number.value);
    try testing.expectEqual(@as(u256, 0x1b4), (try types.BlockSpec.fromString("0x1b4")).number.value);

    // A 32-byte value is a hash; one digit less is still a number.
    const hash_hex = "0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef";
    const hash_spec = try types.BlockSpec.fromString(hash_hex);
    try testing.expectEqual(@as(u8, 0x12), hash_spec.hash.bytes[0]);
    try testing.expectEqual(@as(u8, 0xef), hash_spec.hash.bytes[31]);
    const number_spec = try types.BlockSpec.fromString(hash_hex[0 .. hash_hex.len - 1]);
    try testing.expectEqual(
        @as(u256, 0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcde),
        number_spec.number.value,
    );

    const encoded = try hash_spec.toString(testing.allocator);
    defer testing.allocator.free(encoded);
    try testing.expectEqualStrings(hash_hex, encoded);
}

test "BlockSpec - fromString rejects malformed identifiers" {
    for ([_][]const u8{ "", "0x", "436", "Latest", "latest ", "0X1b4" }) |input| {
        try testing.expectError(error.InvalidBlockSpec, types.BlockSpec.fromString(input));
    }
    try testing.expectError(error.InvalidHexCharacter, types.BlockSpec.fromString("0x1g"));
    try testing.expectError(
        error.InvalidHexCharacter,
        types.BlockSpec.fromString("0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdeg"),
    );
}

test "core types - jsonParseFromValue decodes JSON strings" {
    const source =
        \\["0x00112233445566778899AabbccddeeffFF102030",
        \\ "0x000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f",
        \\ "0x1b4", "safe", "finalized"]
    ;
    const parsed = try std.json.parseFromSlice(std.json.Value, testing.allocator, source, .{});
    defer parsed.deinit();
    const items = parsed.value.array.items;

    const addr = try types.Address.jsonParseFromValue(testing.allocator, items[0], .{});
    const addr_bytes = [_]u8{
        0x00, 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77, 0x88, 0x99,
        0xaa, 0xbb, 0xcc, 0xdd, 0xee, 0xff, 0xff, 0x10, 0x20, 0x30,
    };
    try testing.expectEqualSlices(u8, &addr_bytes, &addr.bytes);

    const hash = try types.Hash.jsonParseFromValue(testing.allocator, items[1], .{});
    for (hash.bytes, 0..) |byte, i| try testing.expectEqual(i, byte);

    const qty = try types.Quantity.jsonParseFromValue(testing.allocator, items[2], .{});
    try testing.expectEqual(@as(u256, 436), qty.value);

    const tag = try types.BlockTag.jsonParseFromValue(testing.allocator, items[3], .{});
    try testing.expectEqual(types.BlockTag.safe, tag);

    const spec = try types.BlockSpec.jsonParseFromValue(testing.allocator, items[4], .{});
    try testing.expectEqual(types.BlockTag.finalized, spec.tag);
}

test "core types - jsonParseFromValue rejects non-string JSON" {
    const parsed = try std.json.parseFromSlice(std.json.Value, testing.allocator, "[436,null,true,[],{}]", .{});
    defer parsed.deinit();

    inline for (.{ types.Address, types.Hash, types.Quantity, types.BlockTag, types.BlockSpec }) |T| {
        for (parsed.value.array.items) |item| {
            try testing.expectError(error.UnexpectedToken, T.jsonParseFromValue(testing.allocator, item, .{}));
        }
    }
}
