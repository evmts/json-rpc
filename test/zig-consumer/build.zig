const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const specs = b.dependency("specs", .{ .target = target, .optimize = optimize });
    const consumer = b.createModule(.{
        .root_source_file = b.path("consumer.zig"),
        .target = target,
        .optimize = optimize,
    });
    consumer.addImport("specs", specs.module("specs"));
    const tests = b.addTest(.{ .root_module = consumer });
    b.step("test", "Check the public specs package").dependOn(&b.addRunArtifact(tests).step);
}
