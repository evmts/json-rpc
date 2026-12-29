package eth

import "github.com/evmts/json-rpc/src/types"

// Returns information about a transaction by block number and transaction index position.
//
// Implements the eth_getTransactionByBlockNumberAndIndex JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_getTransactionByBlockNumberAndIndex"

// Params represents the parameters for eth_getTransactionByBlockNumberAndIndex
type Params struct {
	// Block number or tag
	Block types.BlockNumberOrTag `json:"-"`
	// hex encoded unsigned integer
	TransactionIndex types.Quantity `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(2, p.Block, p.TransactionIndex)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 2, &next.Block, &next.TransactionIndex); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for eth_getTransactionByBlockNumberAndIndex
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
