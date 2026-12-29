package engine

import "github.com/evmts/json-rpc/src/types"

// Runs execution payload validation
//
// Implements the engine_newPayloadV5 JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "engine_newPayloadV5"

// Params represents the parameters for engine_newPayloadV5
type Params struct {
	// Execution payload object V4
	ExecutionPayload types.Object `json:"-"`
	ExpectedBlobVersionedHashes []types.Hash `json:"-"`
	// 32 byte hex value
	ParentBeaconBlockRoot types.Hash `json:"-"`
	ExecutionRequests []types.Data `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(4, p.ExecutionPayload, p.ExpectedBlobVersionedHashes, p.ParentBeaconBlockRoot, p.ExecutionRequests)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 4, &next.ExecutionPayload, &next.ExpectedBlobVersionedHashes, &next.ParentBeaconBlockRoot, &next.ExecutionRequests); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for engine_newPayloadV5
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
