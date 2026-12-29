import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_getTransactionByBlockNumberAndIndex'

/**
 * Returns information about a transaction by block number and transaction index position.
 *
 * Positional parameters for `eth_getTransactionByBlockNumberAndIndex`
 */
export type Params = [
  block: (Quantity | BlockTag),
  transactionIndex: Quantity,
]

/** Result for `eth_getTransactionByBlockNumberAndIndex` */
export type Result = (null | {
  /** block hash */
  blockHash: Hash
  /** block number */
  blockNumber: Quantity
  /** from address */
  from: Address
  /** transaction hash */
  hash: Hash
  /** transaction index */
  transactionIndex: Quantity
} & ({
  /** type */
  type: '0x4'
  /** nonce */
  nonce: Quantity
  /** to address */
  to: Address
  /** gas limit */
  gas: Quantity
  /** value */
  value: Quantity
  /** input data */
  input: Hex
  /** max priority fee per gas */
  maxPriorityFeePerGas: Quantity
  /** max fee per gas */
  maxFeePerGas: Quantity
  /** gas price */
  gasPrice?: Quantity
  /** accessList */
  accessList: Array<{
    /** hex encoded address */
    address: Address
    storageKeys: Array<Hash>
  }>
  /** chainId */
  chainId: Quantity
  /** authorizationList */
  authorizationList: Array<{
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
  /** yParity */
  yParity: Hex
  /** v */
  v?: Hex
  /** r */
  r: Quantity
  /** s */
  s: Quantity
} | {
  /** type */
  type: '0x3'
  /** nonce */
  nonce: Quantity
  /** to address */
  to: Address
  /** gas limit */
  gas: Quantity
  /** value */
  value: Quantity
  /** input data */
  input: Hex
  /** max priority fee per gas */
  maxPriorityFeePerGas: Quantity
  /** max fee per gas */
  maxFeePerGas: Quantity
  /** max fee per blob gas */
  maxFeePerBlobGas: Quantity
  /** gas price */
  gasPrice?: Quantity
  /** accessList */
  accessList: Array<{
    /** hex encoded address */
    address: Address
    storageKeys: Array<Hash>
  }>
  /** blobVersionedHashes */
  blobVersionedHashes: Array<Hash>
  /** chainId */
  chainId: Quantity
  /** yParity */
  yParity: Hex
  /** v */
  v?: Hex
  /** r */
  r: Quantity
  /** s */
  s: Quantity
} | {
  /** type */
  type: '0x2'
  /** nonce */
  nonce: Quantity
  /** to address */
  to?: (null | Address)
  /** gas limit */
  gas: Quantity
  /** value */
  value: Quantity
  /** input data */
  input: Hex
  /** max priority fee per gas */
  maxPriorityFeePerGas: Quantity
  /** max fee per gas */
  maxFeePerGas: Quantity
  /** gas price */
  gasPrice: Quantity
  /** accessList */
  accessList: Array<{
    /** hex encoded address */
    address: Address
    storageKeys: Array<Hash>
  }>
  /** chainId */
  chainId: Quantity
  /** yParity */
  yParity: Hex
  /** v */
  v?: Hex
  /** r */
  r: Quantity
  /** s */
  s: Quantity
} | {
  /** type */
  type: '0x1'
  /** nonce */
  nonce: Quantity
  /** to address */
  to?: (null | Address)
  /** gas limit */
  gas: Quantity
  /** value */
  value: Quantity
  /** input data */
  input: Hex
  /** gas price */
  gasPrice: Quantity
  /** accessList */
  accessList: Array<{
    /** hex encoded address */
    address: Address
    storageKeys: Array<Hash>
  }>
  /** chainId */
  chainId: Quantity
  /** yParity */
  yParity: Hex
  /** v */
  v?: Hex
  /** r */
  r: Quantity
  /** s */
  s: Quantity
} | {
  /** type */
  type: '0x0'
  /** nonce */
  nonce: Quantity
  /** to address */
  to?: (null | Address)
  /** gas limit */
  gas: Quantity
  /** value */
  value: Quantity
  /** input data */
  input: Hex
  /** gas price */
  gasPrice: Quantity
  /** chainId */
  chainId?: Quantity
  /** v */
  v: Quantity
  /** r */
  r: Quantity
  /** s */
  s: Quantity
}))
