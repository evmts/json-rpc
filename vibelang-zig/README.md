# VibeLang Zig pilot for json-rpc

The [manifest](../vibelang-zig.json) describes 4 regions on [the baseline](https://github.com/evmts/json-rpc/tree/0f4d17f7a248bdaf74d63185ca387e1869042073). Each declaration expands into the existing Zig at the specified lines. This is an opt-in experiment. The ordinary build still uses the tracked Zig directly.

## Reproduce

Use Python 3.9+ and a checkout of [VibeLang Zig at 41eb0f7f](https://github.com/smithersai/vibelang-zig/tree/41eb0f7f1dfc2427eae6dc1be5583203c5cd0396). Access to the toolkit is required. Set `KIT` to that checkout and run these commands at the root of this project.

```sh
export PYTHONPATH="$KIT"
python3 -m vibelang_zig check vibelang-zig.json
python3 -m vibelang_zig recover vibelang-zig.json
python3 -m vibelang_zig render vibelang-zig.json src/eth/methods.zig | cmp - src/eth/methods.zig
(cd "$KIT" && npm ci --ignore-scripts)
python3 -m vibelang_zig measure vibelang-zig.json | node "$KIT/count.cjs"
```

## Evidence

- `src/eth/methods.zig` passed Zig 0.17.1 `ast-check`.

Both forward and reverse passes reproduced the sampled code byte for byte. A repeat pass gave the same declarations. The checks cover syntax and generation. Run the normal project tests before switching a build to generated code.

| o200k_base tokens | Raw | Without source comments |
| --- | ---: | ---: |
| Original regions | 3157 | 3157 |
| Unique declaration files | 207 | 207 |
| Project manifest | 293 | 293 |

The authored input including the manifest uses **2,657 fewer tokens**. Counts use js-tiktoken 1.0.21. They exclude these notes, tooling, prompts and generated output. Checking both representations into this branch increases repository size.

## Checks and next test

- Forms with uniqueness checks — method.
- Reference checks — No cross-form links declared.

Test every tag through the method lookup in both directions, reject unknown RPC names and validate argument types against independent vectors.

To roll back the experiment, remove `vibelang-zig.json` and this pilot directory. No project build changes are needed.
