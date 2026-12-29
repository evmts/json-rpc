import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_getUncleCountByBlockNumber'

/**
 * Returns the number of transactions in a block matching the given block number.
 *
 * Positional parameters for `eth_getUncleCountByBlockNumber`
 */
export type Params = [
  block?: (Quantity | BlockTag),
]

/** Result for `eth_getUncleCountByBlockNumber` */
export type Result = (null | Quantity)
