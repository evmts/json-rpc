//go:build generated

package consumer_test

import (
	"bytes"
	"encoding/json"
	"os"
	"path/filepath"
	"sort"
	"strings"
	"testing"
)

type exampleValue struct{ Value json.RawMessage }

type example struct {
	Params []exampleValue
	Result exampleValue
}

// Match the pinned OpenRPC descriptor, independently of the generated Go types.
func readExamples(t testing.TB, method string) (examples []example, min int, nullable bool) {
	t.Helper()
	namespace, name, _ := strings.Cut(method, "_")
	raw, err := os.ReadFile(filepath.Join("..", "src", namespace, name, method+".json"))
	if err != nil {
		t.Fatal(err)
	}
	var spec struct {
		Name   string
		Params []struct{ Required bool }
		Result struct {
			Schema struct{ OneOf []struct{ Type string } }
		}
		Examples []example
	}
	decode(t, string(raw), &spec)
	if spec.Name != method {
		t.Fatalf("%s descriptor declares %q", method, spec.Name)
	}
	for i, p := range spec.Params {
		if p.Required {
			min = i + 1
		}
	}
	for _, branch := range spec.Result.Schema.OneOf {
		nullable = nullable || branch.Type == "null"
	}
	if method == "eth_simulateV1" && len(spec.Examples) == 0 {
		spec.Examples = []example{{
			Params: []exampleValue{{json.RawMessage(`{"blockStateCalls":[]}`)}, {json.RawMessage(`"latest"`)}},
			Result: exampleValue{json.RawMessage("[]")},
		}}
	}
	if len(spec.Examples) == 0 {
		t.Fatalf("%s has no example", method)
	}
	for i := range spec.Examples {
		ex := &spec.Examples[i]
		if method == "eth_estimateGas" && len(ex.Params) == 1 {
			ex.Params = append(ex.Params, exampleValue{json.RawMessage(`"safe"`)})
		}
		if len(ex.Params) != len(spec.Params) {
			t.Fatalf("%s example needs all %d parameters", method, len(spec.Params))
		}
	}
	return spec.Examples, min, nullable
}

// Some upstream examples violate their own schema. Exercise the canonical
// form and retain the supplied value as a negative control in each case.
func exampleWire(t testing.TB, method string, ex example) ([]json.RawMessage, json.RawMessage) {
	t.Helper()
	params := make([]json.RawMessage, len(ex.Params))
	for i, p := range ex.Params {
		params[i] = p.Value
	}
	result := ex.Result.Value
	var paramFix, resultFix string
	switch method {
	case "debug_getRawBlock", "debug_getRawHeader", "debug_getRawReceipts":
		paramFix = `"0x32026e"` // uppercase quantity
	case "engine_getPayloadV2", "engine_getPayloadV3", "engine_getPayloadV4", "engine_getPayloadV5", "engine_getPayloadV6":
		paramFix = `"0x00000000038fa5dd"` // short payload ID
	case "eth_getFilterChanges", "eth_getFilterLogs", "eth_uninstallFilter":
		paramFix = `"0x1"` // leading zero
	case "eth_newBlockFilter", "eth_newFilter", "eth_newPendingTransactionFilter":
		resultFix = `"0x1"`
	case "eth_sendRawTransaction", "eth_sendTransaction":
		resultFix = `"0x0e670ec64341771606e55d6b4ca35a1a6b75ee3d5145a99d05921026d1527331"` // short hash
	}
	if paramFix != "" {
		if err := json.Unmarshal(mustMarshal(t, params), bindings[method].params()); err == nil {
			t.Fatalf("%s accepted noncanonical example %+v", method, ex.Params)
		}
		params[0] = json.RawMessage(paramFix)
	}
	if resultFix != "" {
		if err := json.Unmarshal(result, bindings[method].result()); err == nil {
			t.Fatalf("%s accepted noncanonical example %s", method, result)
		}
		result = json.RawMessage(resultFix)
	}
	return params, result
}

// Sort keys before checking byte identity. Preserve numbers as tokens.
func canonicalWire(t testing.TB, wire []byte) string {
	t.Helper()
	decoder := json.NewDecoder(bytes.NewReader(wire))
	decoder.UseNumber()
	var v any
	if err := decoder.Decode(&v); err != nil {
		t.Fatal(err)
	}
	return string(mustMarshal(t, v))
}

func rejectReplacement(t *testing.T, dst any, wire []byte) {
	t.Helper()
	before := mustMarshal(t, dst)
	if err := json.Unmarshal(wire, dst); err == nil {
		t.Fatalf("%T accepted %s", dst, wire)
	}
	checkJSON(t, dst, string(before))
}

func TestGeneratedCatalog(t *testing.T) {
	seen := make(map[string]bool)
	for _, registry := range registries {
		for name, value := range registry {
			if name != value || seen[name] || bindings[name].params == nil {
				t.Fatalf("unexpected or untested registry entry %q = %q", name, value)
			}
			seen[name] = true
		}
	}
	for method, b := range bindings {
		if !seen[method] {
			t.Fatalf("missing registry entry for %s", method)
		}
		t.Run(method, func(t *testing.T) {
			examples, min, nullable := readExamples(t, method)
			p, r := b.params(), b.result()
			for _, ex := range examples {
				params, result := exampleWire(t, method, ex)
				// Descend in arity to expose any stale optional fields.
				for n := len(params); n >= min; n-- {
					wire := canonicalWire(t, mustMarshal(t, params[:n]))
					decode(t, wire, p)
					checkJSON(t, p, wire)
				}
				if min > 0 {
					rejectReplacement(t, p, mustMarshal(t, params[:min-1]))
				}
				rejectReplacement(t, p, mustMarshal(t, append(params, json.RawMessage("false"))))
				for i := range params {
					bad := append([]json.RawMessage{}, params...)
					bad[i] = json.RawMessage("null")
					rejectReplacement(t, p, mustMarshal(t, bad))
				}
				want := canonicalWire(t, result)
				decode(t, want, r)
				checkJSON(t, r, want)
				rejectReplacement(t, r, []byte("123"))
				if nullable {
					decode(t, "null", r)
					checkJSON(t, r, "null")
				} else {
					rejectReplacement(t, r, []byte("null"))
				}
			}
		})
	}
}

// Some upstream examples contain more than 250 KiB of opaque payloads.
// Keep those intact in TestGeneratedCatalog. For mutation, shrink large
// data and object leaves while preserving all positional and array slots.
func mutationSeed(t testing.TB, wire []byte) []byte {
	if len(wire) <= 256 {
		return wire
	}
	switch wire[0] {
	case '{':
		return []byte(`{"height":9007199254740993,"items":[false,null]}`)
	case '"':
		return []byte(`"0x00"`)
	case '[':
		var items []json.RawMessage
		decode(t, string(wire), &items)
		for i, item := range items {
			items[i] = mutationSeed(t, item)
		}
		return mustMarshal(t, items)
	default:
		return wire
	}
}

func FuzzGeneratedCatalog(f *testing.F) {
	var methods []string
	for method := range bindings {
		methods = append(methods, method)
	}
	sort.Strings(methods)
	type sample struct {
		fresh func() any
		raw   []byte
	}
	var samples []sample
	for _, method := range methods {
		examples, _, _ := readExamples(f, method)
		for _, ex := range examples {
			params, result := exampleWire(f, method, ex)
			samples = append(samples, sample{bindings[method].params, mustMarshal(f, params)}, sample{bindings[method].result, result})
		}
	}
	const limit = 16 * 1024
	for i, s := range samples {
		seed := mutationSeed(f, s.raw)
		if len(seed) > limit {
			f.Fatalf("%T seed exceeds mutation size limit", s.fresh())
		}
		decode(f, string(seed), s.fresh())
		samples[i].raw = seed
		f.Add(uint16(i), seed)
	}
	f.Fuzz(func(t *testing.T, index uint16, wire []byte) {
		if len(wire) > limit {
			t.Skip()
		}
		s := samples[int(index)%len(samples)]
		dst := s.fresh()
		decode(t, string(s.raw), dst)
		before := mustMarshal(t, dst)
		if err := json.Unmarshal(wire, dst); err != nil {
			checkJSON(t, dst, string(before))
			return
		}
		encoded := string(mustMarshal(t, dst))
		again := s.fresh()
		decode(t, encoded, again)
		checkJSON(t, again, encoded)
	})
}
