# Consumer checks

Run these checks from the package root. Build the pinned execution-apis specification and run `zig build generate` first, following the repository instructions. The generated Go bindings and the JavaScript method table both come from that specification.

```sh
bun test ./test/*.test.js
go test -race -tags generated ./src/... ./test
go vet -tags generated ./test
```

`go test ./test` alone exercises the hand-written wire helpers without requiring generation. The generated method consumers use the `generated` build tag. The examples use in-memory messages and require no RPC endpoint.

Use `FUZZ_SEED` and `FUZZ_RUNS` to replay the JavaScript properties. Go runs the seed corpus by default. To mutate inputs for one Go property or measure the consumer workloads, run the following commands.

```sh
go test -tags generated -run '^$' -fuzz '^FuzzPayloadRangeArgumentOrder$' -fuzztime 10s ./test
go test -tags generated -run '^$' -bench . ./test
bun test/runtime.bench.js
```
