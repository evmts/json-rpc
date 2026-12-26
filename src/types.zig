// Shared types for Ethereum JSON-RPC

pub const Address = @import("types/Address.zig");
pub const Hash = @import("types/Hash.zig");
pub const Quantity = @import("types/Quantity.zig");
pub const BlockTag = @import("types/BlockTag.zig").BlockTag;
pub const BlockSpec = @import("types/BlockSpec.zig").BlockSpec;

const wire = @import("types/Wire.zig");
pub const Uint64 = wire.Uint64;
pub const Uint256 = Quantity;
pub const Data = wire.HexData(0, null);
pub const Data32 = wire.HexData(0, 64);
pub const PayloadId = wire.HexData(16, 16);
pub const Signature = wire.HexData(130, 130);
pub const BlockNumberOrTag = wire.BlockNumberOrTag;
pub const Object = wire.Object;
pub const Json = wire.Json;
pub const ObjectOrBool = wire.ObjectOrBool;
