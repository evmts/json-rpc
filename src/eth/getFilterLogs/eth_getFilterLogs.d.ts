import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_getFilterLogs'

/**
 * Returns an array of all logs matching the filter with the given ID (created using `eth_newFilter`).
 *
 * Positional parameters for `eth_getFilterLogs`
 */
export type Params = [
  filterIdentifier: Quantity,
]

/** Result for `eth_getFilterLogs` */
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
