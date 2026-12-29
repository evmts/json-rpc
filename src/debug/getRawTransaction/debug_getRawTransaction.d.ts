import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'debug_getRawTransaction'

/**
 * Returns an array of EIP-2718 binary-encoded transactions.
 *
 * Positional parameters for `debug_getRawTransaction`
 */
export type Params = [
  transactionHash: Hash,
]

/** Result for `debug_getRawTransaction` */
export type Result = Hex
