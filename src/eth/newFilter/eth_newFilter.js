/**
 * @fileoverview eth_newFilter JSON-RPC method
 */

/**
 * Install a log filter in the server, allowing for later polling. Registers client interest in logs matching the filter, and returns an identifier.
 *
 * @typedef {import('../../JsonRpc.js').JsonRpcParams<'eth_newFilter'>} Params
 * @typedef {import('../../JsonRpc.js').JsonRpcResult<'eth_newFilter'>} Result
 */

/** The JSON-RPC method name */
export const method = 'eth_newFilter'
