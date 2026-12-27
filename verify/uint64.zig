const std = @import("std");
const Uint64 = @import("wire").Uint64;
const testing = std.testing;

test "shared Uint64 corpus" {
    var lines = std.mem.tokenizeScalar(u8, @embedFile("uint64.txt"), '\n');
    var count: usize = 0;
    while (lines.next()) |line| {
        count += 1;
        errdefer std.debug.print("Uint64 row {d}: {s}\n", .{ count, line });
        const sep = std.mem.indexOfScalar(u8, line, '|') orelse return error.MalformedCorpus;
        const expected = line[0..sep];
        const input = line[sep + 1 ..];
        const parsed = Uint64.fromString(input);
        const decoded = Uint64.jsonParseFromValue(testing.allocator, .{ .string = input }, .{});
        if (std.mem.eql(u8, expected, "-")) {
            if (parsed) |_| return error.UnexpectedAcceptance else |_| {}
            try testing.expectError(error.UnexpectedToken, decoded);
            continue;
        }
        const n = try std.fmt.parseInt(u64, expected, 10);
        try testing.expectEqual(n, (try parsed).value);
        try testing.expectEqual(n, (try decoded).value);
        var out: std.Io.Writer.Allocating = .init(testing.allocator);
        defer out.deinit();
        var stringify: std.json.Stringify = .{ .writer = &out.writer };
        try (try decoded).jsonStringify(&stringify);
        var buffer: [20]u8 = undefined;
        try testing.expectEqualStrings(try std.fmt.bufPrint(&buffer, "\"{s}\"", .{input}), out.written());
    }
    try testing.expect(count > 0);
}
