import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'engine_getBlobsV1'

/**
 * Fetches blobs from the blob pool
 *
 * Positional parameters for `engine_getBlobsV1`
 */
export type Params = [
  blobVersionedHashes: Array<Hash>,
]

/** Result for `engine_getBlobsV1` */
export type Result = Array<{
  /** Blob */
  blob: Hex
  /** proof */
  proof: Hex
}>
