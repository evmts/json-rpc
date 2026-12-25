/**
 * @fileoverview Hex-encoded string type definition
 *
 * Declared here rather than imported, so that the emitted declarations never depend on
 * another package resolving. An unresolved import would turn every branded type into `any`.
 */

/**
 * Hex-encoded string with 0x prefix.
 *
 * This is the base type for all hex-encoded values in the Ethereum JSON-RPC API.
 *
 * @typedef {`0x${string}`} Hex
 */

export {}
