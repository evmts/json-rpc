/**
 * @fileoverview eth_getBlockTransactionCountByHash JSON-RPC method
 */

/**
 * Returns the number of transactions in a block from a block matching the given block hash.
 *
 * @typedef {import('../../JsonRpc.js').JsonRpcParams<'eth_getBlockTransactionCountByHash'>} Params
 * @typedef {import('../../JsonRpc.js').JsonRpcResult<'eth_getBlockTransactionCountByHash'>} Result
 */

/** The JSON-RPC method name */
export const method = 'eth_getBlockTransactionCountByHash'
