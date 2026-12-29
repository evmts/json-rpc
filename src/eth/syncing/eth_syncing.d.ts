import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_syncing'

/**
 * Returns an object with data about the sync status or false.
 *
 * Positional parameters for `eth_syncing`
 */
export type Params = []

/** Result for `eth_syncing` */
export type Result = ({
  /** Starting block */
  startingBlock?: Quantity
  /** Current block */
  currentBlock?: Quantity
  /** Highest block */
  highestBlock?: Quantity
} | boolean)
