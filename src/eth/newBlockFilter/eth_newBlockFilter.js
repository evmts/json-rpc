/**
 * @fileoverview eth_newBlockFilter JSON-RPC method
 */

/**
 * Creates a filter in the node, allowing for later polling. Registers client interest in new blocks, and returns an identifier.
 *
 * @typedef {import('../../JsonRpc.js').JsonRpcParams<'eth_newBlockFilter'>} Params
 * @typedef {import('../../JsonRpc.js').JsonRpcResult<'eth_newBlockFilter'>} Result
 */

/** The JSON-RPC method name */
export const method = 'eth_newBlockFilter'
