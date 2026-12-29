package eth

import "github.com/evmts/json-rpc/src/types"

// Generates an access list for a transaction.
//
// Implements the eth_createAccessList JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_createAccessList"

// Params represents the parameters for eth_createAccessList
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

// Result represents the result for eth_createAccessList
type Result struct {
	Value types.Object `json:"-"`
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
