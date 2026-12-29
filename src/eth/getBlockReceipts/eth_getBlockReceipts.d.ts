import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_getBlockReceipts'

/**
 * Returns the receipts of a block by number or hash.
 *
 * Positional parameters for `eth_getBlockReceipts`
 */
export type Params = [
  block: (Quantity | BlockTag | Hash),
]

/** Result for `eth_getBlockReceipts` */
export type Result = (null | Array<{
  /** type */
  type?: Hex
  /** transaction hash */
  transactionHash: Hash
  /** transaction index */
  transactionIndex: Quantity
  /** block hash */
  blockHash: Hash
  /** block number */
  blockNumber: Quantity
  /** from */
  from: Address
  /** to */
  to?: (null | Address)
  /** cumulative gas used */
  cumulativeGasUsed: Quantity
  /** gas used */
  gasUsed: Quantity
  /** blob gas used */
  blobGasUsed?: Quantity
  /** contract address */
  contractAddress?: (Address | null)
  /** logs */
  logs: Array<{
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
  }>
  /** logs bloom */
  logsBloom: Hex
  /** state root */
  root?: Hash
  /** status */
  status?: Quantity
  /** effective gas price */
  effectiveGasPrice: Quantity
  /** blob gas price */
  blobGasPrice?: Quantity
}>)
