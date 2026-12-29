package eth

import "github.com/evmts/json-rpc/src/types"

// Generates and returns an estimate of how much gas is necessary to allow the transaction to complete.
//
// Implements the eth_estimateGas JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_estimateGas"

// Params represents the parameters for eth_estimateGas
type Params struct {
	// Transaction object generic to all types
	Transaction types.Object `json:"-"`
	// Block number or tag
	Block *types.BlockNumberOrTag `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(1, p.Transaction, p.Block)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 1, &next.Transaction, &next.Block); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for eth_estimateGas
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
