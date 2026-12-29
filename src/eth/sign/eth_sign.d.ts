import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_sign'

/**
 * Returns an EIP-191 signature over the provided data.
 *
 * Positional parameters for `eth_sign`
 */
export type Params = [
  address: Address,
  message: Hex,
]

/** Result for `eth_sign` */
export type Result = Hex
