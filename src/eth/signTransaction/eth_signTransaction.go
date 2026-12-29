package eth

import "github.com/evmts/json-rpc/src/types"

// Returns an RLP encoded transaction signed by the specified account.
//
// Implements the eth_signTransaction JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_signTransaction"

// Params represents the parameters for eth_signTransaction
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

// Result represents the result for eth_signTransaction
type Result struct {
	Value types.Data `json:"-"`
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
