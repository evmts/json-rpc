package debug

import "github.com/evmts/json-rpc/src/types"

// Returns an array of recent bad blocks that the client has seen on the network.
//
// Implements the debug_getBadBlocks JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "debug_getBadBlocks"

// Params represents the parameters for debug_getBadBlocks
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

// Result represents the result for debug_getBadBlocks
type Result struct {
	Value []types.Object `json:"-"`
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
