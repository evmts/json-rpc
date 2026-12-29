import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_getBalance'

/**
 * Returns the balance of the account of given address.
 *
 * Positional parameters for `eth_getBalance`
 */
export type Params = [
  address: Address,
  block: (Quantity | BlockTag | Hash),
]

/** Result for `eth_getBalance` */
export type Result = Quantity
