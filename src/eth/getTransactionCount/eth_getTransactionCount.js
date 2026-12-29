/**
 * @fileoverview eth_getTransactionCount JSON-RPC method
 */

/**
 * Returns the nonce of an account in the state. NOTE: The name eth_getTransactionCount reflects the historical fact that an account's nonce and sent transaction count were the same. After the Pectra fork, with the inclusion of EIP-7702, this is no longer true.
 *
 * @typedef {import('../../JsonRpc.js').JsonRpcParams<'eth_getTransactionCount'>} Params
 * @typedef {import('../../JsonRpc.js').JsonRpcResult<'eth_getTransactionCount'>} Result
 */

/** The JSON-RPC method name */
export const method = 'eth_getTransactionCount'
