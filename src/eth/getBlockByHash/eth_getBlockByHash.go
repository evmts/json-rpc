package eth

import "github.com/evmts/json-rpc/src/types"

// Returns information about a block by hash.
//
// Implements the eth_getBlockByHash JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_getBlockByHash"

// Params represents the parameters for eth_getBlockByHash
type Params struct {
	// 32 byte hex value
	BlockHash types.Hash `json:"-"`
	// hydrated
	HydratedTransactions bool `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(2, p.BlockHash, p.HydratedTransactions)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 2, &next.BlockHash, &next.HydratedTransactions); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for eth_getBlockByHash
type Result struct {
	Value *types.Object `json:"-"`
}

func (r Result) MarshalJSON() ([]byte, error) {
	return types.MarshalValue(r.Value, true)
}

func (r *Result) UnmarshalJSON(data []byte) error {
	var next Result
	if err := types.UnmarshalValue(data, &next.Value, true); err != nil {
		return err
	}
	*r = next
	return nil
}
