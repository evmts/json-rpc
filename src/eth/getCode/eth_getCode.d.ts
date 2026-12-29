import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_getCode'

/**
 * Returns code at a given address.
 *
 * Positional parameters for `eth_getCode`
 */
export type Params = [
  address: Address,
  block: (Quantity | BlockTag | Hash),
]

/** Result for `eth_getCode` */
export type Result = Hex
