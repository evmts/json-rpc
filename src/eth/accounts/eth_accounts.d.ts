import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_accounts'

/**
 * Returns a list of addresses owned by client.
 *
 * Positional parameters for `eth_accounts`
 */
export type Params = []

/** Result for `eth_accounts` */
export type Result = Array<Address>
