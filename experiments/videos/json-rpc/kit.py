"""Small drawing kit: palette, fonts, easing, code colouring, and a text audit used by check.py."""
import functools, pathlib, re
from PIL import Image, ImageDraw, ImageFont

W, H, FPS = 1280, 720, 30
CAP_TOP = 608          # caption band; scene drawing must stay above it
M = 72                 # side margin
BG, BAND = (16, 21, 30), (9, 12, 18)
PANEL, LINE = (26, 34, 47), (58, 71, 90)
INK, MUTE = (234, 238, 244), (154, 167, 186)
AMBER, TEAL, CORAL, BLUE = (244, 186, 84), (92, 205, 184), (246, 128, 112), (130, 172, 246)
VIOLET = (190, 162, 240)

FONTS = {
    "sans": ("opentype/inter/Inter-Regular.otf", "truetype/dejavu/DejaVuSans.ttf"),
    "semi": ("opentype/inter/Inter-SemiBold.otf", "truetype/dejavu/DejaVuSans-Bold.ttf"),
    "head": ("opentype/inter/InterDisplay-SemiBold.otf", "truetype/dejavu/DejaVuSans-Bold.ttf"),
    "mono": ("truetype/jetbrains-mono/JetBrainsMono-Regular.ttf", "truetype/dejavu/DejaVuSansMono.ttf"),
    "monob": ("truetype/jetbrains-mono/JetBrainsMono-Bold.ttf", "truetype/dejavu/DejaVuSansMono-Bold.ttf"),
}


@functools.lru_cache(None)
def font(kind, size):
    for rel in FONTS[kind]:
        p = pathlib.Path("/usr/share/fonts") / rel
        if p.exists():
            size = int(size * 0.93) if "DejaVu" in rel else size  # DejaVu runs wider
            # Basic layout keeps "==" and "--" as typed: no programming ligatures.
            return ImageFont.truetype(str(p), size, layout_engine=ImageFont.Layout.BASIC)
    raise SystemExit(f"no font for {kind}")


def ease(t, start=0.0, dur=0.6):
    x = min(1.0, max(0.0, (t - start) / dur))
    return 1 - (1 - x) ** 3


def mix(a, b, k):
    return tuple(round(x + (y - x) * k) for x, y in zip(a, b))


TOKEN = re.compile(r'(//[^\n]*|#[^\n]*)|("(?:[^"\\]|\\.)*")|\b(const|pub|fn|return|try|if|else|switch|struct|import|for)\b|(@\w+)|(\.\w+)|(\w+|\s+|.)')


class Canvas:
    def __init__(self, audit=None):
        self.img = Image.new("RGB", (W, H), BG)
        self.d = ImageDraw.Draw(self.img)
        self.audit = audit

    def text(self, x, y, s, size=24, color=INK, a=1.0, kind="sans", anchor="ls", bg=BG, rise=0):
        """Baseline-anchored text. a fades from the local background colour."""
        if a <= 0.01 or not s:
            return x
        f = font(kind, size)
        y = y + rise * (1 - a)
        self.d.text((x, y), s, font=f, fill=mix(bg, color, a), anchor=anchor)
        if self.audit is not None and a > 0.5 and s.strip():
            self.audit.append((self.d.textbbox((x, y), s, font=f, anchor=anchor), s, size))
        return x + f.getlength(s)

    def title(self, s, t):
        self.text(M, 92, s, 40, INK, ease(t, 0, 0.5), "head", rise=10)

    def source(self, s, a=1.0):
        self.text(M, 588, s, 17, MUTE, a)

    def panel(self, x0, y0, x1, y1, a=1.0, fill=PANEL, outline=None, r=10, width=2):
        if a <= 0.01:
            return
        self.d.rounded_rectangle((x0, y0, x1, y1), r, fill=mix(BG, fill, a),
                                 outline=mix(BG, outline, a) if outline else None, width=width)

    def line(self, pts, color=LINE, width=2, a=1.0):
        self.d.line(pts, fill=mix(BG, color, a), width=width, joint="curve")

    def arrow(self, x0, y0, x1, y1, color=MUTE, k=1.0, width=3):
        """Straight arrow drawn to fraction k."""
        if k <= 0.02:
            return
        ex, ey = x0 + (x1 - x0) * k, y0 + (y1 - y0) * k
        self.d.line((x0, y0, ex, ey), fill=color, width=width)
        s = 8
        if abs(x1 - x0) >= abs(y1 - y0):
            q = s if x1 > x0 else -s
            self.d.polygon([(ex + q, ey), (ex - q / 2, ey - s), (ex - q / 2, ey + s)], fill=color)
        else:
            q = s if y1 > y0 else -s
            self.d.polygon([(ex, ey + q), (ex - s, ey - q / 2), (ex + s, ey - q / 2)], fill=color)

    def tick(self, x, y, color=TEAL, k=1.0, s=1.0):
        pts = [(x, y), (x + 6 * s, y + 7 * s), (x + 18 * s, y - 8 * s)]
        if k > 0.5:
            self.d.line(pts, fill=color, width=4, joint="curve")

    def cross(self, x, y, color=CORAL, k=1.0):
        if k > 0.5:
            self.d.line((x, y - 8, x + 16, y + 8), fill=color, width=4)
            self.d.line((x, y + 8, x + 16, y - 8), fill=color, width=4)

    def code(self, x, y, lines, size=20, a=1.0, lead=1.5, first=None, hot=(), bg=PANEL, dim=0.0, plain=False):
        """Monospace lines; first=line number of lines[0]; hot=indices to highlight."""
        f = font("mono", size)
        cw, step = f.getlength("0"), size * lead
        for i, ln in enumerate(lines):
            by = y + i * step
            if i in hot:
                self.d.rounded_rectangle((x - 8, by - size - 2, x + 1130 - (x - M) * 2, by + 8), 4,
                                         fill=mix(bg, AMBER, 0.17 * a))
            la = a * (1 - dim if hot and i not in hot else 1)
            local = mix(bg, AMBER, 0.17 * a) if i in hot else bg
            cx = x
            if first:
                self.text(x, by, f"{first + i:>3}", size, MUTE, la * 0.75, "mono", bg=local)
                cx += cw * 5
            for m in TOKEN.finditer(ln):
                s = m.group(0)
                col = INK if plain else (MUTE if m[1] else TEAL if m[2] else BLUE if m[3] or m[4] else INK)
                if s.strip():
                    self.text(cx, by, s, size, col, la, "mono", bg=local)
                cx += cw * len(s)
        return y + len(lines) * step

    def caption(self, lines):
        self.d.rectangle((0, CAP_TOP, W, H), fill=BAND)
        size = 28
        y = 673 if len(lines) == 1 else 653
        for ln in lines:
            self.text(M, y, ln, size, INK, 1, "sans", bg=BAND)
            y += 38


def wrap(s, size=28, kind="sans", width=W - 2 * M):
    f, out = font(kind, size), [""]
    for w in s.split():
        trial = (out[-1] + " " + w).strip()
        if f.getlength(trial) <= width:
            out[-1] = trial
        else:
            out.append(w)
    if len(out) == 2:  # balance the two lines
        words, best = s.split(), None
        for i in range(1, len(words)):
            a, b = " ".join(words[:i]), " ".join(words[i:])
            la, lb = f.getlength(a), f.getlength(b)
            if max(la, lb) <= width and lb <= la and (best is None or la < best[0]):
                best = (la, [a, b])
        out = best[1] if best else out
    return out


def cue_seconds(s):
    """Reading time: under 17 characters a second, never under 2.8 s."""
    return round(max(2.8, 0.7 + len(s) / 17) * 10) / 10


class Scene:
    """draw(canvas, t, at): t is seconds into the scene, at[i] the start of caption i."""

    def __init__(self, name, draw, captions, hold=0.0):
        self.name, self.draw, self.captions = name, draw, captions
        self.secs = [cue_seconds(c) for c in captions]
        self.secs[-1] += hold
        self.at = [sum(self.secs[:i]) for i in range(len(captions))]
        self.length = sum(self.secs)
