import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_getProof'

/**
 * Returns the merkle proof for a given account and optionally some storage keys.
 *
 * Positional parameters for `eth_getProof`
 */
export type Params = [
  address: Address,
  storageKeys: Array<Hex>,
  block: (Quantity | BlockTag | Hash),
]

/** Result for `eth_getProof` */
export type Result = {
  /** address */
  address: Address
  /** accountProof */
  accountProof: Array<Hex>
  /** balance */
  balance: Uint256
  /** codeHash */
  codeHash: Hash
  /** nonce */
  nonce: Uint64
  /** storageHash */
  storageHash: Hash
  /** Storage proofs */
  storageProof: Array<{
    /** key */
    key: Hex
    /** value */
    value: Uint256
    /** proof */
    proof: Array<Hex>
  }>
}
