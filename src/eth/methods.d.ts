import * as eth_accounts from './accounts/eth_accounts.js'
import * as eth_blobBaseFee from './blobBaseFee/eth_blobBaseFee.js'
import * as eth_blockNumber from './blockNumber/eth_blockNumber.js'
import * as eth_call from './call/eth_call.js'
import * as eth_chainId from './chainId/eth_chainId.js'
import * as eth_coinbase from './coinbase/eth_coinbase.js'
import * as eth_createAccessList from './createAccessList/eth_createAccessList.js'
import * as eth_estimateGas from './estimateGas/eth_estimateGas.js'
import * as eth_feeHistory from './feeHistory/eth_feeHistory.js'
import * as eth_gasPrice from './gasPrice/eth_gasPrice.js'
import * as eth_getBalance from './getBalance/eth_getBalance.js'
import * as eth_getBlockByHash from './getBlockByHash/eth_getBlockByHash.js'
import * as eth_getBlockByNumber from './getBlockByNumber/eth_getBlockByNumber.js'
import * as eth_getBlockReceipts from './getBlockReceipts/eth_getBlockReceipts.js'
import * as eth_getBlockTransactionCountByHash from './getBlockTransactionCountByHash/eth_getBlockTransactionCountByHash.js'
import * as eth_getBlockTransactionCountByNumber from './getBlockTransactionCountByNumber/eth_getBlockTransactionCountByNumber.js'
import * as eth_getCode from './getCode/eth_getCode.js'
import * as eth_getFilterChanges from './getFilterChanges/eth_getFilterChanges.js'
import * as eth_getFilterLogs from './getFilterLogs/eth_getFilterLogs.js'
import * as eth_getLogs from './getLogs/eth_getLogs.js'
import * as eth_getProof from './getProof/eth_getProof.js'
import * as eth_getStorageAt from './getStorageAt/eth_getStorageAt.js'
import * as eth_getTransactionByBlockHashAndIndex from './getTransactionByBlockHashAndIndex/eth_getTransactionByBlockHashAndIndex.js'
import * as eth_getTransactionByBlockNumberAndIndex from './getTransactionByBlockNumberAndIndex/eth_getTransactionByBlockNumberAndIndex.js'
import * as eth_getTransactionByHash from './getTransactionByHash/eth_getTransactionByHash.js'
import * as eth_getTransactionCount from './getTransactionCount/eth_getTransactionCount.js'
import * as eth_getTransactionReceipt from './getTransactionReceipt/eth_getTransactionReceipt.js'
import * as eth_getUncleCountByBlockHash from './getUncleCountByBlockHash/eth_getUncleCountByBlockHash.js'
import * as eth_getUncleCountByBlockNumber from './getUncleCountByBlockNumber/eth_getUncleCountByBlockNumber.js'
import * as eth_maxPriorityFeePerGas from './maxPriorityFeePerGas/eth_maxPriorityFeePerGas.js'
import * as eth_newBlockFilter from './newBlockFilter/eth_newBlockFilter.js'
import * as eth_newFilter from './newFilter/eth_newFilter.js'
import * as eth_newPendingTransactionFilter from './newPendingTransactionFilter/eth_newPendingTransactionFilter.js'
import * as eth_sendRawTransaction from './sendRawTransaction/eth_sendRawTransaction.js'
import * as eth_sendTransaction from './sendTransaction/eth_sendTransaction.js'
import * as eth_sign from './sign/eth_sign.js'
import * as eth_signTransaction from './signTransaction/eth_signTransaction.js'
import * as eth_simulateV1 from './simulateV1/eth_simulateV1.js'
import * as eth_syncing from './syncing/eth_syncing.js'
import * as eth_uninstallFilter from './uninstallFilter/eth_uninstallFilter.js'

/** Method name enum - provides string literals for each method */
export declare const EthMethod: {
  readonly eth_accounts: 'eth_accounts'
  readonly eth_blobBaseFee: 'eth_blobBaseFee'
  readonly eth_blockNumber: 'eth_blockNumber'
  readonly eth_call: 'eth_call'
  readonly eth_chainId: 'eth_chainId'
  readonly eth_coinbase: 'eth_coinbase'
  readonly eth_createAccessList: 'eth_createAccessList'
  readonly eth_estimateGas: 'eth_estimateGas'
  readonly eth_feeHistory: 'eth_feeHistory'
  readonly eth_gasPrice: 'eth_gasPrice'
  readonly eth_getBalance: 'eth_getBalance'
  readonly eth_getBlockByHash: 'eth_getBlockByHash'
  readonly eth_getBlockByNumber: 'eth_getBlockByNumber'
  readonly eth_getBlockReceipts: 'eth_getBlockReceipts'
  readonly eth_getBlockTransactionCountByHash: 'eth_getBlockTransactionCountByHash'
  readonly eth_getBlockTransactionCountByNumber: 'eth_getBlockTransactionCountByNumber'
  readonly eth_getCode: 'eth_getCode'
  readonly eth_getFilterChanges: 'eth_getFilterChanges'
  readonly eth_getFilterLogs: 'eth_getFilterLogs'
  readonly eth_getLogs: 'eth_getLogs'
  readonly eth_getProof: 'eth_getProof'
  readonly eth_getStorageAt: 'eth_getStorageAt'
  readonly eth_getTransactionByBlockHashAndIndex: 'eth_getTransactionByBlockHashAndIndex'
  readonly eth_getTransactionByBlockNumberAndIndex: 'eth_getTransactionByBlockNumberAndIndex'
  readonly eth_getTransactionByHash: 'eth_getTransactionByHash'
  readonly eth_getTransactionCount: 'eth_getTransactionCount'
  readonly eth_getTransactionReceipt: 'eth_getTransactionReceipt'
  readonly eth_getUncleCountByBlockHash: 'eth_getUncleCountByBlockHash'
  readonly eth_getUncleCountByBlockNumber: 'eth_getUncleCountByBlockNumber'
  readonly eth_maxPriorityFeePerGas: 'eth_maxPriorityFeePerGas'
  readonly eth_newBlockFilter: 'eth_newBlockFilter'
  readonly eth_newFilter: 'eth_newFilter'
  readonly eth_newPendingTransactionFilter: 'eth_newPendingTransactionFilter'
  readonly eth_sendRawTransaction: 'eth_sendRawTransaction'
  readonly eth_sendTransaction: 'eth_sendTransaction'
  readonly eth_sign: 'eth_sign'
  readonly eth_signTransaction: 'eth_signTransaction'
  readonly eth_simulateV1: 'eth_simulateV1'
  readonly eth_syncing: 'eth_syncing'
  readonly eth_uninstallFilter: 'eth_uninstallFilter'
}

export type EthMethod = keyof EthSchema

/** Maps each eth method name to its positional params and its result */
export interface EthSchema {
  eth_accounts: { params: eth_accounts.Params; result: eth_accounts.Result }
  eth_blobBaseFee: { params: eth_blobBaseFee.Params; result: eth_blobBaseFee.Result }
  eth_blockNumber: { params: eth_blockNumber.Params; result: eth_blockNumber.Result }
  eth_call: { params: eth_call.Params; result: eth_call.Result }
  eth_chainId: { params: eth_chainId.Params; result: eth_chainId.Result }
  eth_coinbase: { params: eth_coinbase.Params; result: eth_coinbase.Result }
  eth_createAccessList: { params: eth_createAccessList.Params; result: eth_createAccessList.Result }
  eth_estimateGas: { params: eth_estimateGas.Params; result: eth_estimateGas.Result }
  eth_feeHistory: { params: eth_feeHistory.Params; result: eth_feeHistory.Result }
  eth_gasPrice: { params: eth_gasPrice.Params; result: eth_gasPrice.Result }
  eth_getBalance: { params: eth_getBalance.Params; result: eth_getBalance.Result }
  eth_getBlockByHash: { params: eth_getBlockByHash.Params; result: eth_getBlockByHash.Result }
  eth_getBlockByNumber: { params: eth_getBlockByNumber.Params; result: eth_getBlockByNumber.Result }
  eth_getBlockReceipts: { params: eth_getBlockReceipts.Params; result: eth_getBlockReceipts.Result }
  eth_getBlockTransactionCountByHash: { params: eth_getBlockTransactionCountByHash.Params; result: eth_getBlockTransactionCountByHash.Result }
  eth_getBlockTransactionCountByNumber: { params: eth_getBlockTransactionCountByNumber.Params; result: eth_getBlockTransactionCountByNumber.Result }
  eth_getCode: { params: eth_getCode.Params; result: eth_getCode.Result }
  eth_getFilterChanges: { params: eth_getFilterChanges.Params; result: eth_getFilterChanges.Result }
  eth_getFilterLogs: { params: eth_getFilterLogs.Params; result: eth_getFilterLogs.Result }
  eth_getLogs: { params: eth_getLogs.Params; result: eth_getLogs.Result }
  eth_getProof: { params: eth_getProof.Params; result: eth_getProof.Result }
  eth_getStorageAt: { params: eth_getStorageAt.Params; result: eth_getStorageAt.Result }
  eth_getTransactionByBlockHashAndIndex: { params: eth_getTransactionByBlockHashAndIndex.Params; result: eth_getTransactionByBlockHashAndIndex.Result }
  eth_getTransactionByBlockNumberAndIndex: { params: eth_getTransactionByBlockNumberAndIndex.Params; result: eth_getTransactionByBlockNumberAndIndex.Result }
  eth_getTransactionByHash: { params: eth_getTransactionByHash.Params; result: eth_getTransactionByHash.Result }
  eth_getTransactionCount: { params: eth_getTransactionCount.Params; result: eth_getTransactionCount.Result }
  eth_getTransactionReceipt: { params: eth_getTransactionReceipt.Params; result: eth_getTransactionReceipt.Result }
  eth_getUncleCountByBlockHash: { params: eth_getUncleCountByBlockHash.Params; result: eth_getUncleCountByBlockHash.Result }
  eth_getUncleCountByBlockNumber: { params: eth_getUncleCountByBlockNumber.Params; result: eth_getUncleCountByBlockNumber.Result }
  eth_maxPriorityFeePerGas: { params: eth_maxPriorityFeePerGas.Params; result: eth_maxPriorityFeePerGas.Result }
  eth_newBlockFilter: { params: eth_newBlockFilter.Params; result: eth_newBlockFilter.Result }
  eth_newFilter: { params: eth_newFilter.Params; result: eth_newFilter.Result }
  eth_newPendingTransactionFilter: { params: eth_newPendingTransactionFilter.Params; result: eth_newPendingTransactionFilter.Result }
  eth_sendRawTransaction: { params: eth_sendRawTransaction.Params; result: eth_sendRawTransaction.Result }
  eth_sendTransaction: { params: eth_sendTransaction.Params; result: eth_sendTransaction.Result }
  eth_sign: { params: eth_sign.Params; result: eth_sign.Result }
  eth_signTransaction: { params: eth_signTransaction.Params; result: eth_signTransaction.Result }
  eth_simulateV1: { params: eth_simulateV1.Params; result: eth_simulateV1.Result }
  eth_syncing: { params: eth_syncing.Params; result: eth_syncing.Result }
  eth_uninstallFilter: { params: eth_uninstallFilter.Params; result: eth_uninstallFilter.Result }
}

export type EthParams<M extends EthMethod> = EthSchema[M]['params']
export type EthResult<M extends EthMethod> = EthSchema[M]['result']

export {
  eth_accounts,
  eth_blobBaseFee,
  eth_blockNumber,
  eth_call,
  eth_chainId,
  eth_coinbase,
  eth_createAccessList,
  eth_estimateGas,
  eth_feeHistory,
  eth_gasPrice,
  eth_getBalance,
  eth_getBlockByHash,
  eth_getBlockByNumber,
  eth_getBlockReceipts,
  eth_getBlockTransactionCountByHash,
  eth_getBlockTransactionCountByNumber,
  eth_getCode,
  eth_getFilterChanges,
  eth_getFilterLogs,
  eth_getLogs,
  eth_getProof,
  eth_getStorageAt,
  eth_getTransactionByBlockHashAndIndex,
  eth_getTransactionByBlockNumberAndIndex,
  eth_getTransactionByHash,
  eth_getTransactionCount,
  eth_getTransactionReceipt,
  eth_getUncleCountByBlockHash,
  eth_getUncleCountByBlockNumber,
  eth_maxPriorityFeePerGas,
  eth_newBlockFilter,
  eth_newFilter,
  eth_newPendingTransactionFilter,
  eth_sendRawTransaction,
  eth_sendTransaction,
  eth_sign,
  eth_signTransaction,
  eth_simulateV1,
  eth_syncing,
  eth_uninstallFilter,
}
