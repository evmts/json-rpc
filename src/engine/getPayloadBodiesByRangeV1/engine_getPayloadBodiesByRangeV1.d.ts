import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'engine_getPayloadBodiesByRangeV1'

/**
 * Given a range of block numbers returns bodies of the corresponding execution payloads
 *
 * Positional parameters for `engine_getPayloadBodiesByRangeV1`
 */
export type Params = [
  startingBlockNumber: Uint64,
  numberOfBlocksToReturn: Uint64,
]

/** Result for `engine_getPayloadBodiesByRangeV1` */
export type Result = Array<{
  /** Transactions */
  transactions: Array<Hex>
  /** Withdrawals */
  withdrawals?: Array<{
    /** Withdrawal index */
    index: Uint64
    /** Validator index */
    validatorIndex: Uint64
    /** Withdrawal address */
    address: Address
    /** Withdrawal amount */
    amount: Uint64
  }> | null
}>
