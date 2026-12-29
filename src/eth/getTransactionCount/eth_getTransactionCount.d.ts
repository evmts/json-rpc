import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_getTransactionCount'

/**
 * Returns the nonce of an account in the state. NOTE: The name eth_getTransactionCount reflects the historical fact that an account's nonce and sent transaction count were the same. After the Pectra fork, with the inclusion of EIP-7702, this is no longer true.
 *
 * Positional parameters for `eth_getTransactionCount`
 */
export type Params = [
  address: Address,
  block: (Quantity | BlockTag | Hash),
]

/** Result for `eth_getTransactionCount` */
export type Result = Quantity
