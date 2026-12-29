import type { Address, BlockTag, Hash, Hex, Quantity, Uint64, Uint256 } from '../../types/index.js'

/** The JSON-RPC method name */
export declare const method: 'engine_exchangeTransitionConfigurationV1'

/**
 * Exchanges transition configuration
 *
 * Positional parameters for `engine_exchangeTransitionConfigurationV1`
 */
export type Params = [
  consensusClientConfiguration: {
    /** Terminal total difficulty */
    terminalTotalDifficulty: Uint256
    /** Terminal block hash */
    terminalBlockHash: Hash
    /** Terminal block number */
    terminalBlockNumber: Uint64
  },
]

/** Result for `engine_exchangeTransitionConfigurationV1` */
export type Result = {
  /** Terminal total difficulty */
  terminalTotalDifficulty: Uint256
  /** Terminal block hash */
  terminalBlockHash: Hash
  /** Terminal block number */
  terminalBlockNumber: Uint64
}
