import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'engine_forkchoiceUpdatedV3'

/**
 * Updates the forkchoice state
 *
 * Positional parameters for `engine_forkchoiceUpdatedV3`
 */
export type Params = [
  forkchoiceState: {
    /** Head block hash */
    headBlockHash: Hash
    /** Safe block hash */
    safeBlockHash: Hash
    /** Finalized block hash */
    finalizedBlockHash: Hash
  },
  payloadAttributes?: {
    /** Timestamp */
    timestamp: Uint64
    /** Previous randao value */
    prevRandao: Hash
    /** Suggested fee recipient */
    suggestedFeeRecipient: Address
    /** Withdrawals */
    withdrawals: Array<{
      /** Withdrawal index */
      index: Uint64
      /** Validator index */
      validatorIndex: Uint64
      /** Withdrawal address */
      address: Address
      /** Withdrawal amount */
      amount: Uint64
    }>
    /** Parent beacon block root */
    parentBeaconBlockRoot: Hash
  },
]

/** Result for `engine_forkchoiceUpdatedV3` */
export type Result = {
  /** Payload status */
  payloadStatus: {
    /** Payload validation status */
    status: ("VALID" | "INVALID" | "SYNCING")
    /** The hash of the most recent valid block */
    latestValidHash?: Hash
    /** Validation error message */
    validationError?: string
  }
  /** Payload id */
  payloadId?: Hex
}
