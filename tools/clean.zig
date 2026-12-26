const std = @import("std");
const outputs = @import("outputs.zig");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const root = std.Io.Dir.cwd();
    const src = try root.openDir(io, "src", .{ .iterate = true });
    defer src.close(io);
    const stage = try outputs.begin(io, root);
    const result = outputs.clean(io, src);
    try outputs.finish(io, root, stage, false);
    try result;
}
