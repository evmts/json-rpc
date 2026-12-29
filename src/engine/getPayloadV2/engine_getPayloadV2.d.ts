import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'engine_getPayloadV2'

/**
 * Obtains execution payload from payload build process
 *
 * Positional parameters for `engine_getPayloadV2`
 */
export type Params = [
  payloadId: Hex,
]

/** Result for `engine_getPayloadV2` */
export type Result = {
  /** Execution payload */
  executionPayload: ({
    /** Parent block hash */
    parentHash: Hash
    /** Recipient of transaction priority fees */
    feeRecipient: Address
    /** State root */
    stateRoot: Hash
    /** Receipts root */
    receiptsRoot: Hash
    /** Bloom filter */
    logsBloom: Hex
    /** Previous randao value */
    prevRandao: Hash
    /** Block number */
    blockNumber: Uint64
    /** Gas limit */
    gasLimit: Uint64
    /** Gas used */
    gasUsed: Uint64
    /** Timestamp */
    timestamp: Uint64
    /** Extra data */
    extraData: Hex
    /** Base fee per gas */
    baseFeePerGas: Uint256
    /** Block hash */
    blockHash: Hash
    /** Transactions */
    transactions: Array<Hex>
  } | {
    /** Parent block hash */
    parentHash: Hash
    /** Recipient of transaction priority fees */
    feeRecipient: Address
    /** State root */
    stateRoot: Hash
    /** Receipts root */
    receiptsRoot: Hash
    /** Bloom filter */
    logsBloom: Hex
    /** Previous randao value */
    prevRandao: Hash
    /** Block number */
    blockNumber: Uint64
    /** Gas limit */
    gasLimit: Uint64
    /** Gas used */
    gasUsed: Uint64
    /** Timestamp */
    timestamp: Uint64
    /** Extra data */
    extraData: Hex
    /** Base fee per gas */
    baseFeePerGas: Uint256
    /** Block hash */
    blockHash: Hash
    /** Transactions */
    transactions: Array<Hex>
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
  })
  /** Expected fee value */
  blockValue: Uint256
}
