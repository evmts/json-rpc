import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'engine_forkchoiceUpdatedV1'

/**
 * Updates the forkchoice state
 *
 * Positional parameters for `engine_forkchoiceUpdatedV1`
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
  },
]

/** Result for `engine_forkchoiceUpdatedV1` */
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
