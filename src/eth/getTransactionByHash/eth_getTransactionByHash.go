package eth

import "github.com/evmts/json-rpc/src/types"

// Returns the information about a transaction requested by transaction hash.
//
// Implements the eth_getTransactionByHash JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_getTransactionByHash"

// Params represents the parameters for eth_getTransactionByHash
type Params struct {
	// 32 byte hex value
	TransactionHash types.Hash `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(1, p.TransactionHash)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 1, &next.TransactionHash); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for eth_getTransactionByHash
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
