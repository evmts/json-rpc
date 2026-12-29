import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_createAccessList'

/**
 * Generates an access list for a transaction.
 *
 * Positional parameters for `eth_createAccessList`
 */
export type Params = [
  transaction: {
    /** type */
    type?: Hex
    /** nonce */
    nonce?: Quantity
    /** to address */
    to?: (null | Address)
    /** from address */
    from?: Address
    /** gas limit */
    gas?: Quantity
    /** value */
    value?: Quantity
    /** input data */
    input?: Hex
    /** gas price */
    gasPrice?: Quantity
    /** max priority fee per gas */
    maxPriorityFeePerGas?: Quantity
    /** max fee per gas */
    maxFeePerGas?: Quantity
    /** max fee per blob gas */
    maxFeePerBlobGas?: Quantity
    /** accessList */
    accessList?: Array<{
      /** hex encoded address */
      address: Address
      storageKeys: Array<Hash>
    }>
    /** blobVersionedHashes */
    blobVersionedHashes?: Array<Hash>
    /** blobs */
    blobs?: Array<Hex>
    /** chainId */
    chainId?: Quantity
    /** authorizationList */
    authorizationList?: Array<{
      /** chainId */
      chainId: Quantity
      /** nonce */
      nonce: Quantity
      /** hex encoded address */
      address: Address
      /** yParity */
      yParity: Hex
      /** r */
      r: Uint256
      /** s */
      s: Uint256
    }>
  },
  block?: (Quantity | BlockTag),
]

/** Result for `eth_createAccessList` */
export type Result = {
  /** accessList */
  accessList?: Array<{
    /** hex encoded address */
    address: Address
    storageKeys: Array<Hash>
  }>
  /** error */
  error?: string
  /** Gas used */
  gasUsed?: Quantity
}
