package engine

import "github.com/evmts/json-rpc/src/types"

// Given block hashes returns bodies of the corresponding execution payloads
//
// Implements the engine_getPayloadBodiesByHashV1 JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "engine_getPayloadBodiesByHashV1"

// Params represents the parameters for engine_getPayloadBodiesByHashV1
type Params struct {
	ArrayOfBlockHashes []types.Hash `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(1, p.ArrayOfBlockHashes)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 1, &next.ArrayOfBlockHashes); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for engine_getPayloadBodiesByHashV1
type Result struct {
	Value []types.Object `json:"-"`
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
