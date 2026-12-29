import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_blobBaseFee'

/**
 * Returns the base fee per blob gas in wei.
 *
 * Positional parameters for `eth_blobBaseFee`
 */
export type Params = []

/** Result for `eth_blobBaseFee` */
export type Result = Quantity
