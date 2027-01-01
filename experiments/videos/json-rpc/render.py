"""Render entry point.

usage: python3 render.py [state|product|engineering|all] [--out DIR] [--stills]
--stills writes one PNG near the end of each caption instead of a movie. WebVTT is always rewritten.
"""
import argparse, pathlib, subprocess
import kit
import scenes_state, scenes_product, scenes_engineering

HERE = pathlib.Path(__file__).resolve().parent
VIDEOS = {"state": scenes_state.SCENES, "product": scenes_product.SCENES, "engineering": scenes_engineering.SCENES}


def cues(name):
    base, out = 0.0, []
    for sc in VIDEOS[name]:
        for at, sec, text in zip(sc.at, sc.secs, sc.captions):
            out.append((base + at, base + at + sec, text))
        base += sc.length
    return out


def stamp(s):
    ms = round(s * 1000)
    return f"{ms // 3600000:02d}:{ms // 60000 % 60:02d}:{ms // 1000 % 60:02d}.{ms % 1000:03d}"


def vtt(name):
    body = [f"{i}\n{stamp(a)} --> {stamp(b)}\n" + "\n".join(kit.wrap(t)) + "\n" for i, (a, b, t) in enumerate(cues(name), 1)]
    return "WEBVTT\n\n" + "\n".join(body)


def frame(sc, t, audit=None):
    c = kit.Canvas(audit)
    sc.draw(c, t, sc.at)
    idx = max(i for i, a in enumerate(sc.at) if t >= a - 1e-6)
    c.caption(kit.wrap(sc.captions[idx]))
    return c.img


def frames(name):
    """Scene boundaries are snapped to frames; every frame carries a caption."""
    base, n = 0.0, 0
    for sc in VIDEOS[name]:
        end = round((base + sc.length) * kit.FPS)
        while n < end:
            yield frame(sc, max(0.0, n / kit.FPS - base))
            n += 1
        base += sc.length


def movie(name, out):
    cmd = ["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{kit.W}x{kit.H}",
           "-r", str(kit.FPS), "-i", "-", "-an", "-vf", "scale=out_color_matrix=bt709:out_range=tv", "-c:v", "libx264",
           "-threads", "1", "-x264-params", "threads=1", "-preset", "medium", "-crf", "17", "-pix_fmt", "yuv420p",
           "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-movflags", "+faststart", str(out)]
    p = subprocess.Popen(cmd, stdin=subprocess.PIPE)
    n = 0
    for img in frames(name):
        p.stdin.write(img.tobytes())
        n += 1
    p.stdin.close()
    if p.wait():
        raise SystemExit("ffmpeg failed")
    print(f"{out}: {n} frames, {n / kit.FPS:.2f} s")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("which", nargs="?", default="all", choices=[*VIDEOS, "all"])
    ap.add_argument("--out", type=pathlib.Path, default=HERE / "out")
    ap.add_argument("--stills", action="store_true")
    a = ap.parse_args()
    a.out.mkdir(parents=True, exist_ok=True)
    (HERE / "captions").mkdir(exist_ok=True)
    for name in VIDEOS if a.which == "all" else [a.which]:
        (HERE / f"captions/{name}.vtt").write_text(vtt(name))
        if a.stills:
            for s, sc in enumerate(VIDEOS[name]):
                for i, (at, sec) in enumerate(zip(sc.at, sc.secs)):
                    frame(sc, at + sec - 0.1).save(a.out / f"{name}-{s}{sc.name}-{i}.png")
        else:
            movie(name, a.out / f"{name}.mp4")


if __name__ == "__main__":
    main()
