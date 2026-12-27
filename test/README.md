# Consumer checks

Run these checks from the package root. Build the pinned execution-apis specification and run `zig build generate` first, following the repository instructions. The generated Go bindings and the JavaScript method table both come from that specification.

```sh
bun test ./test/*.test.js
bun run test:wire
go test -count=1 -tags generated,interop -coverpkg=./src/... ./test
```

`go test ./test` alone exercises the hand-written wire helpers without requiring generation. The generated method consumers use the `generated` build tag. The examples use in-memory messages and require no RPC endpoint.

`bun run test:wire` regenerates the bindings, runs the Go tests (including the shared Uint64 corpus) under the race detector and checks them with `go vet`. The included `interop` check requires Node.js on PATH. It streams requests from a Node.js consumer of `@tevm/json-rpc` into the generated Go bindings for `eth_getBalance`, `eth_getBlockByHash`, and `engine_getPayloadBodiesByRangeV1`. Each valid request is followed by two malformed requests. Go must agree with the JavaScript guards, re-encode accepted parameters exactly, and preserve the previous request after either failure.

The generated catalog test exercises every method in each namespace registry. It compares all permitted parameter counts and checks result nullability, failure atomicity and preservation of JSON number tokens. Sixteen values in the pinned OpenRPC examples violate the declared wire formats. The test checks those values as rejections, then checks the corresponding canonical inputs. It supplies a local example for `eth_simulateV1` and the omitted block argument for `eth_estimateGas`. The Go fuzz corpus uses smaller data and object values for mutation while retaining the positions in all arrays. The unmodified large payloads run in the catalog test. Checks cover wire encoding and decoding. Validation of every nested Ethereum object field falls outside these codecs.

`TestWirePatternLanguages` compares the anchored production regexes for addresses, hashes, quantities and data with independent finite-state contracts. It visits every reachable pair of states for every interval of equivalent input runes. This covers all finite lengths. Four intentionally incorrect patterns must produce distinguishing strings. This checks language equivalence assuming Go's `regexp/syntax` semantics. It does not verify the Go regex engine or the surrounding JSON decoder.

Use `FUZZ_SEED` and `FUZZ_RUNS` to replay the JavaScript properties and the interop stream. Go runs the seed corpus by default. To mutate inputs for one Go property or measure the consumer workloads, run the following commands.

```sh
go test -run '^$' -fuzz '^FuzzPrimitiveContracts$' -fuzztime 10s ./test
go test -tags generated -run '^$' -fuzz '^FuzzGeneratedCatalog$' -fuzztime 10s ./test
go test -tags generated -run '^$' -fuzz '^FuzzPayloadRangeArgumentOrder$' -fuzztime 10s ./test
go test -tags generated -run '^$' -bench . ./test
bun test/runtime.bench.js
```
