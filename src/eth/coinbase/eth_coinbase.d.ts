import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_coinbase'

/**
 * Returns the client coinbase address.
 *
 * Positional parameters for `eth_coinbase`
 */
export type Params = []

/** Result for `eth_coinbase` */
export type Result = Address
