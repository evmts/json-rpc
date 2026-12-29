import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_newPendingTransactionFilter'

/**
 * Creates a filter in the node, allowing for later polling. Registers client interest in new transactions, and returns an identifier.
 *
 * Positional parameters for `eth_newPendingTransactionFilter`
 */
export type Params = []

/** Result for `eth_newPendingTransactionFilter` */
export type Result = Quantity
