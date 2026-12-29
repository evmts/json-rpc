import * as debug_getBadBlocks from './getBadBlocks/debug_getBadBlocks.js'
import * as debug_getRawBlock from './getRawBlock/debug_getRawBlock.js'
import * as debug_getRawHeader from './getRawHeader/debug_getRawHeader.js'
import * as debug_getRawReceipts from './getRawReceipts/debug_getRawReceipts.js'
import * as debug_getRawTransaction from './getRawTransaction/debug_getRawTransaction.js'

/** Method name enum - provides string literals for each method */
export declare const DebugMethod: {
  readonly debug_getBadBlocks: 'debug_getBadBlocks'
  readonly debug_getRawBlock: 'debug_getRawBlock'
  readonly debug_getRawHeader: 'debug_getRawHeader'
  readonly debug_getRawReceipts: 'debug_getRawReceipts'
  readonly debug_getRawTransaction: 'debug_getRawTransaction'
}

export type DebugMethod = keyof DebugSchema

/** Maps each debug method name to its positional params and its result */
export interface DebugSchema {
  debug_getBadBlocks: { params: debug_getBadBlocks.Params; result: debug_getBadBlocks.Result }
  debug_getRawBlock: { params: debug_getRawBlock.Params; result: debug_getRawBlock.Result }
  debug_getRawHeader: { params: debug_getRawHeader.Params; result: debug_getRawHeader.Result }
  debug_getRawReceipts: { params: debug_getRawReceipts.Params; result: debug_getRawReceipts.Result }
  debug_getRawTransaction: { params: debug_getRawTransaction.Params; result: debug_getRawTransaction.Result }
}

export type DebugParams<M extends DebugMethod> = DebugSchema[M]['params']
export type DebugResult<M extends DebugMethod> = DebugSchema[M]['result']

export {
  debug_getBadBlocks,
  debug_getRawBlock,
  debug_getRawHeader,
  debug_getRawReceipts,
  debug_getRawTransaction,
}
