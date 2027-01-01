"""Cut the on-screen source excerpts out of a checkout, or --check that the stored ones still match it.

usage: python3 excerpts.py CHECKOUT [--check]
"""
import json, pathlib, sys

OUT = pathlib.Path(__file__).resolve().parent / "data/excerpts.json"
WANT = {
    "infer_address": ("tools/generate.zig", 381, 384),
    "infer_quantity": ("tools/generate.zig", 391, 394),
    "infer_default": ("tools/generate.zig", 402, 404),
    "params": ("src/eth/getBalance/eth_getBalance.zig", 24, 29),
    "address": ("src/types/Address.zig", 61, 67),
    "block": ("src/types/BlockSpec.zig", 46, 52),
    "broken": ("src/eth/getBlockByNumber/eth_getBlockByNumber.zig", 21, 22),
    "root": ("src/root.zig", 6, 10),
}
root = pathlib.Path(sys.argv[1])
got = {k: {"file": f, "first": a, "lines": (root / f).read_text().splitlines()[a - 1:b]} for k, (f, a, b) in WANT.items()}
if "--check" in sys.argv:
    same = got == json.loads(OUT.read_text())
    print("excerpts", "match" if same else "DIFFER")
    sys.exit(not same)
OUT.write_text(json.dumps(got, indent=1) + "\n")
