package eth

import "github.com/evmts/json-rpc/src/types"

// Returns the current maxPriorityFeePerGas per gas in wei.
//
// Implements the eth_maxPriorityFeePerGas JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_maxPriorityFeePerGas"

// Params represents the parameters for eth_maxPriorityFeePerGas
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

// Result represents the result for eth_maxPriorityFeePerGas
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
