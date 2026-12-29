/**
 * @fileoverview eth_getFilterLogs JSON-RPC method
 */

/**
 * Returns an array of all logs matching the filter with the given ID (created using `eth_newFilter`).
 *
 * @typedef {import('../../JsonRpc.js').JsonRpcParams<'eth_getFilterLogs'>} Params
 * @typedef {import('../../JsonRpc.js').JsonRpcResult<'eth_getFilterLogs'>} Result
 */

/** The JSON-RPC method name */
export const method = 'eth_getFilterLogs'
