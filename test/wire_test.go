package consumer_test

import (
	"encoding/json"
	"errors"
	"strings"
	"testing"

	"github.com/evmts/json-rpc/src/types"
)

func checkJSON(t testing.TB, value any, want string) {
	t.Helper()
	got, err := json.Marshal(value)
	if err != nil || string(got) != want {
		t.Fatalf("marshal %T: got %s, %v; want %s", value, got, err, want)
	}
}

func decode(t testing.TB, input string, dst any) {
	t.Helper()
	if err := json.Unmarshal([]byte(input), dst); err != nil {
		t.Fatalf("decode %s into %T: %v", input, dst, err)
	}
}

func requireError(t testing.TB, err error, fragment string) {
	t.Helper()
	if err == nil || !strings.Contains(err.Error(), fragment) {
		t.Fatalf("want error containing %q, got %v", fragment, err)
	}
}

func TestTrailingTypedNilsAreOmittedTogether(t *testing.T) {
	var options *types.Object
	var data []types.Data
	var selector *types.BlockSpecNumber
	got, err := types.MarshalParams(1, types.Quantity("0x1"), options, data, selector)
	if err != nil || string(got) != "[\"0x1\"]" {
		t.Fatalf("optional suffix: %s, %v", got, err)
	}
}

func TestFalseAndEmptyContainersOccupyPositions(t *testing.T) {
	got, err := types.MarshalParams(0, false, "", types.Object{}, []string{}, types.Quantity("0x0"))
	if err != nil || string(got) != "[false,\"\",{},[],\"0x0\"]" {
		t.Fatalf("present arguments: %s, %v", got, err)
	}
}

func TestFirstOptionalHoleIsReported(t *testing.T) {
	_, err := types.MarshalParams(1, true, nil, nil, false)
	requireError(t, err, "missing parameter 1")
}

func TestRequiredNilMapIsNotAnEmptyObject(t *testing.T) {
	var obj types.Object
	_, err := types.MarshalParams(2, true, obj)
	requireError(t, err, "parameter 1")
}

func TestRawJSONNullCannotSatisfyRequiredValue(t *testing.T) {
	_, err := types.MarshalValue(types.Json(" \tnull\n"), false)
	requireError(t, err, "missing required value")
}

func TestOptionalInvalidValueIsNotSilentlyOmitted(t *testing.T) {
	_, err := types.MarshalParams(1, true, types.Uint64("0x01"))
	requireError(t, err, "parameter 1")
	var cause *json.MarshalerError
	if !errors.As(err, &cause) {
		t.Fatalf("lost marshal error: %v", err)
	}
}

func TestRawParameterNumbersAreNeverRounded(t *testing.T) {
	const input = "[{\"height\":9007199254740993,\"ratio\":1.2300e+15},[12345678901234567890]]"
	var obj types.Object
	var raw types.Json
	if err := types.UnmarshalParams([]byte(input), 2, &obj, &raw); err != nil {
		t.Fatal(err)
	}
	got, err := types.MarshalParams(2, obj, raw)
	if err != nil || string(got) != input {
		t.Fatalf("lossy JSON round trip: %s, %v", got, err)
	}
}

func TestMissingRequiredSuffixDoesNotDecodePrefix(t *testing.T) {
	quantity := types.Quantity("0x9")
	var flag bool
	err := types.UnmarshalParams([]byte("[\"0x2\"]"), 2, &quantity, &flag)
	requireError(t, err, "expected an array")
	if quantity != "0x9" {
		t.Fatalf("prefix changed on arity error: %s", quantity)
	}
}

func TestExcessArgumentsRejectedBeforeConversion(t *testing.T) {
	var flag bool
	err := types.UnmarshalParams([]byte("[\"invalid\",true]"), 1, &flag)
	requireError(t, err, "expected an array")
}

func TestOptionalExplicitNullIsNotOmission(t *testing.T) {
	var obj types.Object
	var flag *bool
	err := types.UnmarshalParams([]byte("[{}, null]"), 1, &obj, &flag)
	requireError(t, err, "parameter 1")
	requireError(t, err, "unexpected null")
}

func TestOptionalPointerAllocatedForFalse(t *testing.T) {
	var flag *bool
	if err := types.UnmarshalParams([]byte("[false]"), 0, &flag); err != nil {
		t.Fatal(err)
	}
	if flag == nil || *flag {
		t.Fatalf("expected present false, got %v", flag)
	}
}

func TestParameterTypeErrorPreservesDecoderCause(t *testing.T) {
	var flag bool
	var obj types.Object
	err := types.UnmarshalParams([]byte("[true,[]]"), 2, &flag, &obj)
	requireError(t, err, "parameter 1")
	var cause *json.UnmarshalTypeError
	if !errors.As(err, &cause) || cause.Value != "array" {
		t.Fatalf("lost array mismatch: %v", err)
	}
}

func TestNullableNullClearsPreviousObject(t *testing.T) {
	obj := types.Object{"old": types.Json("7")}
	if err := types.UnmarshalValue([]byte("\n null "), &obj, true); err != nil || obj != nil {
		t.Fatalf("nullable object retained: %v, %v", obj, err)
	}
	got, err := types.MarshalValue(obj, true)
	if err != nil || string(got) != "null" {
		t.Fatalf("nullable object: %s, %v", got, err)
	}
}

func TestRequiredNullPreservesExistingDestination(t *testing.T) {
	obj := types.Object{"name": types.Json("\"token\"")}
	err := types.UnmarshalValue([]byte("\t null\r\n"), &obj, false)
	requireError(t, err, "unexpected null")
	checkJSON(t, obj, "{\"name\":\"token\"}")
}

func TestUnionCopiesBorrowedInput(t *testing.T) {
	data := []byte("  {\"size\":9007199254740993} \n")
	var status types.ObjectOrBool
	if err := status.UnmarshalJSON(data); err != nil {
		t.Fatal(err)
	}
	for i := range data {
		data[i] = ' '
	}
	checkJSON(t, status, "{\"size\":9007199254740993}")
}

func TestUnionSwitchFromObjectToBooleanDropsOldFields(t *testing.T) {
	var status types.ObjectOrBool
	decode(t, "{\"stage\":\"loading\"}", &status)
	decode(t, "false", &status)
	checkJSON(t, status, "false")
}

func TestUnionRejectsArrayWithoutLosingPreviousBranch(t *testing.T) {
	status := types.ObjectOrBool("true")
	if err := json.Unmarshal([]byte("[]"), &status); err == nil {
		t.Fatal("array accepted as object")
	}
	checkJSON(t, status, "true")
}

func TestUnionChecksSyntaxBeyondOpeningBrace(t *testing.T) {
	status := types.ObjectOrBool("{\"stage\":}")
	if _, err := status.MarshalJSON(); err == nil {
		t.Fatal("malformed object emitted")
	}
}

func TestUnionDoesNotTreatBooleanTextAsBoolean(t *testing.T) {
	var status types.ObjectOrBool
	if err := json.Unmarshal([]byte("\"false\""), &status); err == nil {
		t.Fatal("quoted boolean accepted")
	}
}

func TestUnionZeroValueFailsWithoutPanic(t *testing.T) {
	var status types.ObjectOrBool
	if _, err := json.Marshal(status); err == nil {
		t.Fatal("empty union emitted")
	}
}

func TestBlockSpecPrefersHashWhenBothFormatsMatch(t *testing.T) {
	s := "0x" + strings.Repeat("f", 64)
	got, err := types.NewBlockSpec(s)
	if err != nil || got != (types.BlockSpecHash{Hash: types.Hash(s)}) {
		t.Fatalf("ambiguous selector: %#v, %v", got, err)
	}
}

func TestBlockSpecLongNumberIsNotTruncatedToHashWidth(t *testing.T) {
	s := "0x1" + strings.Repeat("0", 80)
	got, err := types.NewBlockSpec(s)
	if err != nil || got != (types.BlockSpecNumber{Number: types.Quantity(s)}) {
		t.Fatalf("long number: %#v, %v", got, err)
	}
}

func TestBlockSpecDecodesEscapedTagBeforeDispatch(t *testing.T) {
	selector, err := types.UnmarshalBlockSpec([]byte("\"s\\u0061fe\""))
	if err != nil || selector != (types.BlockSpecTag{Tag: types.BlockTagSafe}) {
		t.Fatalf("escaped tag: %#v, %v", selector, err)
	}
}

func TestBlockSpecFailedReplacementIsAtomic(t *testing.T) {
	var selector types.BlockSpec = types.BlockSpecTag{Tag: types.BlockTagPending}
	if err := types.UnmarshalValue([]byte("\"0x00\""), &selector, false); err == nil {
		t.Fatal("accepted noncanonical number")
	}
	checkJSON(t, selector, "\"pending\"")
}

func TestBlockNumberOrTagRejectsZeroPaddedHash(t *testing.T) {
	s := "\"0x" + strings.Repeat("0", 64) + "\""
	var number types.BlockNumberOrTag
	if err := json.Unmarshal([]byte(s), &number); err == nil {
		t.Fatal("hash accepted by number-or-tag selector")
	}
}

func TestBlockNumberOrTagRetainsUnboundedQuantity(t *testing.T) {
	s := "0x" + strings.Repeat("a", 90)
	checkJSON(t, types.BlockNumberOrTag(s), "\""+s+"\"")
}

func TestData32AllowsShortPaddedBytes(t *testing.T) {
	var data types.Data32
	decode(t, "\"0x000a\"", &data)
	checkJSON(t, data, "\"0x000a\"")
}

func TestSignatureRequiresExactlySixtyFiveBytes(t *testing.T) {
	for _, n := range []int{128, 130, 132} {
		value := types.Signature("0x" + strings.Repeat("a", n))
		_, err := json.Marshal(value)
		if (err == nil) != (n == 130) {
			t.Fatalf("%d hex digits: %v", n, err)
		}
	}
}

func TestPayloadIDRejectsUppercaseWithoutOverwritingValue(t *testing.T) {
	id := types.PayloadId("0x0011223344556677")
	if err := json.Unmarshal([]byte("\"0x00112233445566AA\""), &id); err == nil {
		t.Fatal("uppercase payload ID accepted")
	}
	checkJSON(t, id, "\"0x0011223344556677\"")
}

func TestAddressCaseSurvivesNestedObjectEncoding(t *testing.T) {
	const text = "0x0123456789aBCdeF0123456789aBCdeF01234567"
	address, err := types.NewAddress(text)
	if err != nil {
		t.Fatal(err)
	}
	checkJSON(t, struct {
		To types.Address `json:"to"`
	}{To: address}, "{\"to\":\""+text+"\"}")
}

func TestBlockSpecInvalidUnionMembersPreservePreviousValue(t *testing.T) {
	var previous types.BlockSpec = types.BlockSpecNumber{Number: "0x12"}
	for _, text := range []string{
		"", "0x", "0x00", "0x" + strings.Repeat("a", 63) + "G",
	} {
		raw := mustMarshal(t, text)
		if _, err := types.NewBlockSpec(text); err == nil {
			t.Fatalf("constructed invalid selector %q", text)
		}
		if err := types.UnmarshalValue(raw, &previous, false); err == nil {
			t.Fatalf("decoded invalid selector %q", text)
		}
		checkJSON(t, previous, `"0x12"`)
	}
	for _, raw := range []string{"0", "{}", "[]", "true", `"latest`} {
		if err := types.UnmarshalValue([]byte(raw), &previous, false); err == nil {
			t.Fatalf("decoded non-string or incomplete selector %s", raw)
		}
		checkJSON(t, previous, `"0x12"`)
	}
	if err := types.UnmarshalValue([]byte(`"finalized"`), &previous, false); err != nil {
		t.Fatal(err)
	}
	if previous != (types.BlockSpecTag{Tag: types.BlockTagFinalized}) {
		t.Fatalf("replacement tag failed: %#v", previous)
	}
}

func TestParamsRejectMalformedArraysBeforeConvertingArguments(t *testing.T) {
	for _, raw := range []string{`{"value":1}`, `[1,`, `[1] [2]`, "1"} {
		value := 42
		if err := types.UnmarshalParams([]byte(raw), 1, &value); err == nil || value != 42 {
			t.Fatalf("invalid params %s: value=%d err=%v", raw, value, err)
		}
	}
}
