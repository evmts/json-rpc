package eth

import "github.com/evmts/json-rpc/src/types"

// Uninstalls a filter with given id.
//
// Implements the eth_uninstallFilter JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_uninstallFilter"

// Params represents the parameters for eth_uninstallFilter
type Params struct {
	// hex encoded unsigned integer
	FilterIdentifier types.Quantity `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(1, p.FilterIdentifier)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 1, &next.FilterIdentifier); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for eth_uninstallFilter
type Result struct {
	Value bool `json:"-"`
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
