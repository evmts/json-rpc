package engine

import "github.com/evmts/json-rpc/src/types"

// Updates the forkchoice state
//
// Implements the engine_forkchoiceUpdatedV1 JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "engine_forkchoiceUpdatedV1"

// Params represents the parameters for engine_forkchoiceUpdatedV1
type Params struct {
	// Forkchoice state object V1
	ForkchoiceState types.Object `json:"-"`
	// Payload attributes object V1
	PayloadAttributes *types.Object `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(1, p.ForkchoiceState, p.PayloadAttributes)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 1, &next.ForkchoiceState, &next.PayloadAttributes); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for engine_forkchoiceUpdatedV1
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
