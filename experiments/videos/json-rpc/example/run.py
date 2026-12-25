"""Build and run the tutorial example, compare it with the spec's fixtures, save transcript.json.

usage: python3 run.py --zig ZIG --repo JSON_RPC_CHECKOUT --spec EXECUTION_APIS_CHECKOUT --work EMPTY_DIR
Exits non-zero if any expectation fails. Makes no network calls.
"""
import argparse, json, os, pathlib, subprocess

HERE = pathlib.Path(__file__).resolve().parent
ADDR = "0x7dcd17433742f4c0ca53122ab541d0ba67fc27df"


def fixture(spec, name):
    lines = (spec / "tests/eth_getBalance" / name).read_text().splitlines()
    pick = lambda mark: next(l[3:] for l in lines if l.startswith(mark))
    return pick(">> "), pick("<< ")


def main():
    ap = argparse.ArgumentParser()
    for a in ("zig", "repo", "spec", "work"):
        ap.add_argument("--" + a, required=True, type=lambda p: pathlib.Path(p).resolve())
    a = ap.parse_args()
    a.work.mkdir(parents=True, exist_ok=True)
    env = dict(os.environ, ZIG_GLOBAL_CACHE_DIR=str(a.work / "zig-cache"))

    def build(name):
        return subprocess.run(
            [a.zig, "build-exe", "-j1", "--dep", "specs", f"-Mroot={HERE / (name + '.zig')}",
             f"-Mspecs={a.repo / 'src/root.zig'}", "--name", name],
            cwd=a.work, env=env, capture_output=True, text=True)

    def run(*args):
        r = subprocess.run([a.work / "balance", *args], capture_output=True, text=True)
        return r.returncode, r.stdout, (r.stderr.splitlines() or [""])[0]

    b = build("balance")
    assert b.returncode == 0, b.stderr
    want, reply = fixture(a.spec, "get-balance.io")
    want_hash, _ = fixture(a.spec, "get-balance-blockhash.io")
    block_hash = json.loads(want_hash)["params"][1]

    code, got, _ = run("request", ADDR, "latest")
    assert (code, got) == (0, want), got
    code, got_hash, _ = run("request", ADDR, block_hash)
    assert (code, got_hash) == (0, want_hash), got_hash
    code, wei, _ = run("decode", reply)
    assert (code, wei) == (0, "86 wei"), wei
    code, _, short = run("request", "0x7dcd", "latest")
    assert code != 0 and short == "error: InvalidAddressLength", short
    r = build("result_parse")
    notes = [l.split("note: ")[1] for l in r.stderr.splitlines() if "not a member" in l]
    assert r.returncode != 0 and len(notes) == 3, r.stderr

    version = subprocess.run([a.zig, "version"], capture_output=True, text=True).stdout.strip()
    out = {"zig": version, "address": ADDR, "request": got, "fixture_request": want,
           "request_bytes": len(got.encode()), "blockhash_request_matches": got_hash == want_hash,
           "fixture_reply": reply, "decoded": wei, "short_address_error": short,
           "result_parse_compiles": False, "result_parse_notes": notes}
    (HERE / "transcript.json").write_text(json.dumps(out, indent=1) + "\n")
    print("example OK:", len(got), "request bytes identical to fixture;", wei + ";", short)


main()
