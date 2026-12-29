import * as engine_exchangeCapabilities from './exchangeCapabilities/engine_exchangeCapabilities.js'
import * as engine_exchangeTransitionConfigurationV1 from './exchangeTransitionConfigurationV1/engine_exchangeTransitionConfigurationV1.js'
import * as engine_forkchoiceUpdatedV1 from './forkchoiceUpdatedV1/engine_forkchoiceUpdatedV1.js'
import * as engine_forkchoiceUpdatedV2 from './forkchoiceUpdatedV2/engine_forkchoiceUpdatedV2.js'
import * as engine_forkchoiceUpdatedV3 from './forkchoiceUpdatedV3/engine_forkchoiceUpdatedV3.js'
import * as engine_getBlobsV1 from './getBlobsV1/engine_getBlobsV1.js'
import * as engine_getBlobsV2 from './getBlobsV2/engine_getBlobsV2.js'
import * as engine_getPayloadBodiesByHashV1 from './getPayloadBodiesByHashV1/engine_getPayloadBodiesByHashV1.js'
import * as engine_getPayloadBodiesByRangeV1 from './getPayloadBodiesByRangeV1/engine_getPayloadBodiesByRangeV1.js'
import * as engine_getPayloadV1 from './getPayloadV1/engine_getPayloadV1.js'
import * as engine_getPayloadV2 from './getPayloadV2/engine_getPayloadV2.js'
import * as engine_getPayloadV3 from './getPayloadV3/engine_getPayloadV3.js'
import * as engine_getPayloadV4 from './getPayloadV4/engine_getPayloadV4.js'
import * as engine_getPayloadV5 from './getPayloadV5/engine_getPayloadV5.js'
import * as engine_getPayloadV6 from './getPayloadV6/engine_getPayloadV6.js'
import * as engine_newPayloadV1 from './newPayloadV1/engine_newPayloadV1.js'
import * as engine_newPayloadV2 from './newPayloadV2/engine_newPayloadV2.js'
import * as engine_newPayloadV3 from './newPayloadV3/engine_newPayloadV3.js'
import * as engine_newPayloadV4 from './newPayloadV4/engine_newPayloadV4.js'
import * as engine_newPayloadV5 from './newPayloadV5/engine_newPayloadV5.js'

/** Method name enum - provides string literals for each method */
export declare const EngineMethod: {
  readonly engine_exchangeCapabilities: 'engine_exchangeCapabilities'
  readonly engine_exchangeTransitionConfigurationV1: 'engine_exchangeTransitionConfigurationV1'
  readonly engine_forkchoiceUpdatedV1: 'engine_forkchoiceUpdatedV1'
  readonly engine_forkchoiceUpdatedV2: 'engine_forkchoiceUpdatedV2'
  readonly engine_forkchoiceUpdatedV3: 'engine_forkchoiceUpdatedV3'
  readonly engine_getBlobsV1: 'engine_getBlobsV1'
  readonly engine_getBlobsV2: 'engine_getBlobsV2'
  readonly engine_getPayloadBodiesByHashV1: 'engine_getPayloadBodiesByHashV1'
  readonly engine_getPayloadBodiesByRangeV1: 'engine_getPayloadBodiesByRangeV1'
  readonly engine_getPayloadV1: 'engine_getPayloadV1'
  readonly engine_getPayloadV2: 'engine_getPayloadV2'
  readonly engine_getPayloadV3: 'engine_getPayloadV3'
  readonly engine_getPayloadV4: 'engine_getPayloadV4'
  readonly engine_getPayloadV5: 'engine_getPayloadV5'
  readonly engine_getPayloadV6: 'engine_getPayloadV6'
  readonly engine_newPayloadV1: 'engine_newPayloadV1'
  readonly engine_newPayloadV2: 'engine_newPayloadV2'
  readonly engine_newPayloadV3: 'engine_newPayloadV3'
  readonly engine_newPayloadV4: 'engine_newPayloadV4'
  readonly engine_newPayloadV5: 'engine_newPayloadV5'
}

export type EngineMethod = keyof EngineSchema

/** Maps each engine method name to its positional params and its result */
export interface EngineSchema {
  engine_exchangeCapabilities: { params: engine_exchangeCapabilities.Params; result: engine_exchangeCapabilities.Result }
  engine_exchangeTransitionConfigurationV1: { params: engine_exchangeTransitionConfigurationV1.Params; result: engine_exchangeTransitionConfigurationV1.Result }
  engine_forkchoiceUpdatedV1: { params: engine_forkchoiceUpdatedV1.Params; result: engine_forkchoiceUpdatedV1.Result }
  engine_forkchoiceUpdatedV2: { params: engine_forkchoiceUpdatedV2.Params; result: engine_forkchoiceUpdatedV2.Result }
  engine_forkchoiceUpdatedV3: { params: engine_forkchoiceUpdatedV3.Params; result: engine_forkchoiceUpdatedV3.Result }
  engine_getBlobsV1: { params: engine_getBlobsV1.Params; result: engine_getBlobsV1.Result }
  engine_getBlobsV2: { params: engine_getBlobsV2.Params; result: engine_getBlobsV2.Result }
  engine_getPayloadBodiesByHashV1: { params: engine_getPayloadBodiesByHashV1.Params; result: engine_getPayloadBodiesByHashV1.Result }
  engine_getPayloadBodiesByRangeV1: { params: engine_getPayloadBodiesByRangeV1.Params; result: engine_getPayloadBodiesByRangeV1.Result }
  engine_getPayloadV1: { params: engine_getPayloadV1.Params; result: engine_getPayloadV1.Result }
  engine_getPayloadV2: { params: engine_getPayloadV2.Params; result: engine_getPayloadV2.Result }
  engine_getPayloadV3: { params: engine_getPayloadV3.Params; result: engine_getPayloadV3.Result }
  engine_getPayloadV4: { params: engine_getPayloadV4.Params; result: engine_getPayloadV4.Result }
  engine_getPayloadV5: { params: engine_getPayloadV5.Params; result: engine_getPayloadV5.Result }
  engine_getPayloadV6: { params: engine_getPayloadV6.Params; result: engine_getPayloadV6.Result }
  engine_newPayloadV1: { params: engine_newPayloadV1.Params; result: engine_newPayloadV1.Result }
  engine_newPayloadV2: { params: engine_newPayloadV2.Params; result: engine_newPayloadV2.Result }
  engine_newPayloadV3: { params: engine_newPayloadV3.Params; result: engine_newPayloadV3.Result }
  engine_newPayloadV4: { params: engine_newPayloadV4.Params; result: engine_newPayloadV4.Result }
  engine_newPayloadV5: { params: engine_newPayloadV5.Params; result: engine_newPayloadV5.Result }
}

export type EngineParams<M extends EngineMethod> = EngineSchema[M]['params']
export type EngineResult<M extends EngineMethod> = EngineSchema[M]['result']

export {
  engine_exchangeCapabilities,
  engine_exchangeTransitionConfigurationV1,
  engine_forkchoiceUpdatedV1,
  engine_forkchoiceUpdatedV2,
  engine_forkchoiceUpdatedV3,
  engine_getBlobsV1,
  engine_getBlobsV2,
  engine_getPayloadBodiesByHashV1,
  engine_getPayloadBodiesByRangeV1,
  engine_getPayloadV1,
  engine_getPayloadV2,
  engine_getPayloadV3,
  engine_getPayloadV4,
  engine_getPayloadV5,
  engine_getPayloadV6,
  engine_newPayloadV1,
  engine_newPayloadV2,
  engine_newPayloadV3,
  engine_newPayloadV4,
  engine_newPayloadV5,
}
