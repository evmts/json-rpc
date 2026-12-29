package eth

import "github.com/evmts/json-rpc/src/types"

// Returns information about a transaction by block hash and transaction index position.
//
// Implements the eth_getTransactionByBlockHashAndIndex JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_getTransactionByBlockHashAndIndex"

// Params represents the parameters for eth_getTransactionByBlockHashAndIndex
type Params struct {
	// 32 byte hex value
	BlockHash types.Hash `json:"-"`
	// hex encoded unsigned integer
	TransactionIndex types.Quantity `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(2, p.BlockHash, p.TransactionIndex)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 2, &next.BlockHash, &next.TransactionIndex); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for eth_getTransactionByBlockHashAndIndex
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
