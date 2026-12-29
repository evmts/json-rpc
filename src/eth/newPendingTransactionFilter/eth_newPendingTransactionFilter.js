/**
 * @fileoverview eth_newPendingTransactionFilter JSON-RPC method
 */

/**
 * Creates a filter in the node, allowing for later polling. Registers client interest in new transactions, and returns an identifier.
 *
 * @typedef {import('../../JsonRpc.js').JsonRpcParams<'eth_newPendingTransactionFilter'>} Params
 * @typedef {import('../../JsonRpc.js').JsonRpcResult<'eth_newPendingTransactionFilter'>} Result
 */

/** The JSON-RPC method name */
export const method = 'eth_newPendingTransactionFilter'
