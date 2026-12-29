import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'debug_getRawBlock'

/**
 * Returns an RLP-encoded block.
 *
 * Positional parameters for `debug_getRawBlock`
 */
export type Params = [
  block: (Quantity | BlockTag),
]

/** Result for `debug_getRawBlock` */
export type Result = Hex
