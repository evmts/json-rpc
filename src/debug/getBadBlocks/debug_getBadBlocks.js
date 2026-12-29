/**
 * @fileoverview debug_getBadBlocks JSON-RPC method
 */

/**
 * Returns an array of recent bad blocks that the client has seen on the network.
 *
 * @typedef {import('../../JsonRpc.js').JsonRpcParams<'debug_getBadBlocks'>} Params
 * @typedef {import('../../JsonRpc.js').JsonRpcResult<'debug_getBadBlocks'>} Result
 */

/** The JSON-RPC method name */
export const method = 'debug_getBadBlocks'
