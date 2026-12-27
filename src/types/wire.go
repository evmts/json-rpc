package types

import (
	"bytes"
	"encoding/json"
	"fmt"
	"regexp"
)

// Object and Json preserve nested data without converting numbers to float64.
type Object map[string]json.RawMessage
type Json = json.RawMessage

type Data string
type Data32 string
type PayloadId string
type Signature string
type Uint64 string
type Uint256 string
type BlockNumberOrTag string

var dataPattern = regexp.MustCompile("^0x[0-9a-f]*$")

// Require each wire type to supply its validator before it can use the
// shared codec. The same rule applies when sending and receiving a value.
type wireString interface {
	Data | Data32 | PayloadId | Signature | Uint64 | Uint256 | BlockNumberOrTag
	valid() bool
}

func (v Data) valid() bool             { return dataPattern.MatchString(string(v)) }
func (v Data32) valid() bool           { return len(v) <= 66 && dataPattern.MatchString(string(v)) }
func (v PayloadId) valid() bool        { return len(v) == 18 && dataPattern.MatchString(string(v)) }
func (v Signature) valid() bool        { return len(v) == 132 && dataPattern.MatchString(string(v)) }
func (v Uint64) valid() bool           { return len(v) <= 18 && IsQuantity(string(v)) }
func (v Uint256) valid() bool          { return len(v) <= 66 && IsQuantity(string(v)) }
func (v BlockNumberOrTag) valid() bool { return IsQuantity(string(v)) || IsBlockTag(string(v)) }

func encodeString[T wireString](v T) ([]byte, error) {
	if !v.valid() {
		return nil, fmt.Errorf("invalid %T", v)
	}
	return json.Marshal(string(v))
}

func decodeString[T wireString](data []byte, dst *T) error {
	var s string
	if err := json.Unmarshal(data, &s); err != nil {
		return err
	}
	if !T(s).valid() {
		return fmt.Errorf("invalid %T", *dst)
	}
	*dst = T(s)
	return nil
}

func (v Data) MarshalJSON() ([]byte, error)     { return encodeString(v) }
func (v *Data) UnmarshalJSON(data []byte) error { return decodeString(data, v) }

func (v Data32) MarshalJSON() ([]byte, error)     { return encodeString(v) }
func (v *Data32) UnmarshalJSON(data []byte) error { return decodeString(data, v) }

func (v PayloadId) MarshalJSON() ([]byte, error)     { return encodeString(v) }
func (v *PayloadId) UnmarshalJSON(data []byte) error { return decodeString(data, v) }

func (v Signature) MarshalJSON() ([]byte, error)     { return encodeString(v) }
func (v *Signature) UnmarshalJSON(data []byte) error { return decodeString(data, v) }

func (v Uint64) MarshalJSON() ([]byte, error)     { return encodeString(v) }
func (v *Uint64) UnmarshalJSON(data []byte) error { return decodeString(data, v) }

func (v Uint256) MarshalJSON() ([]byte, error)     { return encodeString(v) }
func (v *Uint256) UnmarshalJSON(data []byte) error { return decodeString(data, v) }

func (v BlockNumberOrTag) MarshalJSON() ([]byte, error)     { return encodeString(v) }
func (v *BlockNumberOrTag) UnmarshalJSON(data []byte) error { return decodeString(data, v) }

// MarshalValue also catches nil maps, slices and typed nil block selectors.
func MarshalValue(value any, nullable bool) ([]byte, error) {
	data, err := json.Marshal(value)
	if err == nil && !nullable && bytes.Equal(data, []byte("null")) {
		return nil, fmt.Errorf("missing required value")
	}
	return data, err
}

func UnmarshalValue(data []byte, dst any, nullable bool) error {
	if !nullable && bytes.Equal(bytes.TrimSpace(data), []byte("null")) {
		return fmt.Errorf("unexpected null")
	}
	if block, ok := dst.(*BlockSpec); ok {
		value, err := UnmarshalBlockSpec(data)
		if err == nil {
			*block = value
		}
		return err
	}
	return json.Unmarshal(data, dst)
}

// MarshalParams omits only absent trailing arguments. A hole would shift
// subsequent arguments into a different position.
func MarshalParams(min int, values ...any) ([]byte, error) {
	arr := make([]json.RawMessage, 0, len(values))
	for i, value := range values {
		raw, err := MarshalValue(value, i >= min)
		if err != nil {
			return nil, fmt.Errorf("parameter %d: %w", i, err)
		}
		if bytes.Equal(raw, []byte("null")) {
			continue
		}
		if len(arr) != i {
			return nil, fmt.Errorf("missing parameter %d", len(arr))
		}
		arr = append(arr, raw)
	}
	return json.Marshal(arr)
}

// UnmarshalParams is called with a fresh destination for each request.
func UnmarshalParams(data []byte, min int, fields ...any) error {
	var arr []json.RawMessage
	if err := json.Unmarshal(data, &arr); err != nil {
		return err
	}
	if arr == nil || len(arr) < min || len(arr) > len(fields) {
		return fmt.Errorf("expected an array of %d to %d parameters", min, len(fields))
	}
	for i, raw := range arr {
		if err := UnmarshalValue(raw, fields[i], false); err != nil {
			return fmt.Errorf("parameter %d: %w", i, err)
		}
	}
	return nil
}

// ObjectOrBool retains the JSON kind and all fields in either union branch.
type ObjectOrBool json.RawMessage

func (v ObjectOrBool) MarshalJSON() ([]byte, error) {
	raw := bytes.TrimSpace(v)
	if !json.Valid(raw) || !(raw[0] == '{' || raw[0] == 't' || raw[0] == 'f') {
		return nil, fmt.Errorf("expected an object or boolean")
	}
	return raw, nil
}

func (v *ObjectOrBool) UnmarshalJSON(data []byte) error {
	raw, err := ObjectOrBool(data).MarshalJSON()
	if err == nil {
		*v = append((*v)[:0], raw...)
	}
	return err
}
