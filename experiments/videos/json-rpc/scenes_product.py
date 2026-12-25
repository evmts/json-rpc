"""Product: build one eth_getBalance request in Zig and prove it right. Outputs come from example/transcript.json."""
import json, pathlib
from kit import *

EX = pathlib.Path(__file__).resolve().parent / "example"
RUN = json.loads((EX / "transcript.json").read_text())
SOURCE = (EX / "balance.zig").read_text().splitlines()
ADDR = RUN["address"]
REQ_AT = next(i for i, l in enumerate(SOURCE) if l.startswith("fn request"))


def term(c, y0, y1, a=1.0):
    c.panel(M, y0, W - M, y1, a, fill=(11, 15, 22), outline=LINE)


TERM = (11, 15, 22)


def typed(c, x, y, s, t, start, size=21, cps=45):
    """Shell command typed at a steady rate; returns the time it finishes."""
    n = int(max(0, t - start) * cps)
    if t >= start:
        c.text(x, y, "$", size, AMBER, 1, "monob", bg=TERM)
    c.text(x + 26, y, s[:n], size, INK, 1, "mono", bg=TERM)
    return start + len(s) / cps


def opening(c, t, at):
    c.title("Ask for a balance, with types", t)
    steps = [("address + block", "typed Params", AMBER), ("JSON-RPC request", "bytes to send", BLUE),
             ('"0x56"', "reply from the node", TEAL), ("86 wei", "typed Quantity", TEAL)]
    for i, (big, small, col) in enumerate(steps):
        x, k = M + i * 292, ease(t, 0.4 + i * 0.6)
        c.panel(x, 240, x + 260, 390, k, outline=col)
        c.text(x + 130, 312, big, 24, INK, k, "monob" if i in (2,) else "semi", "ms", PANEL)
        c.text(x + 130, 350, small, 20, MUTE, k, anchor="ms", bg=PANEL)
        if i:
            c.arrow(x - 30, 315, x - 12, 315, MUTE, ease(t, 0.3 + i * 0.6))
    c.text(M, 470, "The reply is a recorded one from the official spec's test fixtures.", 24, MUTE, ease(t, at[1]))
    c.source("Example: experiments/videos/json-rpc/example/balance.zig, against evmts/json-rpc at 91e167d.", ease(t, 1))


def setup(c, t, at):
    c.title("1  Get the compiler and the source", t)
    term(c, 140, 330)
    e = typed(c, 100, 190, "pip install --target zigpkg ziglang==0.17.1", t, 0.4)
    c.text(126, 224, f"Zig {RUN['zig']}", 21, MUTE, ease(t, e + 0.2), "mono", bg=TERM)
    typed(c, 100, 280, "curl -L $GITHUB/evmts/json-rpc/tar.gz/91e167d... | tar xz", t, e + 0.5)
    k = ease(t, at[1])
    c.panel(M, 370, W - M, 520, k)
    c.text(100, 420, "npm install @tevm/json-rpc", 24, MUTE, k, "mono", bg=PANEL)
    c.text(W - 100, 420, "404 on 25 Dec 2026", 24, CORAL, k, "semi", "rs", PANEL)
    k = ease(t, at[1] + 0.8)
    c.text(100, 480, "json-rpc/src/root.zig", 24, INK, k, "mono", bg=PANEL)
    c.text(W - 100, 480, "import this directly", 24, TEAL, k, "semi", "rs", PANEL)
    c.source("$GITHUB is https://codeload.github.com. Full commands are in the bundle's README.", ease(t, 1))


def write(c, t, at):
    c.title("2  Fill in typed Params", t)
    lines = [SOURCE[1], SOURCE[2], ""] + SOURCE[REQ_AT:REQ_AT + 11]
    c.panel(M - 16, 124, W - M + 16, 562, ease(t, 0.1))
    hot = () if t < at[1] else (5, 6) if t < at[2] else (1,)
    c.code(M, 158, lines, 19, ease(t, 0.3), 1.52, hot=hot, dim=0.45)
    k = ease(t, at[2] + 0.4)
    c.text(660, 160 + 19 * 1.52, "README says eth.getBalance", 20, AMBER, k, "semi", bg=mix(PANEL, AMBER, 0.17))
    c.source("example/balance.zig, compiled and run for this video.", ease(t, 1))


def run(c, t, at):
    c.title("3  Compile and run", t)
    term(c, 130, 550)
    e = typed(c, 100, 178, "zig build-exe --dep specs -Mroot=balance.zig \\", t, 0.4, cps=60)
    if t > e:
        c.text(126, 210, "    -Mspecs=json-rpc/src/root.zig"[: int((t - e) * 60)], 21, INK, 1, "mono", bg=TERM)
    e = typed(c, 100, 282, "./balance request \\", t, at[1], cps=60)
    if t > e:
        c.text(126, 314, f"    {ADDR} latest"[: int((t - e) * 70)], 21, INK, 1, "mono", bg=TERM)
    q = RUN["request"]
    cut = q.index('"params"')
    for i, s in enumerate((q[:cut], q[cut:])):
        c.text(126, 384 + i * 36, s, 21, TEAL, ease(t, at[1] + 1.8 + i * 0.15), "mono", bg=TERM)
    c.text(126, 490, f"{RUN['request_bytes']} bytes, one line on stdout (wrapped here to fit)", 20, MUTE, ease(t, at[1] + 2.4), bg=TERM)


def compare(c, t, at):
    c.title("4  Check it against the official fixture", t)
    ours, want = RUN["request"], RUN["fixture_request"]
    cuts = [0, ours.index('"method"'), ours.index('"params"'), ours.index('"latest"'), len(ours)]
    c.text(M, 160, "our output", 22, AMBER, ease(t, 0.2), "semi")
    c.text(M, 188, "get-balance.io", 22, BLUE, ease(t, 0.5), "semi")
    for i in range(4):
        a, b = ours[cuts[i]:cuts[i + 1]], want[cuts[i]:cuts[i + 1]]
        y, k = 238 + i * 72, ease(t, 0.5 + i * 0.25)
        done = t > at[1] + 0.3 + i * 0.4 and a == b
        c.panel(M, y - 28, W - M, y + 34, k, fill=mix(PANEL, TEAL, 0.16) if done else PANEL)
        bg = mix(PANEL, TEAL, 0.16) if done else PANEL
        c.text(96, y - 4, a, 20, AMBER, k, "mono", bg=bg)
        c.text(96, y + 23, b, 20, BLUE, k, "mono", bg=bg)
        if done:
            c.tick(1160, y + 4)
    if ours == want:
        c.text(W - M, 188, f"{len(ours)} of {len(want)} bytes identical", 26, TEAL, ease(t, at[1] + 2), "semi", "rs")
    c.text(M, 540, "get-balance-blockhash.io", 21, INK, ease(t, at[1] + 2.4), "mono")
    c.text(410, 540, "also identical, using a 32-byte block hash", 21, MUTE, ease(t, at[1] + 2.4))
    c.source("Fixtures: ethereum/execution-apis at c138ce0, tests/eth_getBalance/.", ease(t, 0.8))


def decode(c, t, at):
    c.title("5  Read the reply", t)
    term(c, 130, 300)
    c.text(100, 178, "recorded reply", 20, MUTE, ease(t, 0.2), bg=TERM)
    c.text(300, 178, RUN["fixture_reply"], 21, BLUE, ease(t, 0.3), "mono", bg=TERM)
    e = typed(c, 100, 226, "./balance decode \"$REPLY\"", t, at[1], cps=40)
    c.text(126, 266, RUN["decoded"], 22, TEAL, ease(t, e + 0.3), "monob", bg=TERM)
    b = at[1] + 1.4
    cells = [("5", "x 16", "80"), ("6", "x 1", "6")]
    c.text(M, 420, "0x", 64, MUTE, ease(t, b), "mono")
    for i, (d, mul, val) in enumerate(cells):
        x, k = 190 + i * 230, ease(t, b + 0.3 + i * 0.35)
        c.panel(x, 350, x + 190, 510, k, outline=TEAL)
        c.text(x + 95, 418, d, 56, INK, k, "monob", "ms", PANEL)
        c.text(x + 95, 460, mul, 22, MUTE, k, "mono", "ms", PANEL)
        c.text(x + 95, 494, "= " + val, 24, TEAL, k, "monob", "ms", PANEL)
    k = ease(t, b + 1.2)
    c.arrow(640, 430, 700, 430, MUTE, k)
    c.text(740, 440, "86 wei", 54, TEAL, k, "head")
    c.text(740, 484, "one wei is 10^-18 ether", 22, MUTE, k)
    c.source("Fixture reply from get-balance.io. No live node was called.", ease(t, 0.8))


def fail(c, t, at):
    c.title("6  Bad input, and one known gap", t)
    term(c, 130, 260)
    typed(c, 100, 182, "./balance request 0x7dcd latest", t, 0.4)
    c.text(126, 226, RUN["short_address_error"], 21, CORAL, ease(t, 1.4), "mono", bg=TERM)
    k = ease(t, at[1])
    c.panel(M, 300, W - M, 555, k)
    c.text(100, 344, "GetBalance.Result, parsed by std.json", 23, INK, k, "semi", bg=PANEL)
    c.text(W - 100, 344, "does not compile", 23, CORAL, k, "semi", "rs", PANEL)
    c.text(100, 384, RUN["result_parse_notes"][0], 19, CORAL, ease(t, at[1] + 0.4), "mono", bg=PANEL)
    k = ease(t, at[2])
    c.line([(100, 412), (W - 100, 412)], LINE, 1, k)
    c.text(100, 456, "What the example does instead", 23, INK, k, "semi", bg=PANEL)
    c.text(W - 100, 456, "works", 23, TEAL, k, "semi", "rs", PANEL)
    line = next(l.strip() for l in SOURCE if "Quantity.fromString" in l)
    c.code(100, 502, [line], 20, k)
    c.source("Reproduce with example/result_parse.zig, which is expected to fail on Zig 0.17.1.", ease(t, 1))


def recap(c, t, at):
    c.title("You know it worked when", t)
    rows = [("balance.zig compiles", "exit 0"), ("the request matches get-balance.io", f"{RUN['request_bytes']} bytes"),
            ('"0x56" decodes', RUN["decoded"]), ("a short address is refused", "InvalidAddressLength")]
    for i, (s, v) in enumerate(rows):
        y, k = 190 + i * 88, ease(t, 0.4 + i * 0.7)
        c.tick(M, y - 8, TEAL, k, 1.2)
        c.text(M + 48, y, s, 30, INK, k, "semi", rise=8)
        c.text(W - M, y, v, 26, TEAL, k, "mono", "rs", rise=8)
        c.line([(M, y + 32), (W - M, y + 32)], LINE, 1, k)
    c.source("example/run.py performs all four checks and rewrites transcript.json.", ease(t, 1))


SCENES = [
    Scene("open", opening, ["Build an eth_getBalance request in Zig, then read the reply, using this project's types.",
                            "Every command here was run on 25 December 2026. No live node was called."]),
    Scene("setup", setup, ["You need Zig 0.17.1 and the repository source.",
                           "The npm package named in the README was not on the registry, so import the source."]),
    Scene("write", write, ["Import the module as specs, then fill in Params.",
                           "The address becomes 20 raw bytes. The block can be a number, a tag or a hash.",
                           "Mind the capital G: the module exports eth.GetBalance."]),
    Scene("run", run, ["Compile the example with src/root.zig as the specs module.",
                       "Run it with an address and a block tag. It prints a complete JSON-RPC request."], hold=1.0),
    Scene("compare", compare, ["Is it right? The official spec ships recorded request and reply pairs.",
                               "Our bytes match get-balance.io exactly. The block hash version matches too."], hold=0.6),
    Scene("decode", decode, ["The same fixture records the node's reply: 0x56.",
                             "Decoding reads it as a Quantity, an unsigned 256-bit integer: 86 wei."], hold=0.6),
    Scene("fail", fail, ["Bad input stops early. A short address returns InvalidAddressLength.",
                         "One gap: the generated Result parser does not compile on Zig 0.17.1.",
                         "So the example calls Quantity.fromString itself."]),
    Scene("recap", recap, ["Four signs of success: it compiles, the bytes match, the reply decodes, and bad input fails."], hold=1.5),
]
