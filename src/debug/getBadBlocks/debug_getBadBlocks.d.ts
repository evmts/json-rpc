import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'debug_getBadBlocks'

/**
 * Returns an array of recent bad blocks that the client has seen on the network.
 *
 * Positional parameters for `debug_getBadBlocks`
 */
export type Params = []

/** Result for `debug_getBadBlocks` */
export type Result = Array<{
  /** Block */
  block: {
    /** Hash */
    hash: Hash
    /** Parent block hash */
    parentHash: Hash
    /** Ommers hash */
    sha3Uncles: Hash
    /** Coinbase */
    miner: Address
    /** State root */
    stateRoot: Hash
    /** Transactions root */
    transactionsRoot: Hash
    /** Receipts root */
    receiptsRoot: Hash
    /** Bloom filter */
    logsBloom: Hex
    /** Difficulty */
    difficulty?: Quantity
    /** Number */
    number: Quantity
    /** Gas limit */
    gasLimit: Quantity
    /** Gas used */
    gasUsed: Quantity
    /** Timestamp */
    timestamp: Quantity
    /** Extra data */
    extraData: Hex
    /** Mix hash */
    mixHash: Hash
    /** Nonce */
    nonce: Hex
    /** Base fee per gas */
    baseFeePerGas?: Quantity
    /** Withdrawals root */
    withdrawalsRoot?: Hash
    /** Blob gas used */
    blobGasUsed?: Quantity
    /** Excess blob gas */
    excessBlobGas?: Quantity
    /** Parent Beacon Block Root */
    parentBeaconBlockRoot?: Hash
    /** Block size */
    size: Quantity
    transactions: (Array<Hash> | Array<{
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
    })>)
    /** Withdrawals */
    withdrawals?: Array<{
      /** index of withdrawal */
      index: Uint64
      /** index of validator that generated withdrawal */
      validatorIndex: Uint64
      /** recipient address for withdrawal value */
      address: Address
      /** value contained in withdrawal */
      amount: Uint256
    }>
    /** Uncles */
    uncles: Array<Hash>
    /** EIP-7685 requests hash */
    requestsHash?: Hash
  }
  /** Hash */
  hash: Hash
  /** RLP */
  rlp: Hex
}>
