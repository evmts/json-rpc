package engine

import "github.com/evmts/json-rpc/src/types"

// Runs execution payload validation
//
// Implements the engine_newPayloadV1 JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "engine_newPayloadV1"

// Params represents the parameters for engine_newPayloadV1
type Params struct {
	// Execution payload object V1
	ExecutionPayload types.Object `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(1, p.ExecutionPayload)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 1, &next.ExecutionPayload); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for engine_newPayloadV1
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
