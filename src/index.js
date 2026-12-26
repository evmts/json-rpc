/**
 * @fileoverview @tevm/json-rpc - Ethereum JSON-RPC Type Generator
 *
 * Type-safe JavaScript code generated from the official Ethereum JSON-RPC specification.
 * All exports are tree-shakable - import only what you need.
 *
 * @example
 * ```javascript
 * // Import a method module
 * import { eth_getBalance } from '@tevm/json-rpc'
 *
 * // Import by namespace
 * import { EthMethod } from '@tevm/json-rpc'
 *
 * // Import primitive types
 * import { types } from '@tevm/json-rpc'
 * const params = [types.Address('0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb0'), 'latest']
 * console.log(eth_getBalance.method === EthMethod.eth_getBalance, params)
 * ```
 */

export * from './JsonRpc.js'
