package eth

import "github.com/evmts/json-rpc/src/types"

// Transaction fee history
//
// Implements the eth_feeHistory JSON-RPC method.

// Method is the JSON-RPC method name
const Method = "eth_feeHistory"

// Params represents the parameters for eth_feeHistory
type Params struct {
	// hex encoded unsigned integer
	BlockCount types.Quantity `json:"-"`
	// Block number or tag
	NewestBlock types.BlockNumberOrTag `json:"-"`
	// rewardPercentiles
	RewardPercentiles []float64 `json:"-"`
}

func (p Params) MarshalJSON() ([]byte, error) {
	return types.MarshalParams(3, p.BlockCount, p.NewestBlock, p.RewardPercentiles)
}

func (p *Params) UnmarshalJSON(data []byte) error {
	var next Params
	if err := types.UnmarshalParams(data, 3, &next.BlockCount, &next.NewestBlock, &next.RewardPercentiles); err != nil {
		return err
	}
	*p = next
	return nil
}

// Result represents the result for eth_feeHistory
type Result struct {
	Value types.Object `json:"-"`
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
