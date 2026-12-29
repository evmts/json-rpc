package debug

import "github.com/evmts/json-rpc/src/types"

// Returns an array of EIP-2718 binary-encoded receipts.
//
// Implements the debug_getRawReceipts JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "debug_getRawReceipts"

// Params represents the parameters for debug_getRawReceipts
type Params struct {
	// Block number or tag
	Block types.BlockNumberOrTag `json:"-"`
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

// Result represents the result for debug_getRawReceipts
type Result struct {
	Value []types.Data `json:"-"`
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
