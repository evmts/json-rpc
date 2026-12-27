package verify

import (
	_ "embed"
	"encoding/json"
	"strconv"
	"strings"
	"testing"

	"github.com/evmts/json-rpc/src/types"
)

//go:embed uint64.txt
var corpus string

func TestUint64Corpus(t *testing.T) {
	lines := strings.Split(strings.TrimSuffix(corpus, "\n"), "\n")
	for i, line := range lines {
		expected, input, ok := strings.Cut(line, "|")
		if !ok {
			t.Fatalf("malformed row %d: %q", i+1, line)
		}
		raw, err := json.Marshal(input)
		if err != nil {
			t.Fatal(err)
		}
		var decoded types.Uint64
		decodeErr := json.Unmarshal(raw, &decoded)
		encoded, encodeErr := json.Marshal(types.Uint64(input))
		valid := expected != "-"
		if (decodeErr == nil) != valid || (encodeErr == nil) != valid {
			t.Fatalf("row %d %q: expected %s, decode=%v encode=%v", i+1, input, expected, decodeErr, encodeErr)
		}
		if valid {
			n, err := strconv.ParseUint(strings.TrimPrefix(string(decoded), "0x"), 16, 64)
			if err != nil || strconv.FormatUint(n, 10) != expected || string(decoded) != input || string(encoded) != string(raw) {
				t.Fatalf("row %d %q: expected %s, decoded=%q encoded=%s", i+1, input, expected, decoded, encoded)
			}
		}
	}
}
