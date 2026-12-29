import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'engine_getPayloadBodiesByHashV1'

/**
 * Given block hashes returns bodies of the corresponding execution payloads
 *
 * Positional parameters for `engine_getPayloadBodiesByHashV1`
 */
export type Params = [
  arrayOfBlockHashes: Array<Hash>,
]

/** Result for `engine_getPayloadBodiesByHashV1` */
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
