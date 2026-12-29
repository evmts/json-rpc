import type { EngineSchema } from './engine/methods.js'
import type { EthSchema } from './eth/methods.js'
import type { DebugSchema } from './debug/methods.js'

export * from './engine/methods.js'
export * from './eth/methods.js'
export * from './debug/methods.js'

// Export primitive types separately
export * as types from './types/index.js'
export type { Address, BlockSpec, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from './types/index.js'

/** Maps every JSON-RPC method name to its positional params and its result */
export interface JsonRpcSchema extends EngineSchema, EthSchema, DebugSchema {}

/** Union of all JSON-RPC method names */
export type JsonRpcMethod = keyof JsonRpcSchema

/** Positional params of a JSON-RPC method */
export type JsonRpcParams<M extends JsonRpcMethod> = JsonRpcSchema[M]['params']

/** Result of a JSON-RPC method */
export type JsonRpcResult<M extends JsonRpcMethod> = JsonRpcSchema[M]['result']

/** Method and params of a request. `params` may be omitted when the method requires none. */
export type JsonRpcRequest<M extends JsonRpcMethod> = {
  [K in M]: { method: K } & ([] extends JsonRpcParams<K>
    ? { params?: JsonRpcParams<K> }
    : { params: JsonRpcParams<K> })
}[M]

/** EIP-1193 style request function whose params and result follow from the method name */
export type JsonRpcRequestFn = <M extends JsonRpcMethod>(request: { method: M } & JsonRpcRequest<M>) => Promise<JsonRpcResult<M>>
