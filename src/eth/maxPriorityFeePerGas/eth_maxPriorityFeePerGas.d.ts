import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_maxPriorityFeePerGas'

/**
 * Returns the current maxPriorityFeePerGas per gas in wei.
 *
 * Positional parameters for `eth_maxPriorityFeePerGas`
 */
export type Params = []

/** Result for `eth_maxPriorityFeePerGas` */
export type Result = Quantity
