const std = @import("std");
const specs = @import("specs");

test "an eth-only spec exposes empty namespaces and only the requested method" {
    try std.testing.expectEqualStrings("eth_getBalance", specs.eth.GetBalance.method);
    try std.testing.expect(!@hasDecl(specs.eth, "ChainId"));
    try std.testing.expect(!@hasDecl(specs.debug, "GetRawBlock"));
    try std.testing.expect(!@hasDecl(specs.engine, "GetPayloadV1"));
    const names = @typeInfo(specs.JsonRpc.JsonRpcMethod).@"union".field_names;
    try std.testing.expectEqual(1, names.len);
    try std.testing.expectEqualStrings("eth", names[0]);
}
