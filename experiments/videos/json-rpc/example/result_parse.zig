//! Expected to FAIL to compile at 91e167d with Zig 0.17.1: the generated
//! Result.jsonParseFromValue returns errors outside std.json's fixed set.
const std = @import("std");
const specs = @import("specs");

pub fn main(init: std.process.Init) !void {
    const value: std.json.Value = .{ .string = "0x56" };
    const Result = specs.eth.GetBalance.Result;
    const parsed = try std.json.parseFromValueLeaky(Result, init.arena.allocator(), value, .{});
    std.debug.print("{d}\n", .{parsed.value.value});
}
