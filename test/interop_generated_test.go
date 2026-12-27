//go:build generated && interop

package consumer_test

import (
	"bytes"
	"context"
	"encoding/json"
	"io"
	"os/exec"
	"testing"
	"time"

	bodies "github.com/evmts/json-rpc/src/engine/getPayloadBodiesByRangeV1"
	balance "github.com/evmts/json-rpc/src/eth/getBalance"
	block "github.com/evmts/json-rpc/src/eth/getBlockByHash"
)

func TestNodeRequestsThroughGeneratedGoBindings(t *testing.T) {
	// Use the public package entrypoint in a separate runtime. Keep the same Go
	// destination for each method throughout, including after invalid requests.
	ctx, cancel := context.WithTimeout(context.Background(), 2*time.Minute)
	defer cancel()
	cmd := exec.CommandContext(ctx, "node", "interop.mjs")
	out, err := cmd.StdoutPipe()
	if err != nil {
		t.Fatal(err)
	}
	var stderr bytes.Buffer
	cmd.Stderr = &stderr
	if err := cmd.Start(); err != nil {
		t.Fatal(err)
	}
	defer func() {
		out.Close()
		if err := cmd.Wait(); err != nil {
			t.Errorf("Node consumer: %v\n%s", err, stderr.Bytes())
		}
	}()

	fields := map[string]any{
		balance.Method: new(balance.Params),
		block.Method:   new(block.Params),
		bodies.Method:  new(bodies.Params),
	}
	previous := make(map[string]string)
	accepted, rejected := make(map[string]int), make(map[string]int)
	decoder := json.NewDecoder(out)
	for id := 1; ; id++ {
		var item struct {
			Request struct {
				JSONRPC string
				ID      int
				Method  string
				Params  json.RawMessage
			}
			Valid bool
		}
		if err := decoder.Decode(&item); err == io.EOF {
			break
		} else if err != nil {
			t.Fatal(err)
		}
		r := item.Request
		dst := fields[r.Method]
		if r.JSONRPC != "2.0" || r.ID != id || dst == nil {
			t.Fatalf("unexpected request %d: %+v", id, r)
		}
		err := json.Unmarshal(r.Params, dst)
		if (err == nil) != item.Valid {
			t.Fatalf("request %d %s %s: JS valid=%t, Go error=%v", id, r.Method, r.Params, item.Valid, err)
		}
		if item.Valid {
			accepted[r.Method]++
			previous[r.Method] = string(r.Params)
			if p, ok := dst.(*bodies.Params); ok {
				// A symmetric swap in both Go codecs could otherwise round-trip.
				checkJSON(t, []any{p.StartingBlockNumber, p.NumberOfBlocksToReturn}, string(r.Params))
			}
		} else {
			rejected[r.Method]++
		}
		checkJSON(t, dst, previous[r.Method])
	}
	for method := range fields {
		if accepted[method] == 0 || rejected[method] != 2*accepted[method] {
			t.Fatalf("%s: incomplete stream (%d accepted, %d rejected)", method, accepted[method], rejected[method])
		}
		t.Logf("%s: %d accepted, %d rejected", method, accepted[method], rejected[method])
	}
}
