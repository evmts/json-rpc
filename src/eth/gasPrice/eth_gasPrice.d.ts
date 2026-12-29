import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_gasPrice'

/**
 * Returns the current price per gas in wei.
 *
 * Positional parameters for `eth_gasPrice`
 */
export type Params = []

/** Result for `eth_gasPrice` */
export type Result = Quantity
