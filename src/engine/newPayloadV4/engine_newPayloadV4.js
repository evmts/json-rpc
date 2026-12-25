/**
 * @fileoverview engine_newPayloadV4 JSON-RPC method
 */

/**
 * @typedef {import('../../types/index.js').Address} Address
 * @typedef {import('../../types/index.js').Hash} Hash
 * @typedef {import('../../types/index.js').Quantity} Quantity
 * @typedef {import('../../types/index.js').BlockTag} BlockTag
 * @typedef {import('../../types/index.js').BlockSpec} BlockSpec
 */

/**
 * Runs execution payload validation
 *
 * @example
 * Execution payload: ...
 * Expected blob versioned hashes: ...
 * Root of the parent beacon block: "0x169630f535b4a41330164c6e5c92b1224c0c407f582d407d0ac3d206cd32fd52"
 * Execution requests: ...
 * Result: ...
 *
 * Implements the `engine_newPayloadV4` JSON-RPC method.
 */

/** The JSON-RPC method name */
export const method = 'engine_newPayloadV4'

/**
 * Parameters for `engine_newPayloadV4`
 *
 * @typedef {Object} Params
 * @property {Quantity} executionPayload - Execution payload object V3
 * @property {Quantity} expectedBlobVersionedHashes
 * @property {Hash} rootOfTheParentBeaconBlock - 32 byte hex value
 * @property {Quantity} executionRequests
 */

export {}
/**
 * Result for `engine_newPayloadV4`
 *
 * Payload status object deprecating INVALID_BLOCK_HASH status
 *
 * @typedef {Quantity} Result
 */
