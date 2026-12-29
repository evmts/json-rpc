import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'debug_getRawHeader'

/**
 * Returns an RLP-encoded header.
 *
 * Positional parameters for `debug_getRawHeader`
 */
export type Params = [
  block: (Quantity | BlockTag),
]

/** Result for `debug_getRawHeader` */
export type Result = Hex
