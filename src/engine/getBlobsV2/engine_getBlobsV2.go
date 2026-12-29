package engine

import "github.com/evmts/json-rpc/src/types"

// Fetch blobs from the blob mempool
//
// Implements the engine_getBlobsV2 JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "engine_getBlobsV2"

// Params represents the parameters for engine_getBlobsV2
type Params struct {
	BlobVersionedHashes []types.Hash `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(1, p.BlobVersionedHashes)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 1, &next.BlobVersionedHashes); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for engine_getBlobsV2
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
