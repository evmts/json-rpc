package eth

import "github.com/evmts/json-rpc/src/types"

// Install a log filter in the server, allowing for later polling. Registers client interest in logs matching the filter, and returns an identifier.
//
// Implements the eth_newFilter JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_newFilter"

// Params represents the parameters for eth_newFilter
type Params struct {
	// filter
	Filter types.Object `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(1, p.Filter)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 1, &next.Filter); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for eth_newFilter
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
