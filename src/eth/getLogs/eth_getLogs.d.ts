import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_getLogs'

/**
 * Returns an array of all logs matching the specified filter.
 *
 * Positional parameters for `eth_getLogs`
 */
export type Params = [
  filter: {
    /** from block */
    fromBlock?: Quantity
    /** to block */
    toBlock?: Quantity
    /** Address(es) */
    address?: (null | Address | Array<Address>)
    /** Topics */
    topics?: (null | Array<(Hash | Array<Hash>)>)
  },
]

/** Result for `eth_getLogs` */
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
