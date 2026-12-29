import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'debug_getRawReceipts'

/**
 * Returns an array of EIP-2718 binary-encoded receipts.
 *
 * Positional parameters for `debug_getRawReceipts`
 */
export type Params = [
  block: (Quantity | BlockTag),
]

/** Result for `debug_getRawReceipts` */
export type Result = Array<Hex>
