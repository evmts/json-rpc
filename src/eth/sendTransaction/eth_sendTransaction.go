package eth

import "github.com/evmts/json-rpc/src/types"

// Signs and submits a transaction.
//
// Implements the eth_sendTransaction JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_sendTransaction"

// Params represents the parameters for eth_sendTransaction
type Params struct {
	// Transaction object generic to all types
	Transaction types.Object `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(1, p.Transaction)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 1, &next.Transaction); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for eth_sendTransaction
type Result struct {
	Value types.Hash `json:"-"`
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
