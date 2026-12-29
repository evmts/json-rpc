package eth

import "github.com/evmts/json-rpc/src/types"

// Creates a filter in the node, allowing for later polling. Registers client interest in new transactions, and returns an identifier.
//
// Implements the eth_newPendingTransactionFilter JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_newPendingTransactionFilter"

// Params represents the parameters for eth_newPendingTransactionFilter
type Params struct {
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(0)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 0); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for eth_newPendingTransactionFilter
type Result struct {
	Value types.Quantity `json:"-"`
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
