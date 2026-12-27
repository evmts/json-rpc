//go:build generated

package consumer_test

import (
	"encoding/json"
	"strings"
	"testing"

	receipts "github.com/evmts/json-rpc/src/debug/getRawReceipts"
	capabilities "github.com/evmts/json-rpc/src/engine/exchangeCapabilities"
	bodies "github.com/evmts/json-rpc/src/engine/getPayloadBodiesByRangeV1"
	call "github.com/evmts/json-rpc/src/eth/call"
	chain "github.com/evmts/json-rpc/src/eth/chainId"
	balance "github.com/evmts/json-rpc/src/eth/getBalance"
	block "github.com/evmts/json-rpc/src/eth/getBlockByNumber"
	storage "github.com/evmts/json-rpc/src/eth/getStorageAt"
	syncing "github.com/evmts/json-rpc/src/eth/syncing"
	"github.com/evmts/json-rpc/src/types"
)

const account = "0x0123456789abcdef0123456789abcdef01234567"

func TestBalanceLaterFailurePreservesBothFields(t *testing.T) {
	const original = `["` + account + `","pending"]`
	var p balance.Params
	decode(t, original, &p)
	err := json.Unmarshal([]byte(`["0x1111111111111111111111111111111111111111","0x00"]`), &p)
	requireError(t, err, "parameter 1")
	checkJSON(t, p, original)
}

func TestBalanceResultRejectsNumberWithoutLosingBalance(t *testing.T) {
	var result balance.Result
	decode(t, `"0x2a"`, &result)
	if err := json.Unmarshal([]byte("42"), &result); err == nil {
		t.Fatal("numeric balance accepted")
	}
	checkJSON(t, result, `"0x2a"`)
}

func TestCallReuseDropsOldTransactionKeys(t *testing.T) {
	var p call.Params
	decode(t, `[{"gas":"0x1","nonce":"0x2"},"latest"]`, &p)
	decode(t, `[{"gas":"0x3"},"pending"]`, &p)
	checkJSON(t, p, `[{"gas":"0x3"},"pending"]`)
}

func TestCallInvalidOptionalBlockPreservesTransaction(t *testing.T) {
	const original = `[{"data":"0xaabb"},"latest"]`
	var p call.Params
	decode(t, original, &p)
	err := json.Unmarshal([]byte(`[{"data":"0x"},null]`), &p)
	requireError(t, err, "parameter 1")
	checkJSON(t, p, original)
}

func TestBlockNumberRejectsStringBoolean(t *testing.T) {
	var p block.Params
	err := json.Unmarshal([]byte(`["safe","false"]`), &p)
	requireError(t, err, "parameter 1")
}

func TestBlockResultCanReturnToNullAfterObject(t *testing.T) {
	var result block.Result
	decode(t, `{"number":"0x4","transactions":[]}`, &result)
	decode(t, "null", &result)
	checkJSON(t, result, "null")
}

func TestCapabilityListRequiresAnArrayEvenWhenEmpty(t *testing.T) {
	var p capabilities.Params
	if _, err := json.Marshal(p); err == nil {
		t.Fatal("missing required method list encoded")
	}
	decode(t, "[[]]", &p)
	checkJSON(t, p, "[[]]")
}

func TestPayloadRangeRejectsZeroPaddedCount(t *testing.T) {
	var p bodies.Params
	err := json.Unmarshal([]byte(`["0x1","0x01"]`), &p)
	requireError(t, err, "parameter 1")
}

func TestStorageSlotWidthFailureReportsMiddleArgument(t *testing.T) {
	input := `["` + account + `","0x` + strings.Repeat("a", 65) + `","latest"]`
	var p storage.Params
	requireError(t, json.Unmarshal([]byte(input), &p), "parameter 1")
}

func TestChainIDRejectsNullResponse(t *testing.T) {
	var result chain.Result
	if err := json.Unmarshal([]byte("null"), &result); err == nil {
		t.Fatal("non-nullable chain ID accepted null")
	}
}

// Use application-owned envelopes to exercise the generated method boundary.
// The fixture's response is a JSON literal, independent of the request encoder.
func exchange[P, R any](t *testing.T, method string, params P, requestJSON, responseJSON string) R {
	t.Helper()
	request := struct {
		Version string `json:"jsonrpc"`
		ID      int    `json:"id"`
		Method  string `json:"method"`
		Params  P      `json:"params"`
	}{"2.0", 7, method, params}
	checkJSON(t, request, requestJSON)
	var reply struct {
		Version string `json:"jsonrpc"`
		ID      int    `json:"id"`
		Result  R      `json:"result"`
	}
	decode(t, responseJSON, &reply)
	if reply.Version != request.Version || reply.ID != request.ID {
		t.Fatalf("mismatched response metadata: %s", responseJSON)
	}
	checkJSON(t, reply, responseJSON)
	return reply.Result
}

func TestConsumerBalanceByNumber(t *testing.T) {
	p := balance.Params{Address: types.Address(account), Block: types.BlockSpecNumber{Number: "0x100"}}
	result := exchange[balance.Params, balance.Result](t, balance.Method, p,
		`{"jsonrpc":"2.0","id":7,"method":"eth_getBalance","params":["`+account+`","0x100"]}`,
		`{"jsonrpc":"2.0","id":7,"result":"0x10000000000000001"}`)
	if result.Value.String() != "0x10000000000000001" {
		t.Fatalf("precision lost: %v", result.Value)
	}
}

func TestConsumerCallWithNestedTransactionData(t *testing.T) {
	var p call.Params
	decode(t, `[{"accessList":[{"address":"`+account+`","storageKeys":[]}],"value":"0x0"},"safe"]`, &p)
	exchange[call.Params, call.Result](t, call.Method, p,
		`{"jsonrpc":"2.0","id":7,"method":"eth_call","params":[{"accessList":[{"address":"`+account+`","storageKeys":[]}],"value":"0x0"},"safe"]}`,
		`{"jsonrpc":"2.0","id":7,"result":"0x0000ab"}`)
}

func TestConsumerSyncProgressThenIdle(t *testing.T) {
	const request = `{"jsonrpc":"2.0","id":7,"method":"eth_syncing","params":[]}`
	exchange[syncing.Params, syncing.Result](t, syncing.Method, syncing.Params{}, request,
		`{"jsonrpc":"2.0","id":7,"result":{"currentBlock":"0x5","highestBlock":"0x7","startingBlock":"0x0"}}`)
	exchange[syncing.Params, syncing.Result](t, syncing.Method, syncing.Params{}, request,
		`{"jsonrpc":"2.0","id":7,"result":false}`)
}

func TestConsumerCapabilityNegotiation(t *testing.T) {
	var p capabilities.Params
	decode(t, `[["engine_newPayloadV2","engine_newPayloadV3"]]`, &p)
	exchange[capabilities.Params, capabilities.Result](t, capabilities.Method, p,
		`{"jsonrpc":"2.0","id":7,"method":"engine_exchangeCapabilities","params":[["engine_newPayloadV2","engine_newPayloadV3"]]}`,
		`{"jsonrpc":"2.0","id":7,"result":["engine_newPayloadV3"]}`)
}

func TestConsumerRawReceiptOrder(t *testing.T) {
	var p receipts.Params
	decode(t, `["finalized"]`, &p)
	exchange[receipts.Params, receipts.Result](t, receipts.Method, p,
		`{"jsonrpc":"2.0","id":7,"method":"debug_getRawReceipts","params":["finalized"]}`,
		`{"jsonrpc":"2.0","id":7,"result":["0x00ff","0x01","0x00ff"]}`)
}

func TestConsumerMissingBlock(t *testing.T) {
	var p block.Params
	decode(t, `["0x123",true]`, &p)
	exchange[block.Params, block.Result](t, block.Method, p,
		`{"jsonrpc":"2.0","id":7,"method":"eth_getBlockByNumber","params":["0x123",true]}`,
		`{"jsonrpc":"2.0","id":7,"result":null}`)
}
