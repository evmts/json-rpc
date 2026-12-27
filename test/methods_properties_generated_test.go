//go:build generated

package consumer_test

import (
	"encoding/json"
	"strconv"
	"testing"

	capabilities "github.com/evmts/json-rpc/src/engine/exchangeCapabilities"
	bodies "github.com/evmts/json-rpc/src/engine/getPayloadBodiesByRangeV1"
	call "github.com/evmts/json-rpc/src/eth/call"
	balance "github.com/evmts/json-rpc/src/eth/getBalance"
	block "github.com/evmts/json-rpc/src/eth/getBlockByNumber"
	"github.com/evmts/json-rpc/src/types"
)

func FuzzBalanceFailedDecodePreservesSelection(f *testing.F) {
	f.Add([]byte(`["` + account + `","pending"]`))
	f.Add([]byte(`["` + account + `",null]`))
	f.Add([]byte(`["short","0x1"]`))
	f.Add([]byte(`[]`))
	f.Fuzz(func(t *testing.T, raw []byte) {
		if len(raw) > 4096 {
			t.Skip()
		}
		original := balance.Params{Address: types.Address(account), Block: types.BlockSpecTag{Tag: types.BlockTagSafe}}
		current := original
		if err := json.Unmarshal(raw, &current); err != nil {
			if current != original {
				t.Fatalf("failed decode mutated params: %#v", current)
			}
			return
		}
		var again balance.Params
		decode(t, string(mustMarshal(t, current)), &again)
		if current != again {
			t.Fatalf("wire selection changed: %#v to %#v", current, again)
		}
	})
}

func FuzzPayloadRangeArgumentOrder(f *testing.F) {
	f.Add(uint64(0), uint64(1))
	f.Add(^uint64(0), uint64(42))
	f.Fuzz(func(t *testing.T, start, count uint64) {
		values := [2]string{"0x" + strconv.FormatUint(start, 16), "0x" + strconv.FormatUint(count, 16)}
		wire := string(mustMarshal(t, values))
		var p bodies.Params
		decode(t, wire, &p)
		checkJSON(t, p, wire)
	})
}

func FuzzCapabilityListPreservesMethodNames(f *testing.F) {
	f.Add("engine_newPayloadV3", "engine_getPayloadV3")
	f.Add("quotes \" and slash \\", "é")
	f.Fuzz(func(t *testing.T, left, right string) {
		if len(left)+len(right) > 4096 {
			t.Skip()
		}
		// Compare decoded strings because encoding/json repairs invalid UTF-8.
		wire := string(mustMarshal(t, [][]string{{left, right, left}}))
		var reference [][]string
		decode(t, wire, &reference)
		var p capabilities.Params
		decode(t, wire, &p)
		checkJSON(t, p, string(mustMarshal(t, reference)))
	})
}

func FuzzCallReusedOptionalSelector(f *testing.F) {
	f.Add(uint64(0), true)
	f.Add(uint64(12345), false)
	f.Fuzz(func(t *testing.T, n uint64, useBlock bool) {
		q := "0x" + strconv.FormatUint(n, 16)
		transaction := map[string]string{"value": q}
		full := string(mustMarshal(t, []any{transaction, "safe"}))
		short := string(mustMarshal(t, []any{transaction}))
		if !useBlock {
			full, short = short, full
		}
		var p call.Params
		decode(t, full, &p)
		decode(t, short, &p)
		checkJSON(t, p, short)
	})
}

func BenchmarkBalanceRequestMarshal(b *testing.B) {
	p := balance.Params{Address: types.Address(account), Block: types.BlockSpecTag{Tag: types.BlockTagLatest}}
	b.ReportAllocs()
	for i := 0; i < b.N; i++ {
		if _, err := json.Marshal(p); err != nil {
			b.Fatal(err)
		}
	}
}

func BenchmarkBalanceSelectorDecode(b *testing.B) {
	raw := []byte(`["` + account + `","0x12345678"]`)
	var p balance.Params
	b.ReportAllocs()
	b.SetBytes(int64(len(raw)))
	for i := 0; i < b.N; i++ {
		if err := json.Unmarshal(raw, &p); err != nil {
			b.Fatal(err)
		}
	}
}

func BenchmarkCallTransactionDecode(b *testing.B) {
	raw := []byte(`[{"accessList":[{"address":"` + account + `","storageKeys":[]}],"data":"0x010203","gas":"0x1234"},"latest"]`)
	var p call.Params
	b.ReportAllocs()
	b.SetBytes(int64(len(raw)))
	for i := 0; i < b.N; i++ {
		if err := json.Unmarshal(raw, &p); err != nil {
			b.Fatal(err)
		}
	}
}

func BenchmarkBlockResultDecode(b *testing.B) {
	raw := []byte(`{"number":"0x10","transactions":[{"value":"0x4","input":"0x00"}],"withdrawals":[]}`)
	var result block.Result
	b.ReportAllocs()
	b.SetBytes(int64(len(raw)))
	for i := 0; i < b.N; i++ {
		if err := json.Unmarshal(raw, &result); err != nil {
			b.Fatal(err)
		}
	}
}

func BenchmarkCapabilityListRoundTrip(b *testing.B) {
	raw := []byte(`[["engine_newPayloadV1","engine_newPayloadV2","engine_newPayloadV3","engine_getPayloadV3"]]`)
	var p capabilities.Params
	b.ReportAllocs()
	for i := 0; i < b.N; i++ {
		if err := json.Unmarshal(raw, &p); err != nil {
			b.Fatal(err)
		}
		if _, err := json.Marshal(p); err != nil {
			b.Fatal(err)
		}
	}
}
