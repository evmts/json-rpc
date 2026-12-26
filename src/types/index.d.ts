/** Hex-encoded string with 0x prefix. Structurally equal to `Bytes` in `@tevm/primitives/ethereum-types`. */
export type Hex = `0x${string}`

/** 20-byte address: `^0x[0-9a-fA-F]{40}$` */
export type Address = Hex & { readonly __brand: 'Address' }
export declare function isAddress(address: unknown): address is Address
/** Validates and brands an address. Throws an `InvalidParamsError` if it is not valid. */
export declare const Address: (address: Hex) => Address

/** 32-byte hash: `^0x[0-9a-f]{64}$` */
export type Hash = Hex & { readonly __brand: 'Hash' }
export declare function isHash(hash: unknown): hash is Hash
/** Validates and brands a hash. Throws an `InvalidParamsError` if it is not valid. */
export declare const Hash: (hash: Hex) => Hash

/** Unsigned integer without leading zeros: `^0x(0|[1-9a-f][0-9a-f]*)$` */
export type Quantity = Hex & { readonly __brand: 'Quantity' }
export declare function isQuantity(quantity: unknown): quantity is Quantity
/** Validates and brands a quantity. Throws an `InvalidParamsError` if it is not valid. */
export declare const Quantity: (quantity: Hex) => Quantity

export type Uint64 = Quantity & { readonly __bits: 64 }
export type Uint256 = Quantity & { readonly __bits: 256 }
export declare function isUint64(value: unknown): value is Uint64
export declare function isUint256(value: unknown): value is Uint256
export declare function Uint64(value: Hex): Uint64
export declare function Uint256(value: Hex): Uint256

export declare const BlockTag: {
  readonly earliest: 'earliest'
  readonly finalized: 'finalized'
  readonly safe: 'safe'
  readonly latest: 'latest'
  readonly pending: 'pending'
}
export type BlockTag = (typeof BlockTag)[keyof typeof BlockTag]

/** Block number, tag, or hash */
export type BlockSpec = Quantity | BlockTag | Hash

export declare const JsonRpcErrorCode: {
  readonly PARSE_ERROR: -32700
  readonly INVALID_REQUEST: -32600
  readonly METHOD_NOT_FOUND: -32601
  readonly INVALID_PARAMS: -32602
  readonly INTERNAL_ERROR: -32603
  readonly INVALID_INPUT: -32000
  readonly RESOURCE_NOT_FOUND: -32001
  readonly RESOURCE_UNAVAILABLE: -32002
  readonly TRANSACTION_REJECTED: -32003
  readonly METHOD_NOT_SUPPORTED: -32004
  readonly LIMIT_EXCEEDED: -32005
  readonly VERSION_NOT_SUPPORTED: -32006
}
export type JsonRpcErrorCode = (typeof JsonRpcErrorCode)[keyof typeof JsonRpcErrorCode]

export declare class JsonRpcError<TName extends string, TCode extends JsonRpcErrorCode> extends Error {
  constructor(name: TName, message: string, code: TCode, cause?: Error)
  name: TName
  code: TCode
}
