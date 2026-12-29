/**
 * @fileoverview eth_getProof JSON-RPC method
 */

/**
 * Returns the merkle proof for a given account and optionally some storage keys.
 *
 * @typedef {import('../../JsonRpc.js').JsonRpcParams<'eth_getProof'>} Params
 * @typedef {import('../../JsonRpc.js').JsonRpcResult<'eth_getProof'>} Result
 */

/** The JSON-RPC method name */
export const method = 'eth_getProof'
