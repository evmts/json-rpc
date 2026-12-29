package engine

import "github.com/evmts/json-rpc/src/types"

// Exchanges list of supported Engine API methods
//
// Implements the engine_exchangeCapabilities JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "engine_exchangeCapabilities"

// Params represents the parameters for engine_exchangeCapabilities
type Params struct {
	ConsensusClientMethods []string `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(1, p.ConsensusClientMethods)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 1, &next.ConsensusClientMethods); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for engine_exchangeCapabilities
type Result struct {
	Value []string `json:"-"`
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
