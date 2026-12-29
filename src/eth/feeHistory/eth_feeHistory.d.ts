import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_feeHistory'

/**
 * Transaction fee history
 *
 * Positional parameters for `eth_feeHistory`
 */
export type Params = [
  blockCount: Quantity,
  newestBlock: (Quantity | BlockTag),
  rewardPercentiles: Array<number>,
]

/** Result for `eth_feeHistory` */
export type Result = {
  /** oldestBlock */
  oldestBlock: Quantity
  /** baseFeePerGasArray */
  baseFeePerGas: Array<Quantity>
  /** baseFeePerBlobGasArray */
  baseFeePerBlobGas?: Array<Quantity>
  /** gasUsedRatio */
  gasUsedRatio: Array<number>
  /** blobGasUsedRatio */
  blobGasUsedRatio?: Array<number>
  /** rewardArray */
  reward?: Array<Array<Quantity>>
}
