package eth

import "github.com/evmts/json-rpc/src/types"

// Returns the receipts of a block by number or hash.
//
// Implements the eth_getBlockReceipts JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_getBlockReceipts"

// Params represents the parameters for eth_getBlockReceipts
type Params struct {
	// Block number, tag, or block hash
	Block types.BlockSpec `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(1, p.Block)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 1, &next.Block); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for eth_getBlockReceipts
type Result struct {
	Value *[]types.Object `json:"-"`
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
