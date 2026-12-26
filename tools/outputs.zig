//! The same ownership boundary applies to clean, staging and replacement.
const std = @import("std");
const Dir = std.Io.Dir;
const names = [_][]const u8{ "eth", "engine", "debug", "JsonRpc.zig", "JsonRpc.js", "JsonRpc.d.ts", "jsonrpc.go" };
const namespace_count = 3;
const work = ".json-rpc-stage";

pub fn isNamespace(name: []const u8) bool {
    for (names[0..namespace_count]) |ns| if (std.mem.eql(u8, ns, name)) return true;
    return false;
}

const Present = [names.len]bool;

fn contents(io: std.Io, dir: Dir) !Present {
    var present: Present = @splat(false);
    var iter = dir.iterate();
    while (try iter.next(io)) |entry| {
        for (names, 0..) |name, i| {
            if (!std.mem.eql(u8, entry.name, name)) continue;
            const expected: @TypeOf(entry.kind) = if (i < namespace_count) .directory else .file;
            if (entry.kind != expected) return error.UnexpectedOutputKind;
            present[i] = true;
        }
    }
    return present;
}

fn remove(io: std.Io, dir: Dir, name: []const u8) !void {
    if (isNamespace(name)) {
        try dir.deleteTree(io, name);
    } else {
        try dir.deleteFile(io, name);
    }
}

pub fn clean(io: std.Io, dir: Dir) !void {
    try cleanWith(io, dir, remove);
}

fn cleanWith(io: std.Io, dir: Dir, comptime delete: anytype) !void {
    const present = try contents(io, dir);
    for (names, present) |name, exists| {
        if (!exists) continue;
        try delete(io, dir, name);
        std.debug.print("Removed src/{s}\n", .{name});
    }
}

// A previous interruption must never cause us to overwrite its backup.
pub fn begin(io: std.Io, root: Dir) !Dir {
    root.createDir(io, work, .default_dir) catch |err| {
        std.debug.print("Cannot start output operation. Inspect {s}/old for an interrupted generation.\n", .{work});
        return err;
    };
    return root.openDir(io, work, .{});
}

pub fn finish(io: std.Io, root: Dir, stage: Dir, keep: bool) !void {
    stage.close(io);
    if (!keep) try root.deleteTree(io, work);
}

/// All writers have closed before this point. The previous set is moved to
/// old/ first, so obsolete namespaces and obsolete methods disappear as well.
pub fn install(io: std.Io, root: Dir, stage: Dir, keep: *bool) !void {
    const next = try stage.openDir(io, "src", .{ .iterate = true });
    defer next.close(io);
    const incoming = try contents(io, next);
    for (incoming[namespace_count..]) |exists| if (!exists) return error.IncompleteGeneration;
    try stage.createDirPath(io, "old");
    const backup = try stage.openDir(io, "old", .{});
    defer backup.close(io);
    const live = try root.openDir(io, "src", .{ .iterate = true });
    defer live.close(io);
    const current = try contents(io, live);

    var moved: Present = @splat(false);
    var installed: Present = @splat(false);
    errdefer {
        // Leave the backup and staging area available if rollback itself fails.
        for (names, installed) |name, exists| {
            if (exists) live.rename(name, next, name, io) catch {
                keep.* = true;
            };
        }
        for (names, moved) |name, exists| {
            if (exists) backup.rename(name, live, name, io) catch {
                keep.* = true;
            };
        }
        if (keep.*) std.debug.print("Rollback incomplete. Recover outputs from {s}/old.\n", .{work});
    }
    for (names, current, 0..) |name, exists, i| {
        if (!exists) continue;
        try live.rename(name, backup, name, io);
        moved[i] = true;
    }
    for (names, incoming, 0..) |name, exists, i| {
        if (!exists) continue;
        try next.rename(name, live, name, io);
        installed[i] = true;
    }
}

test "clean preserves handwritten directories and fails on unexpected file kinds" {
    var tmp = std.testing.tmpDir(.{ .iterate = true });
    defer tmp.cleanup();
    const io = std.testing.io;
    for ([_][]const u8{ "types", "fixtures", "support", "eth", "engine", "debug" }) |name| {
        try tmp.dir.createDirPath(io, name);
    }
    try tmp.dir.createDirPath(io, "JsonRpc.js");
    try std.testing.expectError(error.UnexpectedOutputKind, clean(io, tmp.dir));
    try tmp.dir.deleteTree(io, "JsonRpc.js");
    const file = try tmp.dir.createFile(io, "JsonRpc.js", .{});
    file.close(io);
    const failure = struct {
        fn fail(_: std.Io, _: Dir, _: []const u8) error{AccessDenied}!void {
            return error.AccessDenied;
        }
    };
    try std.testing.expectError(error.AccessDenied, cleanWith(io, tmp.dir, failure.fail));
    try std.testing.expect((try contents(io, tmp.dir))[0]);
    try clean(io, tmp.dir);
    for (try contents(io, tmp.dir)) |exists| try std.testing.expect(!exists);
    for ([_][]const u8{ "types", "fixtures", "support" }) |name| {
        const dir = try tmp.dir.openDir(io, name, .{});
        dir.close(io);
    }
}
