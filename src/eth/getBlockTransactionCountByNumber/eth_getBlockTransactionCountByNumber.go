package eth

import "github.com/evmts/json-rpc/src/types"

// Returns the number of transactions in a block matching the given block number.
//
// Implements the eth_getBlockTransactionCountByNumber JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_getBlockTransactionCountByNumber"

// Params represents the parameters for eth_getBlockTransactionCountByNumber
type Params struct {
	// Block number or tag
	Block *types.BlockNumberOrTag `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(0, p.Block)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 0, &next.Block); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for eth_getBlockTransactionCountByNumber
type Result struct {
	Value *types.Quantity `json:"-"`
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
