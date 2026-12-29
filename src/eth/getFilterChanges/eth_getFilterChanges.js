/**
 * @fileoverview eth_getFilterChanges JSON-RPC method
 */

/**
 * Polling method for the filter with the given ID (created using `eth_newFilter`). Returns an array of logs, block hashes, or transaction hashes since last poll, depending on the installed filter.
 *
 * @typedef {import('../../JsonRpc.js').JsonRpcParams<'eth_getFilterChanges'>} Params
 * @typedef {import('../../JsonRpc.js').JsonRpcResult<'eth_getFilterChanges'>} Result
 */

/** The JSON-RPC method name */
export const method = 'eth_getFilterChanges'
