package eth

import "github.com/evmts/json-rpc/src/types"

// Returns an EIP-191 signature over the provided data.
//
// Implements the eth_sign JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_sign"

// Params represents the parameters for eth_sign
type Params struct {
	// hex encoded address
	Address types.Address `json:"-"`
	// hex encoded bytes
	Message types.Data `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(2, p.Address, p.Message)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 2, &next.Address, &next.Message); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for eth_sign
type Result struct {
	Value types.Signature `json:"-"`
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
