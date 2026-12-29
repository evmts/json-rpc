package eth

import "github.com/evmts/json-rpc/src/types"

// Returns the number of transactions in a block from a block matching the given block hash.
//
// Implements the eth_getBlockTransactionCountByHash JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_getBlockTransactionCountByHash"

// Params represents the parameters for eth_getBlockTransactionCountByHash
type Params struct {
	// 32 byte hex value
	BlockHash *types.Hash `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(0, p.BlockHash)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 0, &next.BlockHash); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for eth_getBlockTransactionCountByHash
type Result struct {
	Value *types.Quantity `json:"-"`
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
