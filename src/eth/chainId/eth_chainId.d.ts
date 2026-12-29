import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_chainId'

/**
 * Returns the chain ID of the current network.
 *
 * Positional parameters for `eth_chainId`
 */
export type Params = []

/** Result for `eth_chainId` */
export type Result = Quantity
