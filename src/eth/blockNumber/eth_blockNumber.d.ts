import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_blockNumber'

/**
 * Returns the number of most recent block.
 *
 * Positional parameters for `eth_blockNumber`
 */
export type Params = []

/** Result for `eth_blockNumber` */
export type Result = Quantity
