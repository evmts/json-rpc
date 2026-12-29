/**
 * @fileoverview eth_simulateV1 JSON-RPC method
 */

/**
 * Executes a sequence of message calls building on each other's state without creating transactions on the block chain, optionally overriding block and state data
 *
 * @typedef {import('../../JsonRpc.js').JsonRpcParams<'eth_simulateV1'>} Params
 * @typedef {import('../../JsonRpc.js').JsonRpcResult<'eth_simulateV1'>} Result
 */

/** The JSON-RPC method name */
export const method = 'eth_simulateV1'
