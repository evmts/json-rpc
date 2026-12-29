package engine

import "github.com/evmts/json-rpc/src/types"

// Given a range of block numbers returns bodies of the corresponding execution payloads
//
// Implements the engine_getPayloadBodiesByRangeV1 JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "engine_getPayloadBodiesByRangeV1"

// Params represents the parameters for engine_getPayloadBodiesByRangeV1
type Params struct {
	// hex encoded 64 bit unsigned integer
	StartingBlockNumber types.Uint64 `json:"-"`
	// hex encoded 64 bit unsigned integer
	NumberOfBlocksToReturn types.Uint64 `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(2, p.StartingBlockNumber, p.NumberOfBlocksToReturn)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 2, &next.StartingBlockNumber, &next.NumberOfBlocksToReturn); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for engine_getPayloadBodiesByRangeV1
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
