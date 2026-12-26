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

type wireString interface {
	Data | Data32 | PayloadId | Signature | Uint64 | Uint256 | BlockNumberOrTag
}

func valid[T wireString](v T) bool {
	s := string(v)
	switch any(v).(type) {
	case Data:
		return dataPattern.MatchString(s)
	case Data32:
		return len(s) <= 66 && dataPattern.MatchString(s)
	case PayloadId:
		return len(s) == 18 && dataPattern.MatchString(s)
	case Signature:
		return len(s) == 132 && dataPattern.MatchString(s)
	case Uint64:
		return len(s) <= 18 && IsQuantity(s)
	case Uint256:
		return len(s) <= 66 && IsQuantity(s)
	case BlockNumberOrTag:
		return IsQuantity(s) || IsBlockTag(s)
	}
	return false
}

func encodeString[T wireString](v T) ([]byte, error) {
	if !valid(v) {
		return nil, fmt.Errorf("invalid %T", v)
	}
	return json.Marshal(string(v))
}

func decodeString[T wireString](data []byte, dst *T) error {
	var s string
	if err := json.Unmarshal(data, &s); err != nil {
		return err
	}
	if !valid(T(s)) {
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
