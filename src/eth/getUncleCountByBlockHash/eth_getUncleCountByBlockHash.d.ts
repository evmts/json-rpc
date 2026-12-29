import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_getUncleCountByBlockHash'

/**
 * Returns the number of uncles in a block from a block matching the given block hash.
 *
 * Positional parameters for `eth_getUncleCountByBlockHash`
 */
export type Params = [
  blockHash?: Hash,
]

/** Result for `eth_getUncleCountByBlockHash` */
export type Result = (null | Quantity)
