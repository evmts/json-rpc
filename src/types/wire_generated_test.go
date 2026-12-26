//go:build generated

package types_test

import (
	"testing"

	capabilities "github.com/evmts/json-rpc/src/engine/exchangeCapabilities"
	fork1 "github.com/evmts/json-rpc/src/engine/forkchoiceUpdatedV1"
	fork2 "github.com/evmts/json-rpc/src/engine/forkchoiceUpdatedV2"
	fork3 "github.com/evmts/json-rpc/src/engine/forkchoiceUpdatedV3"
	bodies "github.com/evmts/json-rpc/src/engine/getPayloadBodiesByRangeV1"
	call "github.com/evmts/json-rpc/src/eth/call"
	chain "github.com/evmts/json-rpc/src/eth/chainId"
	access "github.com/evmts/json-rpc/src/eth/createAccessList"
	estimate "github.com/evmts/json-rpc/src/eth/estimateGas"
	block "github.com/evmts/json-rpc/src/eth/getBlockByNumber"
	transaction "github.com/evmts/json-rpc/src/eth/getTransactionByHash"
	simulate "github.com/evmts/json-rpc/src/eth/simulateV1"
)

func TestGeneratedMethods(t *testing.T) {
	roundTrip(t, new(block.Params), "[\"latest\",false]")
	roundTrip(t, new(block.Result), "null")
	roundTrip(t, new(transaction.Result), "null")
	roundTrip(t, new(capabilities.Params), "[[\"engine_newPayloadV1\"]]")
	roundTrip(t, new(capabilities.Result), "[\"engine_newPayloadV1\"]")
	roundTrip(t, new(chain.Params), "[]")
	reject(t, new(chain.Params), "null")
	roundTrip(t, new(bodies.Params), "[\"0xffffffffffffffff\",\"0xffffffffffffffff\"]")
	reject(t, new(bodies.Params), "[\"0x10000000000000000\",\"0x1\"]")
	reject(t, new(bodies.Params), "[\"0x1\",\"0x10000000000000000\"]")
}

func TestOptionalSuffix(t *testing.T) {
	for _, tc := range []struct {
		dst  any
		full string
	}{
		{new(estimate.Params), "[{},\"latest\"]"},
		{new(call.Params), "[{},\"latest\"]"},
		{new(access.Params), "[{},\"latest\"]"},
		{new(simulate.Params), "[{},\"latest\"]"},
		{new(fork1.Params), "[{},{}]"},
		{new(fork2.Params), "[{},{}]"},
		{new(fork3.Params), "[{},{}]"},
	} {
		roundTrip(t, tc.dst, tc.full)
		roundTrip(t, tc.dst, "[{}]") // reuse must clear the optional argument
		reject(t, tc.dst, "[]")
		reject(t, tc.dst, "[{},null]")
		reject(t, tc.dst, "[{},{},{}]")
	}
}
