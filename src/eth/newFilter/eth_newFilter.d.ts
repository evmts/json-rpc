import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'eth_newFilter'

/**
 * Install a log filter in the server, allowing for later polling. Registers client interest in logs matching the filter, and returns an identifier.
 *
 * Positional parameters for `eth_newFilter`
 */
export type Params = [
  filter: {
    /** from block */
    fromBlock?: Quantity
    /** to block */
    toBlock?: Quantity
    /** Address(es) */
    address?: (null | Address | Array<Address>)
    /** Topics */
    topics?: (null | Array<(Hash | Array<Hash>)>)
  },
]

/** Result for `eth_newFilter` */
export type Result = Quantity
