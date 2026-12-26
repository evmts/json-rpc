package types_test

import (
	"encoding/json"
	"strings"
	"testing"

	balance "github.com/evmts/json-rpc/src/eth/getBalance"
	"github.com/evmts/json-rpc/src/types"
)

func roundTrip(t *testing.T, value any, input string) {
	t.Helper()
	if err := json.Unmarshal([]byte(input), value); err != nil {
		t.Fatalf("decode %s: %v", input, err)
	}
	got, err := json.Marshal(value)
	if err != nil || string(got) != input {
		t.Fatalf("round trip %s: got %s, %v", input, got, err)
	}
}

func reject(t *testing.T, dst any, input string) {
	t.Helper()
	if err := json.Unmarshal([]byte(input), dst); err == nil {
		t.Fatalf("%T accepted %s", dst, input)
	}
}

func TestBlockSelectors(t *testing.T) {
	address, err := types.NewAddress("0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb0")
	if err != nil {
		t.Fatal(err)
	}
	prefix := "[\"" + address.String() + "\","
	var reused balance.Params
	for _, selector := range []string{"latest", "0x0", "0x" + strings.Repeat("0", 64)} {
		input := prefix + "\"" + selector + "\"]"
		roundTrip(t, new(balance.Params), input)
		roundTrip(t, &reused, input)
	}
	for _, bad := range []string{"null", "false", "\"Latest\"", "\"0x00\"", "\"0x1A\""} {
		reject(t, &reused, prefix+bad+"]")
	}
	var missing *types.BlockSpecTag
	if _, err := types.MarshalBlockSpec(missing); err == nil {
		t.Fatal("typed nil block selector marshaled")
	}
	for _, p := range []balance.Params{{}, {Address: address}, {Address: address, Block: missing}} {
		if _, err := json.Marshal(p); err == nil {
			t.Fatalf("marshaled incomplete params: %+v", p)
		}
	}
	p := balance.Params{Address: address, Block: types.BlockSpecTag{Tag: types.BlockTagLatest}}
	if _, err := json.Marshal(p); err != nil {
		t.Fatal(err)
	}
}

func TestWirePrimitives(t *testing.T) {
	for _, value := range []any{
		types.Address(""), types.Hash(""), types.Quantity(""), types.BlockTag(""),
		types.Address("0x22"), types.Hash("0x" + strings.Repeat("A", 64)),
		types.Quantity("0x00"), types.BlockTag("Late"), types.Uint64("0x10000000000000000"),
		types.Data32("0x" + strings.Repeat("a", 65)), types.PayloadId("0x21f32cc1"),
	} {
		if _, err := json.Marshal(value); err == nil {
			t.Errorf("invalid %T marshaled: %q", value, value)
		}
	}
	for _, s := range []string{"0x00", "0x01", "0x0400", "0x1A", "0x1g", "1024", "-0x1", " 0x1", "0x1\n"} {
		raw, _ := json.Marshal(s)
		reject(t, new(types.Quantity), string(raw))
	}
	reject(t, new(types.Hash), "\"0x"+strings.Repeat("A", 64)+"\"")
	roundTrip(t, new(types.Data), "\"0x\"")
	roundTrip(t, new(types.Data), "\"0x00"+strings.Repeat("ab", 64)+"\"")
	roundTrip(t, new(types.Data32), "\"0x"+strings.Repeat("0", 64)+"\"")
	roundTrip(t, new(types.PayloadId), "\"0x0000000021f32cc1\"")
	roundTrip(t, new(types.Uint64), "\"0xffffffffffffffff\"")
	reject(t, new(types.Uint64), "\"0x10000000000000000\"")
	roundTrip(t, new(types.Uint256), "\"0x"+strings.Repeat("f", 64)+"\"")
	reject(t, new(types.Uint256), "\"0x1"+strings.Repeat("0", 64)+"\"")
}

func TestNoArguments(t *testing.T) {
	if err := types.UnmarshalParams([]byte("[]"), 0); err != nil {
		t.Fatal(err)
	}
	got, err := types.MarshalParams(0)
	if err != nil || string(got) != "[]" {
		t.Fatalf("unexpected empty params %s: %v", got, err)
	}
	for _, bad := range []string{"null", "true", "{}", "1", "\"latest\"", "[1]"} {
		if err := types.UnmarshalParams([]byte(bad), 0); err == nil {
			t.Errorf("accepted %s", bad)
		}
	}
}
