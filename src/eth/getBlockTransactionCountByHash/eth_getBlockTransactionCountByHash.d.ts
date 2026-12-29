import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_getBlockTransactionCountByHash'

/**
 * Returns the number of transactions in a block from a block matching the given block hash.
 *
 * Positional parameters for `eth_getBlockTransactionCountByHash`
 */
export type Params = [
  blockHash?: Hash,
]

/** Result for `eth_getBlockTransactionCountByHash` */
export type Result = (null | Quantity)
