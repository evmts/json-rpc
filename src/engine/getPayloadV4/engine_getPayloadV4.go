package engine

import "github.com/evmts/json-rpc/src/types"

// Obtains execution payload from payload build process
//
// Implements the engine_getPayloadV4 JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "engine_getPayloadV4"

// Params represents the parameters for engine_getPayloadV4
type Params struct {
	// 8 hex encoded bytes
	PayloadId types.PayloadId `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(1, p.PayloadId)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 1, &next.PayloadId); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for engine_getPayloadV4
type Result struct {
	Value types.Object `json:"-"`
}

func (r Result) MarshalJSON() ([]byte, error) {
	return types.MarshalValue(r.Value, false)
}

func (r *Result) UnmarshalJSON(data []byte) error {
	var next Result
	if err := types.UnmarshalValue(data, &next.Value, false); err != nil {
		return err
	}
	*r = next
	return nil
}
