package eth

import "github.com/evmts/json-rpc/src/types"

// Executes a sequence of message calls building on each other's state without creating transactions on the block chain, optionally overriding block and state data
//
// Implements the eth_simulateV1 JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_simulateV1"

// Params represents the parameters for eth_simulateV1
type Params struct {
	// Arguments for eth_simulate
	Payload types.Object `json:"-"`
	// Block number, tag, or block hash
	BlockTag types.BlockSpec `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(1, p.Payload, p.BlockTag)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 1, &next.Payload, &next.BlockTag); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for eth_simulateV1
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
