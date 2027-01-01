"""Checks for the bundle.

python3 check.py                     figures, captions, layout audit (needs only Pillow)
python3 check.py --movies DIR        also probe DIR/{state,product,engineering}.mp4 with ffprobe/ffmpeg
"""
import argparse, json, pathlib, re, subprocess
import kit, render

HERE = pathlib.Path(__file__).resolve().parent


def seconds(s):
    h, m, r = s.split(":")
    return int(h) * 3600 + int(m) * 60 + float(r)


def captions(name):
    text = (HERE / f"captions/{name}.vtt").read_text()
    assert text == render.vtt(name), f"{name}.vtt is stale"
    spans = [(seconds(a), seconds(b)) for a, b in re.findall(r"(\S+) --> (\S+)", text)]
    assert spans[0][0] == 0 and all(abs(a[1] - b[0]) < 0.002 for a, b in zip(spans, spans[1:])), "caption gap"
    for (a, b, s) in render.cues(name):
        assert len(kit.wrap(s)) <= 2, s
        assert len(s) / (b - a) <= 17.5, f"too fast: {s}"
    return spans[-1][1]


def layout(name):
    """Sample every 0.25 s: no text outside the frame margins, over the caption band, or over other text."""
    n = smallest = 0
    smallest = 99
    for sc in render.VIDEOS[name]:
        t = 0.0
        while t < sc.length:
            audit = []
            render.frame(sc, t, audit)
            for (x0, y0, x1, y1), s, size in audit:
                where = f"{name}/{sc.name} t={t:.2f} {s!r} {x0, y0, x1, y1}"
                assert x0 >= 48 and x1 <= kit.W - 48 and y0 >= 24 and y1 <= kit.H - 16, "outside margins " + where
                assert y1 <= kit.CAP_TOP or y0 >= kit.CAP_TOP, "crosses caption band " + where
                smallest = min(smallest, size)
            for i, (a, s, _) in enumerate(audit):
                for b, r, _ in audit[i + 1:]:
                    if min(a[2], b[2]) - max(a[0], b[0]) > 2 and min(a[3], b[3]) - max(a[1], b[1]) > 2:
                        raise AssertionError(f"text overlap {name}/{sc.name} t={t:.2f}: {s!r} / {r!r}")
            n += len(audit)
            t += 0.25
    return n, smallest


def movie(path, want):
    info = json.loads(subprocess.run(["ffprobe", "-v", "error", "-show_streams", "-show_format", "-count_packets", "-of", "json",
                                      str(path)], capture_output=True, text=True, check=True).stdout)
    assert [s["codec_type"] for s in info["streams"]] == ["video"], "expected exactly one stream, video"
    v, dur = info["streams"][0], float(info["format"]["duration"])
    assert (v["width"], v["height"], v["r_frame_rate"], v["pix_fmt"]) == (1280, 720, "30/1", "yuv420p"), v
    assert 45 <= dur <= 90.5 and abs(dur - want) < 0.05, dur
    assert int(v["nb_read_packets"]) == round(want * 30)
    r = subprocess.run(["ffmpeg", "-v", "error", "-threads", "1", "-i", str(path), "-f", "null", "-"], capture_output=True, text=True)
    assert r.returncode == 0 and not r.stderr, r.stderr
    return f"{dur:.2f} s, {v['nb_read_packets']} frames, 1280x720 at 30 fps, no audio, decodes cleanly"


def figures():
    m = json.loads((HERE / "data/measured.json").read_text())
    x = json.loads((HERE / "example/transcript.json").read_text())
    assert m["namespaces"] == {"debug": 5, "engine": 20, "eth": 40}
    assert m["commits_per_month"] == {"2025-10": 43, "2026-12": 2}
    s = m["spec_method_series"]
    assert (s[0][1], s[-1][1], len(m["spec_added"]), len(m["spec_removed"])) == (65, 94, 31, 2) and 65 + 31 - 2 == 94
    i = m["inferred"]
    assert sum(i.values()) == 149 and i["default"] == 103 == sum(m["default_shapes"].values())
    e = m["emitted_fields"]  # independent count, read from the committed generated Zig
    assert e == {"Quantity": 122, "Hash": 12, "BlockSpec": 8, "Address": 7} and i["Quantity"] + i["default"] == 122
    assert len(m["zig_parses"]) == 31 and sum(m["zig_parse_errors"].values()) == 34 == m["methods_with_non_identifier_params"]
    assert m["regenerated_identical"] == m["committed_generated_files"] == 204
    assert x["request"] == x["fixture_request"] and x["request_bytes"] == 115 and x["decoded"] == f"{int('0x56', 16)} wei"
    assert x["blockhash_request_matches"] and not x["result_parse_compiles"]


ap = argparse.ArgumentParser()
ap.add_argument("--movies", type=pathlib.Path)
a = ap.parse_args()
figures()
print("figures: consistent")
for name in render.VIDEOS:
    end = captions(name)
    n, small = layout(name)
    print(f"{name}: captions cover 0-{end:.1f} s without gaps; {n} text boxes clear, smallest type {small}px")
    if a.movies:
        print("  movie:", movie(a.movies / f"{name}.mp4", round(end * 30) / 30))
