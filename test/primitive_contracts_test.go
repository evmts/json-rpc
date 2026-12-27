package consumer_test

import (
	"encoding/hex"
	"encoding/json"
	"math/big"
	"strings"
	"testing"

	"github.com/evmts/json-rpc/src/types"
)

type primitive interface {
	~string
	String() string
	Validate() error
}

// Start from a valid receiver so accepting null or partially writing an
// invalid replacement can't masquerade as success on a zero value.
func checkPrimitive[T primitive](t *testing.T, text string, want bool, original T, is func(string) bool, newValue func(string) (T, error)) {
	t.Helper()
	value, err := newValue(text)
	validation := T(text).Validate()
	if is(text) != want || (err == nil) != want || (validation == nil) != want {
		t.Fatalf("%T(%q): want valid=%t, predicate=%t, constructor=%v, validation=%v", original, text, want, is(text), err, validation)
	}
	if want && (value != T(text) || value.String() != text) {
		t.Fatalf("%T constructor changed %q into %q", original, text, value)
	}
	checkStringCodec(t, text, want, original)
}

func checkStringCodec[T ~string](t *testing.T, text string, want bool, original T) {
	t.Helper()
	raw := mustMarshal(t, text)
	encoded, encodeErr := json.Marshal(T(text))
	current := original
	decodeErr := json.Unmarshal(raw, &current)
	if (encodeErr == nil) != want || (decodeErr == nil) != want {
		t.Fatalf("%T(%q): want valid=%t, encode=%v, decode=%v", original, text, want, encodeErr, decodeErr)
	}
	if !want && current != original {
		t.Fatalf("%T changed from %q to %q after rejecting %q", original, original, current, text)
	}
	if want && (string(encoded) != string(raw) || string(current) != text) {
		t.Fatalf("%T changed %q: encoded %s, decoded %q", original, text, encoded, current)
	}
}

func FuzzPrimitiveContracts(f *testing.F) {
	const address = "0x0123456789abcdef0123456789ABCDEF01234567"
	hash := "0x" + strings.Repeat("fa", 32)
	for _, s := range []string{
		"", "earliest", "finalized", "safe", "latest", "pending", "Latest", "latest\x00",
		address, address[:41], address + "0", hash, hash[:65], hash + "0", "0x" + strings.ToUpper(hash[2:]),
		"0x", "0x0", "0x00", "0xf", "0xF", "0x1\n", "0x-1", "0X1", "0x１",
		"0x" + strings.Repeat("A", 64), "0x" + strings.Repeat("0", 64),
		"0x1" + strings.Repeat("0", 64), "0x" + strings.Repeat("ab", 65),
		"0x0000000000000001", "0xffffffffffffffff", "0x10000000000000000",
	} {
		f.Add(s)
	}
	f.Fuzz(func(t *testing.T, text string) {
		if len(text) > 4096 {
			t.Skip()
		}
		// Use decoders and numeric canonicalization independent of the wire regexes.
		digits, prefixed := strings.CutPrefix(text, "0x")
		decoded, err := hex.DecodeString(digits)
		isAddress := prefixed && err == nil && len(decoded) == 20
		isHash := prefixed && err == nil && len(decoded) == 32 && hex.EncodeToString(decoded) == digits
		number, ok := new(big.Int).SetString(digits, 16)
		quantity := prefixed && ok && number.Sign() >= 0 && number.Text(16) == digits
		tag := text == "earliest" || text == "finalized" || text == "safe" || text == "latest" || text == "pending"

		checkPrimitive(t, text, isAddress, types.Address(address), types.IsAddress, types.NewAddress)
		checkPrimitive(t, text, isHash, types.Hash(hash), types.IsHash, types.NewHash)
		checkPrimitive(t, text, quantity, types.Quantity("0x7"), types.IsQuantity, types.NewQuantity)
		checkPrimitive(t, text, tag, types.BlockTagSafe, types.IsBlockTag, types.NewBlockTag)
		checkStringCodec(t, text, tag || quantity, types.BlockNumberOrTag("pending"))
		checkStringCodec(t, text, quantity && number.BitLen() <= 64, types.Uint64("0x2"))
		checkStringCodec(t, text, quantity && number.BitLen() <= 256, types.Uint256("0x3"))

		// Data allows an odd number of nibbles. Pad only the decoder's input.
		padded := digits
		if len(padded)%2 != 0 {
			padded = "0" + padded
		}
		data, err := hex.DecodeString(padded)
		valid := prefixed && err == nil && hex.EncodeToString(data) == padded
		checkStringCodec(t, text, valid, types.Data("0x"))
		checkStringCodec(t, text, valid && len(digits) <= 64, types.Data32("0x01"))
		checkStringCodec(t, text, valid && len(digits) == 16, types.PayloadId("0x0000000000000000"))
		checkStringCodec(t, text, valid && len(digits) == 130, types.Signature("0x"+strings.Repeat("1", 130)))
	})
}

func TestPrimitiveRejectsNonStringsAtomically(t *testing.T) {
	for _, tc := range []struct {
		dst   any
		value string
	}{
		{new(types.Address), "0x" + strings.Repeat("fe", 20)},
		{new(types.Hash), "0x" + strings.Repeat("af", 32)},
		{new(types.BlockTag), "pending"},
		{new(types.Quantity), "0x1"},
		{new(types.Data), "0x0"},
		{new(types.Data32), "0x0"},
		{new(types.PayloadId), "0x0000000000000001"},
		{new(types.Signature), "0x" + strings.Repeat("1", 130)},
		{new(types.Uint64), "0x2"},
		{new(types.Uint256), "0x3"},
		{new(types.BlockNumberOrTag), "latest"},
	} {
		original := string(mustMarshal(t, tc.value))
		decode(t, original, tc.dst)
		for _, raw := range []string{"0", "null", "false", "[]", "{}"} {
			if err := json.Unmarshal([]byte(raw), tc.dst); err == nil {
				t.Fatalf("%T accepted %s", tc.dst, raw)
			}
			checkJSON(t, tc.dst, original)
		}
	}
}
