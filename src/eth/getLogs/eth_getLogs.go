package eth

import "github.com/evmts/json-rpc/src/types"

// Returns an array of all logs matching the specified filter.
//
// Implements the eth_getLogs JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_getLogs"

// Params represents the parameters for eth_getLogs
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

// Result represents the result for eth_getLogs
type Result struct {
	Value []types.Json `json:"-"`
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
