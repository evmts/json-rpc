import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_getStorageAt'

/**
 * Returns the value from a storage position at a given address.
 *
 * Positional parameters for `eth_getStorageAt`
 */
export type Params = [
  address: Address,
  storageSlot: Hex,
  block: (Quantity | BlockTag | Hash),
]

/** Result for `eth_getStorageAt` */
export type Result = Hex
