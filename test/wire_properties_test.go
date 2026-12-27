package consumer_test

import (
	"encoding/json"
	"strconv"
	"strings"
	"testing"

	"github.com/evmts/json-rpc/src/types"
)

func FuzzUint64WireGrammar(f *testing.F) {
	f.Add("0x0")
	f.Add("0x1a")
	f.Add("0x00")
	f.Add("0xffffffffffffffff")
	f.Add("0x10000000000000000")
	f.Fuzz(func(t *testing.T, value string) {
		if len(value) > 256 {
			t.Skip()
		}
		number, parseErr := strconv.ParseUint(strings.TrimPrefix(value, "0x"), 16, 64)
		valid := parseErr == nil && "0x"+strconv.FormatUint(number, 16) == value
		raw, err := json.Marshal(value)
		if err != nil {
			t.Fatal(err)
		}
		var decoded types.Uint64
		decodeErr := json.Unmarshal(raw, &decoded)
		_, encodeErr := json.Marshal(types.Uint64(value))
		if (decodeErr == nil) != valid || (encodeErr == nil) != valid {
			t.Fatalf("%q: expected valid=%t, decode=%v, encode=%v", value, valid, decodeErr, encodeErr)
		}
		if valid && string(decoded) != value {
			t.Fatalf("decoded %s instead of %s", decoded, value)
		}
	})
}

func FuzzBlockSpecCanonicalRoundTrip(f *testing.F) {
	f.Add("finalized")
	f.Add("0x" + strings.Repeat("0", 64))
	f.Add("0x1234")
	f.Add("0x00")
	f.Fuzz(func(t *testing.T, text string) {
		if len(text) > 1024 {
			t.Skip()
		}
		spec, err := types.NewBlockSpec(text)
		if err != nil {
			if types.IsBlockTag(text) || types.IsQuantity(text) || types.IsHash(text) {
				t.Fatalf("valid selector rejected: %q, %v", text, err)
			}
			return
		}
		raw, err := types.MarshalBlockSpec(spec)
		if err != nil {
			t.Fatal(err)
		}
		if string(raw) != strconv.Quote(text) {
			t.Fatalf("selector changed: %q to %s", text, raw)
		}
		again, err := types.UnmarshalBlockSpec(raw)
		if err != nil || again != spec {
			t.Fatalf("selector branch changed: %#v to %#v, %v", spec, again, err)
		}
	})
}

func FuzzObjectOrBoolKindAndPreservation(f *testing.F) {
	f.Add([]byte("false"))
	f.Add([]byte("{\"nested\":[1,null]}"))
	f.Add([]byte("null"))
	f.Add([]byte("[]"))
	f.Add([]byte("{"))
	f.Fuzz(func(t *testing.T, raw []byte) {
		if len(raw) > 8192 {
			t.Skip()
		}
		decoder := json.NewDecoder(strings.NewReader(string(raw)))
		decoder.UseNumber()
		var value any
		valid := false
		if json.Valid(raw) && decoder.Decode(&value) == nil {
			switch value.(type) {
			case bool, map[string]any:
				valid = true
			}
		}
		status := types.ObjectOrBool("false")
		err := json.Unmarshal(raw, &status)
		if (err == nil) != valid {
			t.Fatalf("%s: expected valid=%t, got %v", raw, valid, err)
		}
		if !valid {
			checkJSON(t, status, "false")
			return
		}
		checkJSON(t, status, string(mustMarshal(t, json.RawMessage(raw))))
	})
}

func mustMarshal(t testing.TB, value any) []byte {
	t.Helper()
	data, err := json.Marshal(value)
	if err != nil {
		t.Fatal(err)
	}
	return data
}

func FuzzOptionalArgumentPositions(f *testing.F) {
	f.Add(true, true, false, uint64(42))
	f.Add(false, true, true, uint64(0))
	f.Add(false, false, false, ^uint64(0))
	f.Fuzz(func(t *testing.T, first, second, flag bool, n uint64) {
		var value *bool
		if first {
			value = &flag
		}
		var following []string
		if second {
			following = []string{}
		}
		quantity := "0x" + strconv.FormatUint(n, 16)
		data, err := types.MarshalParams(1, types.Uint64(quantity), value, following)
		if !first && second {
			requireError(t, err, "missing parameter 1")
			return
		}
		expected := []any{quantity}
		if first {
			expected = append(expected, flag)
		}
		if second {
			expected = append(expected, []string{})
		}
		if err != nil || string(data) != string(mustMarshal(t, expected)) {
			t.Fatalf("got %s, %v, want %v", data, err, expected)
		}
	})
}

func BenchmarkMarshalParamsOptionalSuffix(b *testing.B) {
	obj := types.Object{"gas": types.Json("\"0x1\""), "data": types.Json("\"0xff\"")}
	selector := types.BlockSpecTag{Tag: types.BlockTagLatest}
	b.ReportAllocs()
	for i := 0; i < b.N; i++ {
		if _, err := types.MarshalParams(1, obj, selector, nil); err != nil {
			b.Fatal(err)
		}
	}
}

func BenchmarkDecodeObjectOrBool(b *testing.B) {
	raw := []byte("{\"currentBlock\":\"0x100\",\"peers\":[1,2,3],\"highestBlock\":\"0x300\"}")
	var status types.ObjectOrBool
	b.ReportAllocs()
	b.SetBytes(int64(len(raw)))
	for i := 0; i < b.N; i++ {
		if err := json.Unmarshal(raw, &status); err != nil {
			b.Fatal(err)
		}
	}
}
