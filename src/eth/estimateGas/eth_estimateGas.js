/**
 * @fileoverview eth_estimateGas JSON-RPC method
 */

/**
 * Generates and returns an estimate of how much gas is necessary to allow the transaction to complete.
 *
 * @typedef {import('../../JsonRpc.js').JsonRpcParams<'eth_estimateGas'>} Params
 * @typedef {import('../../JsonRpc.js').JsonRpcResult<'eth_estimateGas'>} Result
 */

/** The JSON-RPC method name */
export const method = 'eth_estimateGas'
