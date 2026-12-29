package eth

import "github.com/evmts/json-rpc/src/types"

// Returns information about a block by number.
//
// Implements the eth_getBlockByNumber JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_getBlockByNumber"

// Params represents the parameters for eth_getBlockByNumber
type Params struct {
	// Block number or tag
	Block types.BlockNumberOrTag `json:"-"`
	// hydrated
	HydratedTransactions bool `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(2, p.Block, p.HydratedTransactions)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 2, &next.Block, &next.HydratedTransactions); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for eth_getBlockByNumber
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
