package eth

import "github.com/evmts/json-rpc/src/types"

// Returns the nonce of an account in the state. NOTE: The name eth_getTransactionCount reflects the historical fact that an account's nonce and sent transaction count were the same. After the Pectra fork, with the inclusion of EIP-7702, this is no longer true.
//
// Implements the eth_getTransactionCount JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_getTransactionCount"

// Params represents the parameters for eth_getTransactionCount
type Params struct {
	// hex encoded address
	Address types.Address `json:"-"`
	// Block number, tag, or block hash
	Block types.BlockSpec `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(2, p.Address, p.Block)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 2, &next.Address, &next.Block); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for eth_getTransactionCount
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
