import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_getFilterChanges'

/**
 * Polling method for the filter with the given ID (created using `eth_newFilter`). Returns an array of logs, block hashes, or transaction hashes since last poll, depending on the installed filter.
 *
 * Positional parameters for `eth_getFilterChanges`
 */
export type Params = [
  filterIdentifier: Quantity,
]

/** Result for `eth_getFilterChanges` */
export type Result = (Array<Hash> | Array<{
  /** removed */
  removed?: boolean
  /** log index */
  logIndex?: Quantity
  /** transaction index */
  transactionIndex?: Quantity
  /** transaction hash */
  transactionHash: Hash
  /** block hash */
  blockHash?: Hash
  /** block number */
  blockNumber?: Quantity
  /** block timestamp */
  blockTimestamp?: Quantity
  /** address */
  address?: Address
  /** data */
  data?: Hex
  /** topics */
  topics?: Array<Hash>
}>)
