const std = @import("std");
const specs = @import("specs");
const GetBalance = specs.eth.GetBalance;

/// balance request <address> <block>  -> prints a JSON-RPC request
/// balance decode  <response-json>    -> prints the balance in wei
pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);
    if (args.len < 3) return error.Usage;

    const out = if (std.mem.eql(u8, args[1], "request"))
        try request(arena, args[2], if (args.len > 3) args[3] else "latest")
    else
        try decode(arena, args[2]);
    try std.Io.File.stdout().writeStreamingAll(init.io, out);
}

fn request(arena: std.mem.Allocator, address: []const u8, block: []const u8) ![]u8 {
    const params = GetBalance.Params{
        .address = try specs.types.Address.fromString(address),
        .block = try specs.types.BlockSpec.fromString(block),
    };
    return std.json.Stringify.valueAlloc(arena, .{
        .jsonrpc = "2.0",
        .id = 1,
        .method = GetBalance.method,
        .params = params,
    }, .{});
}

fn decode(arena: std.mem.Allocator, response: []const u8) ![]u8 {
    const doc = try std.json.parseFromSliceLeaky(std.json.Value, arena, response, .{});
    const field = doc.object.get("result") orelse return error.NoResult;
    if (field != .string) return error.UnexpectedToken;
    // GetBalance.Result's own parser does not compile on Zig 0.17.1 (see
    // result_parse.zig), so the primitive is parsed directly.
    const balance = try specs.types.Quantity.fromString(field.string);
    return std.fmt.allocPrint(arena, "{d} wei", .{balance.value});
}
