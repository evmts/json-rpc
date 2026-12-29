import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_uninstallFilter'

/**
 * Uninstalls a filter with given id.
 *
 * Positional parameters for `eth_uninstallFilter`
 */
export type Params = [
  filterIdentifier: Quantity,
]

/** Result for `eth_uninstallFilter` */
export type Result = boolean
