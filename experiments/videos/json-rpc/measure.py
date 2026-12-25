"""Recompute every repository-derived figure used on screen and write (or --check) data/measured.json.

usage: python3 measure.py --repo CHECKOUT --regen REGENERATED_COPY --history JSON_RPC_GIT
                          --spec-git EXECUTION_APIS_GIT --zig ZIG [--check]
CHECKOUT is the pristine tree at the pinned SHA. REGENERATED_COPY is a second copy in which the spec
was built and `zig build generate` was run. The *_GIT paths are clones with full history.
"""
import argparse, collections, json, pathlib, re, subprocess, sys

SHA = "91e167db12a5d4a0959635c51ca2c4205ae1c945"
PIN = "c138ce09bc9d52cf5c4e77d077a23cb2bef96790"
UPSTREAM = "074c220c6a19b89f5c75642c23a44e036c35a60c"
OUT = pathlib.Path(__file__).resolve().parent / "data/measured.json"


def sh(*a):
    return subprocess.run([str(x) for x in a], capture_output=True, text=True, check=True).stdout


def infer(schema):
    """Same rules, same order as inferZigType in tools/generate.zig (lines 364-404)."""
    if "anyOf" in schema:
        return "BlockSpec"
    p = schema.get("pattern", "")
    for needle, name in (("{40}", "Address"), ("{64}", "Hash"), ("[1-9a-f]", "Quantity")):
        if needle in p:
            return name
    return "BlockTag" if "enum" in schema else "default"


def shape(schema):
    return schema.get("type") or ("oneOf" if "oneOf" in schema else "untyped")


def spec_methods(git, rev):
    names = set()
    for f in sh("git", "-C", git, "ls-tree", "-r", "--name-only", rev, "src").split():
        if f.endswith(".yaml") and "/schemas" not in f:
            names |= set(re.findall(r"^- name: (\S+)", sh("git", "-C", git, "show", f"{rev}:{f}"), re.M))
    return names


def main():
    ap = argparse.ArgumentParser()
    for a in ("repo", "regen", "history", "spec-git", "zig"):
        ap.add_argument("--" + a, required=True, type=lambda p: pathlib.Path(p).resolve())
    ap.add_argument("--check", action="store_true")
    a = ap.parse_args()
    m = {"sha": SHA, "spec_pin": PIN, "spec_upstream": UPSTREAM}

    spec = json.loads((a.regen / "execution-apis/openrpc.json").read_text())["methods"]
    m["namespaces"] = dict(collections.Counter(x["name"].split("_")[0] for x in spec))
    schemas = [s["schema"] for x in spec for s in x["params"] + [x["result"]]]
    m["inferred"] = dict(collections.Counter(map(infer, schemas)).most_common())
    m["default_shapes"] = dict(collections.Counter(shape(s) for s in schemas if infer(s) == "default").most_common())

    emitted = collections.Counter()
    parse = {}
    for f in sorted((a.repo / "src").glob("*/*/*_*.zig")):
        emitted.update(re.findall(r"^    [^/\n]*: types\.(\w+),$", f.read_text(), re.M))
        r = subprocess.run([a.zig, "ast-check", f], capture_output=True, text=True)
        parse[f.stem] = "ok" if r.returncode == 0 else r.stderr.splitlines()[0].split("error: ")[1]
    m["emitted_fields"] = dict(emitted.most_common())
    m["zig_parses"] = sorted(k for k, v in parse.items() if v == "ok")
    m["zig_parse_errors"] = dict(collections.Counter(v for v in parse.values() if v != "ok"))
    m["methods_with_non_identifier_params"] = sum(
        any(not p["name"].isidentifier() for p in x["params"]) for x in spec)

    gen = [p for ns in ("eth", "debug", "engine") for p in (a.repo / "src" / ns).rglob("*") if p.is_file()]
    gen += [a.repo / "src/JsonRpc.js", a.repo / "src/JsonRpc.zig"]
    m["committed_generated_files"] = len(gen)
    m["regenerated_identical"] = sum(
        p.read_bytes() == (a.regen / p.relative_to(a.repo)).read_bytes() for p in gen)

    months = collections.Counter(l[:7] for l in sh("git", "-C", a.history, "log", "--format=%aI", SHA).split())
    m["commits_per_month"] = dict(sorted(months.items()))
    old, new = spec_methods(a.spec_git, PIN), spec_methods(a.spec_git, UPSTREAM)
    m["spec_added"], m["spec_removed"] = sorted(new - old), sorted(old - new)
    series = [["2025-10-14", len(old)]]
    for y, mo in [(2025, 11), (2025, 12)] + [(2026, i) for i in range(1, 13)]:
        rev = sh("git", "-C", a.spec_git, "rev-list", "-1", "--first-parent",
                 f"--before={y}-{mo:02d}-01T00:00:00Z", UPSTREAM).strip()
        series.append([f"{y}-{mo:02d}-01", len(spec_methods(a.spec_git, rev))])
    m["spec_method_series"] = series + [["2026-12-15", len(new)]]

    text = json.dumps(m, indent=1) + "\n"
    if a.check:
        same = OUT.read_text() == text
        print("measured.json", "matches" if same else "DIFFERS")
        sys.exit(not same)
    OUT.parent.mkdir(exist_ok=True)
    OUT.write_text(text)


main()
