# json-rpc explainer videos

Three silent, captioned 1280x720 videos at 30 fps, drawn frame by frame with Pillow and encoded with ffmpeg.
Captions are burned into the picture and also written as WebVTT for later voiceover.

| Video | Length | Story |
| --- | --- | --- |
| State | 84.4 s | What the project is, what can and cannot be shown about adoption, and how far the spec has moved |
| Product | 82.6 s | Build an `eth_getBalance` request in Zig and prove it right against the official fixture |
| Engineering | 89.2 s | The same request from spec entry to wire bytes, and where the generator stops |

Subject: `evmts/json-rpc` at `91e167db12a5d4a0959635c51ca2c4205ae1c945`. Data read on 2026-12-25.

## Render and check

Needs Python 3.10+, Pillow and ffmpeg with libx264. Built with Python 3.13, Pillow 13.0.0, ffmpeg 6.1.
Fonts come from `/usr/share/fonts`: Inter and JetBrains Mono, falling back to DejaVu. No network, no repo needed.

    python3 render.py all              # writes out/{state,product,engineering}.mp4 and captions/*.vtt
    python3 render.py state --stills   # one PNG per caption, for review
    python3 check.py --movies out      # figures, caption timing, text overlap and clipping, stream probe

`check.py` without `--movies` skips the ffprobe part. Rendering uses one encoder thread.
The layout check was run with Inter and JetBrains Mono. Rerun it if the DejaVu fallback is used.

## Recompute the figures

    pip install --target zigpkg ziglang==0.17.1            # zigpkg/ziglang/zig
    SHA=91e167db12a5d4a0959635c51ca2c4205ae1c945
    PIN=c138ce09bc9d52cf5c4e77d077a23cb2bef96790
    curl -L https://codeload.github.com/evmts/json-rpc/tar.gz/$SHA | tar xz && mv json-rpc-$SHA repo
    git clone --bare https://github.com/evmts/json-rpc h.git
    git clone --bare https://github.com/ethereum/execution-apis ea.git
    cp -r repo regen && git -C ea.git archive $PIN | tar x -C regen/execution-apis
    (cd regen/execution-apis && bun install --frozen-lockfile --ignore-scripts && bun run build:spec)
    (cd regen && ../zigpkg/ziglang/zig build generate && ../zigpkg/ziglang/zig build test --summary all)

    python3 measure.py --repo repo --regen regen --history h.git --spec-git ea.git --zig zigpkg/ziglang/zig --check
    python3 excerpts.py repo --check
    python3 example/run.py --zig zigpkg/ziglang/zig --repo repo --spec regen/execution-apis --work /tmp/example

`run.py` rewrites `example/transcript.json`, which is where the Product video gets its terminal output.

## Sources

| On screen | Source | Dated |
| --- | --- | --- |
| Commits, dates, code excerpts, README claims | github.com/evmts/json-rpc at `91e167d` | 2026-12-18 |
| No release tags | `git ls-remote https://github.com/evmts/json-rpc 'refs/tags/*'` returned nothing | 2026-12-25 |
| Package not published | `https://registry.npmjs.org/@tevm%2fjson-rpc` returned 404 | 2026-12-25 |
| Monthly downloads of ox, viem, ethers, web3 | `https://registry.npmjs.org/-/v1/search?size=5&text=<name>`, field `downloads.monthly` | 2026-12-25 |
| viem depends on ox | `https://registry.npmjs.org/viem/latest` (2.58.15 lists ox 0.16.9) | 2026-12-21 |
| ox and viem ship RPC types | tarballs ox 1.10.7 (`rpcSchemas/eth.js`) and viem 2.58.15 (`types/eip1193`) | 2026-12-25 |
| 65 methods at the pin | github.com/ethereum/execution-apis at `c138ce0` | 2025-10-14 |
| 94 methods upstream | the same repository at `074c220`, YAML entries under `src/` | 2026-12-15 |
| Fixture request and reply | `tests/eth_getBalance/*.io` in execution-apis at `c138ce0` | 2025-10-14 |
| 41 tests pass | `zig build test --summary all`: 23 Zig tests, and 18 Bun tests | run 2026-12-25 |

The raw values are in `data/measured.json`, `data/public.json` and `example/transcript.json`.

## Limits

- Unavailable, and labelled so on screen: GitHub stars, forks and dependents (the API refused this repository from the
  authoring sandbox), downloads of `@tevm/json-rpc` (no package), and production users (no dated source located).
- npm downloads include build servers and indirect installs. They are not users.
- No Ethereum node was called. The reply in the Product video is the recorded fixture.
- Method counts for past months count top-level `- name:` entries. At the pin this gives 65, the same as the built spec.
- `zig ast-check` tests syntax only. The 31 files that pass it may still fail to compile when used.
