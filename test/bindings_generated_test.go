//go:build generated

package consumer_test

import (
	"github.com/evmts/json-rpc/src/debug"
	getBadBlocks "github.com/evmts/json-rpc/src/debug/getBadBlocks"
	getRawBlock "github.com/evmts/json-rpc/src/debug/getRawBlock"
	getRawHeader "github.com/evmts/json-rpc/src/debug/getRawHeader"
	getRawReceipts "github.com/evmts/json-rpc/src/debug/getRawReceipts"
	getRawTransaction "github.com/evmts/json-rpc/src/debug/getRawTransaction"
	"github.com/evmts/json-rpc/src/engine"
	exchangeCapabilities "github.com/evmts/json-rpc/src/engine/exchangeCapabilities"
	exchangeTransitionConfigurationV1 "github.com/evmts/json-rpc/src/engine/exchangeTransitionConfigurationV1"
	forkchoiceUpdatedV1 "github.com/evmts/json-rpc/src/engine/forkchoiceUpdatedV1"
	forkchoiceUpdatedV2 "github.com/evmts/json-rpc/src/engine/forkchoiceUpdatedV2"
	forkchoiceUpdatedV3 "github.com/evmts/json-rpc/src/engine/forkchoiceUpdatedV3"
	getBlobsV1 "github.com/evmts/json-rpc/src/engine/getBlobsV1"
	getBlobsV2 "github.com/evmts/json-rpc/src/engine/getBlobsV2"
	getPayloadBodiesByHashV1 "github.com/evmts/json-rpc/src/engine/getPayloadBodiesByHashV1"
	getPayloadBodiesByRangeV1 "github.com/evmts/json-rpc/src/engine/getPayloadBodiesByRangeV1"
	getPayloadV1 "github.com/evmts/json-rpc/src/engine/getPayloadV1"
	getPayloadV2 "github.com/evmts/json-rpc/src/engine/getPayloadV2"
	getPayloadV3 "github.com/evmts/json-rpc/src/engine/getPayloadV3"
	getPayloadV4 "github.com/evmts/json-rpc/src/engine/getPayloadV4"
	getPayloadV5 "github.com/evmts/json-rpc/src/engine/getPayloadV5"
	getPayloadV6 "github.com/evmts/json-rpc/src/engine/getPayloadV6"
	newPayloadV1 "github.com/evmts/json-rpc/src/engine/newPayloadV1"
	newPayloadV2 "github.com/evmts/json-rpc/src/engine/newPayloadV2"
	newPayloadV3 "github.com/evmts/json-rpc/src/engine/newPayloadV3"
	newPayloadV4 "github.com/evmts/json-rpc/src/engine/newPayloadV4"
	newPayloadV5 "github.com/evmts/json-rpc/src/engine/newPayloadV5"
	"github.com/evmts/json-rpc/src/eth"
	accounts "github.com/evmts/json-rpc/src/eth/accounts"
	blobBaseFee "github.com/evmts/json-rpc/src/eth/blobBaseFee"
	blockNumber "github.com/evmts/json-rpc/src/eth/blockNumber"
	call "github.com/evmts/json-rpc/src/eth/call"
	chainId "github.com/evmts/json-rpc/src/eth/chainId"
	coinbase "github.com/evmts/json-rpc/src/eth/coinbase"
	createAccessList "github.com/evmts/json-rpc/src/eth/createAccessList"
	estimateGas "github.com/evmts/json-rpc/src/eth/estimateGas"
	feeHistory "github.com/evmts/json-rpc/src/eth/feeHistory"
	gasPrice "github.com/evmts/json-rpc/src/eth/gasPrice"
	getBalance "github.com/evmts/json-rpc/src/eth/getBalance"
	getBlockByHash "github.com/evmts/json-rpc/src/eth/getBlockByHash"
	getBlockByNumber "github.com/evmts/json-rpc/src/eth/getBlockByNumber"
	getBlockReceipts "github.com/evmts/json-rpc/src/eth/getBlockReceipts"
	getBlockTransactionCountByHash "github.com/evmts/json-rpc/src/eth/getBlockTransactionCountByHash"
	getBlockTransactionCountByNumber "github.com/evmts/json-rpc/src/eth/getBlockTransactionCountByNumber"
	getCode "github.com/evmts/json-rpc/src/eth/getCode"
	getFilterChanges "github.com/evmts/json-rpc/src/eth/getFilterChanges"
	getFilterLogs "github.com/evmts/json-rpc/src/eth/getFilterLogs"
	getLogs "github.com/evmts/json-rpc/src/eth/getLogs"
	getProof "github.com/evmts/json-rpc/src/eth/getProof"
	getStorageAt "github.com/evmts/json-rpc/src/eth/getStorageAt"
	getTransactionByBlockHashAndIndex "github.com/evmts/json-rpc/src/eth/getTransactionByBlockHashAndIndex"
	getTransactionByBlockNumberAndIndex "github.com/evmts/json-rpc/src/eth/getTransactionByBlockNumberAndIndex"
	getTransactionByHash "github.com/evmts/json-rpc/src/eth/getTransactionByHash"
	getTransactionCount "github.com/evmts/json-rpc/src/eth/getTransactionCount"
	getTransactionReceipt "github.com/evmts/json-rpc/src/eth/getTransactionReceipt"
	getUncleCountByBlockHash "github.com/evmts/json-rpc/src/eth/getUncleCountByBlockHash"
	getUncleCountByBlockNumber "github.com/evmts/json-rpc/src/eth/getUncleCountByBlockNumber"
	maxPriorityFeePerGas "github.com/evmts/json-rpc/src/eth/maxPriorityFeePerGas"
	newBlockFilter "github.com/evmts/json-rpc/src/eth/newBlockFilter"
	newFilter "github.com/evmts/json-rpc/src/eth/newFilter"
	newPendingTransactionFilter "github.com/evmts/json-rpc/src/eth/newPendingTransactionFilter"
	sendRawTransaction "github.com/evmts/json-rpc/src/eth/sendRawTransaction"
	sendTransaction "github.com/evmts/json-rpc/src/eth/sendTransaction"
	sign "github.com/evmts/json-rpc/src/eth/sign"
	signTransaction "github.com/evmts/json-rpc/src/eth/signTransaction"
	simulateV1 "github.com/evmts/json-rpc/src/eth/simulateV1"
	syncing "github.com/evmts/json-rpc/src/eth/syncing"
	uninstallFilter "github.com/evmts/json-rpc/src/eth/uninstallFilter"
)

// Use the actual generated packages, including their method constants. The
// catalog test compares this table against the exported namespace registries.
type binding struct {
	params, result func() any
}

func bind[P, R any]() binding {
	return binding{func() any { return new(P) }, func() any { return new(R) }}
}

var registries = []map[string]string{debug.MethodRegistry, engine.MethodRegistry, eth.MethodRegistry}

var bindings = map[string]binding{
	getBadBlocks.Method:                        bind[getBadBlocks.Params, getBadBlocks.Result](),
	getRawBlock.Method:                         bind[getRawBlock.Params, getRawBlock.Result](),
	getRawHeader.Method:                        bind[getRawHeader.Params, getRawHeader.Result](),
	getRawReceipts.Method:                      bind[getRawReceipts.Params, getRawReceipts.Result](),
	getRawTransaction.Method:                   bind[getRawTransaction.Params, getRawTransaction.Result](),
	exchangeCapabilities.Method:                bind[exchangeCapabilities.Params, exchangeCapabilities.Result](),
	exchangeTransitionConfigurationV1.Method:   bind[exchangeTransitionConfigurationV1.Params, exchangeTransitionConfigurationV1.Result](),
	forkchoiceUpdatedV1.Method:                 bind[forkchoiceUpdatedV1.Params, forkchoiceUpdatedV1.Result](),
	forkchoiceUpdatedV2.Method:                 bind[forkchoiceUpdatedV2.Params, forkchoiceUpdatedV2.Result](),
	forkchoiceUpdatedV3.Method:                 bind[forkchoiceUpdatedV3.Params, forkchoiceUpdatedV3.Result](),
	getBlobsV1.Method:                          bind[getBlobsV1.Params, getBlobsV1.Result](),
	getBlobsV2.Method:                          bind[getBlobsV2.Params, getBlobsV2.Result](),
	getPayloadBodiesByHashV1.Method:            bind[getPayloadBodiesByHashV1.Params, getPayloadBodiesByHashV1.Result](),
	getPayloadBodiesByRangeV1.Method:           bind[getPayloadBodiesByRangeV1.Params, getPayloadBodiesByRangeV1.Result](),
	getPayloadV1.Method:                        bind[getPayloadV1.Params, getPayloadV1.Result](),
	getPayloadV2.Method:                        bind[getPayloadV2.Params, getPayloadV2.Result](),
	getPayloadV3.Method:                        bind[getPayloadV3.Params, getPayloadV3.Result](),
	getPayloadV4.Method:                        bind[getPayloadV4.Params, getPayloadV4.Result](),
	getPayloadV5.Method:                        bind[getPayloadV5.Params, getPayloadV5.Result](),
	getPayloadV6.Method:                        bind[getPayloadV6.Params, getPayloadV6.Result](),
	newPayloadV1.Method:                        bind[newPayloadV1.Params, newPayloadV1.Result](),
	newPayloadV2.Method:                        bind[newPayloadV2.Params, newPayloadV2.Result](),
	newPayloadV3.Method:                        bind[newPayloadV3.Params, newPayloadV3.Result](),
	newPayloadV4.Method:                        bind[newPayloadV4.Params, newPayloadV4.Result](),
	newPayloadV5.Method:                        bind[newPayloadV5.Params, newPayloadV5.Result](),
	accounts.Method:                            bind[accounts.Params, accounts.Result](),
	blobBaseFee.Method:                         bind[blobBaseFee.Params, blobBaseFee.Result](),
	blockNumber.Method:                         bind[blockNumber.Params, blockNumber.Result](),
	call.Method:                                bind[call.Params, call.Result](),
	chainId.Method:                             bind[chainId.Params, chainId.Result](),
	coinbase.Method:                            bind[coinbase.Params, coinbase.Result](),
	createAccessList.Method:                    bind[createAccessList.Params, createAccessList.Result](),
	estimateGas.Method:                         bind[estimateGas.Params, estimateGas.Result](),
	feeHistory.Method:                          bind[feeHistory.Params, feeHistory.Result](),
	gasPrice.Method:                            bind[gasPrice.Params, gasPrice.Result](),
	getBalance.Method:                          bind[getBalance.Params, getBalance.Result](),
	getBlockByHash.Method:                      bind[getBlockByHash.Params, getBlockByHash.Result](),
	getBlockByNumber.Method:                    bind[getBlockByNumber.Params, getBlockByNumber.Result](),
	getBlockReceipts.Method:                    bind[getBlockReceipts.Params, getBlockReceipts.Result](),
	getBlockTransactionCountByHash.Method:      bind[getBlockTransactionCountByHash.Params, getBlockTransactionCountByHash.Result](),
	getBlockTransactionCountByNumber.Method:    bind[getBlockTransactionCountByNumber.Params, getBlockTransactionCountByNumber.Result](),
	getCode.Method:                             bind[getCode.Params, getCode.Result](),
	getFilterChanges.Method:                    bind[getFilterChanges.Params, getFilterChanges.Result](),
	getFilterLogs.Method:                       bind[getFilterLogs.Params, getFilterLogs.Result](),
	getLogs.Method:                             bind[getLogs.Params, getLogs.Result](),
	getProof.Method:                            bind[getProof.Params, getProof.Result](),
	getStorageAt.Method:                        bind[getStorageAt.Params, getStorageAt.Result](),
	getTransactionByBlockHashAndIndex.Method:   bind[getTransactionByBlockHashAndIndex.Params, getTransactionByBlockHashAndIndex.Result](),
	getTransactionByBlockNumberAndIndex.Method: bind[getTransactionByBlockNumberAndIndex.Params, getTransactionByBlockNumberAndIndex.Result](),
	getTransactionByHash.Method:                bind[getTransactionByHash.Params, getTransactionByHash.Result](),
	getTransactionCount.Method:                 bind[getTransactionCount.Params, getTransactionCount.Result](),
	getTransactionReceipt.Method:               bind[getTransactionReceipt.Params, getTransactionReceipt.Result](),
	getUncleCountByBlockHash.Method:            bind[getUncleCountByBlockHash.Params, getUncleCountByBlockHash.Result](),
	getUncleCountByBlockNumber.Method:          bind[getUncleCountByBlockNumber.Params, getUncleCountByBlockNumber.Result](),
	maxPriorityFeePerGas.Method:                bind[maxPriorityFeePerGas.Params, maxPriorityFeePerGas.Result](),
	newBlockFilter.Method:                      bind[newBlockFilter.Params, newBlockFilter.Result](),
	newFilter.Method:                           bind[newFilter.Params, newFilter.Result](),
	newPendingTransactionFilter.Method:         bind[newPendingTransactionFilter.Params, newPendingTransactionFilter.Result](),
	sendRawTransaction.Method:                  bind[sendRawTransaction.Params, sendRawTransaction.Result](),
	sendTransaction.Method:                     bind[sendTransaction.Params, sendTransaction.Result](),
	sign.Method:                                bind[sign.Params, sign.Result](),
	signTransaction.Method:                     bind[signTransaction.Params, signTransaction.Result](),
	simulateV1.Method:                          bind[simulateV1.Params, simulateV1.Result](),
	syncing.Method:                             bind[syncing.Params, syncing.Result](),
	uninstallFilter.Method:                     bind[uninstallFilter.Params, uninstallFilter.Result](),
}
