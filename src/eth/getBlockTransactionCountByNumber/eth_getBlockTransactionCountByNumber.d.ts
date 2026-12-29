import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_getBlockTransactionCountByNumber'

/**
 * Returns the number of transactions in a block matching the given block number.
 *
 * Positional parameters for `eth_getBlockTransactionCountByNumber`
 */
export type Params = [
  block?: (Quantity | BlockTag),
]

/** Result for `eth_getBlockTransactionCountByNumber` */
export type Result = (null | Quantity)
