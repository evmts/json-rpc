import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'engine_getBlobsV2'

/**
 * Fetch blobs from the blob mempool
 *
 * Positional parameters for `engine_getBlobsV2`
 */
export type Params = [
  blobVersionedHashes: Array<Hash>,
]

/** Result for `engine_getBlobsV2` */
export type Result = Array<{
  /** Blob */
  blob: Hex
  /** Cell Proofs */
  proofs: Array<Hex>
}>
