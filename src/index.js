/**
 * @fileoverview @tevm/json-rpc - Ethereum JSON-RPC Type Generator
 *
 * Type-safe JavaScript code generated from the official Ethereum JSON-RPC specification.
 * All exports are tree-shakable - import only what you need.
 *
 * @example
 * ```javascript
 * // Import specific method types
 * import { eth_getBalance } from '@tevm/json-rpc'
 *
 * // Import by namespace
 * import { EthMethod, EthParams, EthResult } from '@tevm/json-rpc'
 *
 * // Import primitive types
 * import { types } from '@tevm/json-rpc'
 * ```
 */

export * from './JsonRpc.js'

/**
 * @typedef {import('./types/index.js').Hex} Hex
 * @typedef {import('./types/index.js').Address} Address
 * @typedef {import('./types/index.js').Hash} Hash
 * @typedef {import('./types/index.js').Quantity} Quantity
 * @typedef {import('./types/index.js').BlockTag} BlockTag
 * @typedef {import('./types/index.js').BlockSpec} BlockSpec
 */
