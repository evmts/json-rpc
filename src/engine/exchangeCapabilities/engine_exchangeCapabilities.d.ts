import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'engine_exchangeCapabilities'

/**
 * Exchanges list of supported Engine API methods
 *
 * Positional parameters for `engine_exchangeCapabilities`
 */
export type Params = [
  consensusClientMethods: Array<string>,
]

/** Result for `engine_exchangeCapabilities` */
export type Result = Array<string>
