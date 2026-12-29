package eth

import "github.com/evmts/json-rpc/src/types"

// Polling method for the filter with the given ID (created using `eth_newFilter`). Returns an array of logs, block hashes, or transaction hashes since last poll, depending on the installed filter.
//
// Implements the eth_getFilterChanges JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_getFilterChanges"

// Params represents the parameters for eth_getFilterChanges
type Params struct {
	// hex encoded unsigned integer
	FilterIdentifier types.Quantity `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(1, p.FilterIdentifier)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 1, &next.FilterIdentifier); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for eth_getFilterChanges
type Result struct {
	Value []types.Json `json:"-"`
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
