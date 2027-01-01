"""State: what exists, who can be shown to use it, and what moved around it. Figures come from data/."""
import json, pathlib
from kit import *

DATA = pathlib.Path(__file__).resolve().parent / "data"
MEASURED = json.loads((DATA / "measured.json").read_text())
PUBLIC = json.loads((DATA / "public.json").read_text())
MONTHS = ["O", "N", "D", "J", "F", "M", "A", "M", "J", "J", "A", "S", "O", "N", "D"]


def opening(c, t, at):
    c.title("One spec, three languages", t)
    a = ease(t, 0.3)
    c.panel(M, 200, 452, 470, a, outline=AMBER)
    c.text(100, 250, "openrpc.json", 28, AMBER, a, "monob", bg=PANEL)
    c.text(100, 290, "ethereum/execution-apis", 20, MUTE, a, bg=PANEL)
    b = ease(t, 1.4)
    for i, ns in enumerate(("eth", "engine", "debug")):
        n, y = MEASURED["namespaces"][ns], 340 + i * 42
        c.text(100, y + 8, ns, 21, INK, b, "mono", bg=PANEL)
        if b > 0.01:
            c.d.rectangle((200, y - 9, 200 + n * 4.4 * b, y + 9), fill=mix(PANEL, AMBER, b))
        c.text(212 + n * 4.4, y + 8, str(n), 21, INK, b, "semi", bg=PANEL)
    c.arrow(470, 335, 572, 335, MUTE, ease(t, 0.9))
    g = ease(t, 1.1)
    c.panel(590, 290, 800, 380, g)
    c.text(695, 330, "generate.zig", 23, INK, g, "monob", "ms", PANEL)
    c.text(695, 360, "1,199 lines of Zig", 18, MUTE, g, anchor="ms", bg=PANEL)
    for i, (lang, what) in enumerate((("Zig", "structs + JSON"), ("JavaScript", "JSDoc types"), ("Go", "structs + JSON"))):
        y, k = 200 + i * 100, ease(t, 1.7 + i * 0.25)
        c.line([(800, 335), (850, 335), (850, y + 35), (850 + 60 * k, y + 35)], LINE, 3, k)
        c.panel(915, y, 1208, y + 70, k)
        c.text(935, y + 44, lang, 25, TEAL, k, "semi", bg=PANEL)
        c.text(1190, y + 43, what, 18, MUTE, k, anchor="rs", bg=PANEL)
    c.source("Source: evmts/json-rpc at 91e167d (18 Dec 2026); spec pinned at c138ce0 (14 Oct 2025).", ease(t, 2))


def commits(c, t, at):
    c.title("Built in a burst, then quiet", t)
    x0, base, bw, step = 100, 500, 50, 74
    vals = [MEASURED["commits_per_month"].get(f"{2025 if i < 3 else 2026}-{(9 + i) % 12 + 1:02d}", 0) for i in range(15)]
    c.line([(x0 - 20, base), (x0 + 15 * step - 10, base)], LINE)
    for i, v in enumerate(vals):
        x = x0 + i * step
        k = ease(t, 0.4 if i == 0 else at[1] + 1.4, 0.9)
        if v:
            h = v * 7.6 * k
            c.d.rectangle((x, base - 1 - h, x + bw, base - 1), fill=AMBER if i == 0 else TEAL)
            c.text(x + bw / 2, base - v * 7.6 - 12, str(v), 30, INK, ease(t, 0.9 if i == 0 else at[1] + 1.8), "semi", "ms")
        c.text(x + bw / 2, base + 28, MONTHS[i], 19, MUTE, ease(t, 0.2), anchor="ms")
    c.text(x0 + bw / 2, base + 54, "2025", 18, MUTE, ease(t, 0.2), anchor="ms")
    c.text(x0 + 3 * step + bw / 2, base + 54, "2026", 18, MUTE, ease(t, 0.2), anchor="ms")
    q = ease(t, at[1])
    if q > 0.02:
        a, b = x0 + step, x0 + step + (13 * step - 24) * q
        c.d.line((a, 440, b, 440), fill=MUTE, width=2)
        c.d.line((a, 432, a, 448), fill=MUTE, width=2)
        c.d.line((b, 432, b, 448), fill=MUTE, width=2)
        c.text(x0 + 7.5 * step - 12, 424, "13 months without a commit", 24, MUTE, q, anchor="ms")
    k = ease(t, at[2])
    c.panel(560, 170, 1208, 344, k)
    c.text(588, 214, "8 Dec 2026", 20, TEAL, k, "semi", bg=PANEL)
    c.text(588, 244, "Generation and tests upgraded to Zig 0.17.1", 22, INK, k, bg=PANEL)
    c.text(588, 284, "18 Dec 2026", 20, TEAL, k, "semi", bg=PANEL)
    c.text(588, 314, "npm publishing: stored token replaced by GitHub OIDC", 22, INK, k, bg=PANEL)
    c.source("Source: git log of main, by author month, read 25 Dec 2026.  45 commits in total.", ease(t, 0.8))


def adoption(c, t, at):
    c.title("Adoption: little can be shown", t)
    rows = [("npm package @tevm/json-rpc", "404, not published", CORAL, 0),
            ("Release tags on GitHub", "none", CORAL, 1),
            ("npm downloads", "unavailable: no package", MUTE, 1),
            ("GitHub stars, forks, dependents", "unavailable: API not reachable", MUTE, 2),
            ("Production users", "unavailable: no dated source found", MUTE, 2)]
    for i, (what, value, col, cue) in enumerate(rows):
        y = 176 + i * 78
        k = ease(t, at[cue] + 0.3 + 0.35 * (i - (0, 1, 3)[cue]))
        c.text(M, y, what, 27, INK, ease(t, 0.2 + i * 0.1), "semi", rise=8)
        c.text(W - M, y, value, 27, col, k, "mono" if cue == 0 else "sans", "rs", rise=8)
        c.line([(M, y + 26), (M + (W - 2 * M) * k, y + 26)], LINE, 1, k)
    c.source("Sources: registry.npmjs.org and git ls-remote, both queried 25 Dec 2026.", ease(t, 0.8))


def field(c, t, at):
    c.title("What JavaScript developers already install", t)
    rows = PUBLIC["npm_downloads"]["rows"]
    top = rows[0]["monthly"]
    for i, r in enumerate(rows):
        y, k = 172 + i * 72, ease(t, 0.4 + i * 0.18, 0.9)
        c.text(M, y + 10, r["name"], 27, INK, ease(t, 0.3), "mono")
        w = 740 * r["monthly"] / top * k
        dim = i >= 2 and at[1] < t < at[2]
        c.d.rectangle((230, y - 18, 230 + w, y + 18), fill=mix(BG, TEAL, 0.45) if dim else TEAL)
        c.text(246 + w, y + 10, f"{r['monthly'] / 1e6:.1f} M", 27, INK, k, "semi")
    y = 172 + 4 * 72
    c.text(M, y + 10, "json-rpc", 27, AMBER, ease(t, 1.1), "mono")
    c.text(236, y + 10, "not published", 25, AMBER, ease(t, 1.1))
    k = ease(t, at[1] + 0.3)
    c.d.line((1160, 172, 1190, 172, 1190, 244, 1160, 244), fill=mix(BG, MUTE, k), width=2)
    c.text(1178, 216, "viem uses ox", 21, INK, k, anchor="rs")
    c.text(M, 536, "Downloads in the trailing month", 21, MUTE, ease(t, 0.6))
    c.source("Source: npm registry search endpoint and viem 2.58.15 manifest, 25 Dec 2026.", ease(t, 0.8))


def drift(c, t, at):
    c.title("The spec kept moving", t)
    s = MEASURED["spec_method_series"]
    x0, x1, y0, y1 = 130, 1010, 510, 160
    X = lambda i: x0 + (x1 - x0) * i / (len(s) - 1)
    Y = lambda v: y0 - (y0 - y1) * v / 100
    for v in (0, 25, 50, 75, 100):
        c.line([(x0, Y(v)), (x1, Y(v))], LINE, 1, 0.7)
        c.text(x0 - 14, Y(v) + 7, str(v), 19, MUTE, ease(t, 0.1), anchor="rs")
    for i, lab in ((0, "Oct 2025"), (3, "Jan 2026"), (9, "Jul 2026"), (15, "Dec 2026")):
        c.text(X(i), y0 + 30, lab, 19, MUTE, ease(t, 0.1), anchor="ms")
    k = ease(t, 0.5, 1.4)
    c.d.line((x0, Y(65), x0 + (x1 - x0) * k, Y(65)), fill=AMBER, width=4)
    c.text(x1 + 18, Y(65) + 8, "65 pinned here", 23, AMBER, ease(t, 1.6), "semi")
    q = ease(t, at[1], 2.2) * (len(s) - 1)
    if q > 0:
        pts = [(X(i), Y(v)) for i, (_, v) in enumerate(s) if i <= q]
        j = min(int(q), len(s) - 2)
        f = q - j
        pts.append((X(j) + (X(j + 1) - X(j)) * f, Y(s[j][1] + (s[j + 1][1] - s[j][1]) * f)))
        c.d.line(pts, fill=TEAL, width=5, joint="curve")
        c.text(x1 + 18, Y(94) + 8, "94 upstream", 23, TEAL, ease(t, at[1] + 1.9), "semi")
    k = ease(t, at[2])
    c.panel(170, 340, 700, 478, k)
    for i, n in enumerate(("eth_subscribe", "debug_traceTransaction", "txpool_content")):
        assert n in MEASURED["spec_added"]
        c.text(196, 376 + i * 38, "+ " + n, 24, TEAL, ease(t, at[2] + 0.2 * i), "mono", bg=PANEL)
    c.source("Methods defined in ethereum/execution-apis at the start of each month, to 074c220 (15 Dec 2026).", ease(t, 0.8))


def closing(c, t, at):
    c.title("Where it stands on 25 December 2026", t)
    cols = [(M, "Works today", TEAL, 0, ["Builds on Zig 0.17.1", "204 of 204 files regenerate identically", "23 Zig and 18 Bun tests pass"]),
            (660, "Not there yet", AMBER, 1, ["A package on npm", "31 newer spec methods", "34 of 65 Zig files do not parse", "Public evidence of users"])]
    for x, head, col, cue, items in cols:
        k = ease(t, 0.2)
        c.panel(x, 160, x + 548, 520, k)
        c.text(x + 30, 216, head, 30, col, k, "semi", bg=PANEL)
        for i, s in enumerate(items):
            q = ease(t, at[cue] + 0.5 + i * 0.3)
            y = 284 + i * 62
            if col == TEAL:
                c.tick(x + 30, y - 8, TEAL, q)
            elif q > 0.5:
                c.d.ellipse((x + 32, y - 16, x + 46, y - 2), outline=AMBER, width=3)
            c.text(x + 66, y, s, 25, INK, q, bg=PANEL)
    c.source("Source: local runs of zig build generate, zig build test and zig ast-check at 91e167d.", ease(t, 1))


SCENES = [
    Scene("open", opening, ["evmts/json-rpc turns Ethereum's official RPC specification into typed Zig, JavaScript and Go.",
                            "The spec it is pinned to defines 65 methods: 40 eth, 20 engine and 5 debug."]),
    Scene("commits", commits, ["The work arrived in one burst: 43 commits in October 2025.",
                               "Then thirteen quiet months, until two commits in December 2026.",
                               "Those moved the build to Zig 0.17.1 and npm publishing to GitHub OIDC."]),
    Scene("adoption", adoption, ["The README says npm install, but the registry had no such package on 25 December 2026.",
                                 "There is no release tag either, so there are no downloads to count.",
                                 "Stars, dependents and users are unavailable here. This video does not estimate them."]),
    Scene("field", field, ["Meanwhile, established JavaScript libraries for Ethereum are heavily installed.",
                           "ox and viem ship typed RPC definitions of their own. viem depends on ox, so their counts overlap.",
                           "Downloads include build servers and indirect installs. They are not a count of users."]),
    Scene("drift", drift, ["The project is pinned to the spec as it was on 14 October 2025.",
                           "Upstream has since gone from 65 methods to 94: 31 added and 2 removed.",
                           "The additions include subscriptions, debug tracing and transaction pool queries."]),
    Scene("close", closing, ["So today it is a working generator: it rebuilds cleanly and its 41 tests pass.",
                             "The evidence points to two next steps: publish the package, and refresh the spec."], hold=1.0),
]
