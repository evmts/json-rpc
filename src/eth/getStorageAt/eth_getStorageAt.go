package eth

import "github.com/evmts/json-rpc/src/types"

// Returns the value from a storage position at a given address.
//
// Implements the eth_getStorageAt JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_getStorageAt"

// Params represents the parameters for eth_getStorageAt
type Params struct {
	// hex encoded address
	Address types.Address `json:"-"`
	// 32 hex encoded bytes
	StorageSlot types.Data32 `json:"-"`
	// Block number, tag, or block hash
	Block types.BlockSpec `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(3, p.Address, p.StorageSlot, p.Block)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 3, &next.Address, &next.StorageSlot, &next.Block); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for eth_getStorageAt
type Result struct {
	Value types.Data `json:"-"`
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
