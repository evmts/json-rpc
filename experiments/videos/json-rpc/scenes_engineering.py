"""Engineering: one eth_getBalance request, from spec entry to wire bytes, and where the generator stops."""
import json, pathlib
from kit import *

HERE = pathlib.Path(__file__).resolve().parent
MEASURED = json.loads((HERE / "data/measured.json").read_text())
EXC = json.loads((HERE / "data/excerpts.json").read_text())
RUN = json.loads((HERE / "example/transcript.json").read_text())
N = sum(MEASURED["inferred"].values())
OK = MEASURED["zig_parses"]


def cite(c, key, a=1.0):
    e = EXC[key]
    c.source(f"{e['file']}, lines {e['first']}-{e['first'] + len(e['lines']) - 1}, evmts/json-rpc at 91e167d.", a)


def opening(c, t, at):
    c.title("Following eth_getBalance", t)
    halves = [("Build time", "Spec entry becomes a Zig type", AMBER, ["openrpc.json", "generate.zig", "eth_getBalance.zig"], 0),
              ("Run time", "Zig value becomes wire bytes", TEAL, ["Params", "Address, BlockSpec", '["0x7d..","latest"]'], 1)]
    for j, (head, sub, col, boxes, _) in enumerate(halves):
        y, k = 190 + j * 200, ease(t, 0.4 + j * 1.2)
        c.text(M, y + 4, head, 30, col, k, "semi")
        c.text(M, y + 38, sub, 21, MUTE, k)
        for i, b in enumerate(boxes):
            x, q = 400 + i * 278, ease(t, 0.6 + j * 1.2 + i * 0.3)
            c.panel(x, y - 40, x + 250, y + 50, q, outline=col)
            c.text(x + 125, y + 12, b, 18, INK, q, "mono", "ms", PANEL)
            if i:
                c.arrow(x - 26, y + 5, x - 11, y + 5, MUTE, q)
    k = ease(t, 2.6)
    c.line([(1081, 244), (1081, 290), (525, 290)], MUTE, 3, k)
    c.arrow(525, 290, 525, 338, mix(BG, MUTE, k), k)
    c.text(803, 318, "the generated type is what the caller uses", 20, MUTE, k, anchor="ms")


def pipeline(c, t, at):
    c.title("One spec entry fans out into four files", t)
    c.panel(M, 180, 372, 400, ease(t, 0.2), outline=AMBER)
    c.text(96, 222, "openrpc.json", 23, AMBER, ease(t, 0.3), "monob", bg=PANEL)
    for i, (a, b) in enumerate((("Address", "{40} pattern"), ("Block", "anyOf"), ("result", "[1-9a-f] pattern"))):
        c.text(96, 278 + i * 42, a, 19, INK, ease(t, 0.5 + i * 0.15), "mono", bg=PANEL)
        c.text(354, 278 + i * 42, b, 17, MUTE, ease(t, 0.5 + i * 0.15), "mono", "rs", PANEL)
    c.arrow(382, 290, 440, 290, MUTE, ease(t, 0.9))
    fns = ["group by namespace", "inferZigType", "write files"]
    c.panel(456, 180, 780, 400, ease(t, 0.9), outline=LINE)
    c.text(480, 222, "generate.zig main()", 21, INK, ease(t, 1), "monob", bg=PANEL)
    for i, s in enumerate(fns):
        c.text(480, 278 + i * 42, f"{i + 1}  {s}", 20, INK if i != 1 else AMBER, ease(t, 1.1 + i * 0.2), bg=PANEL)
    for i, (ext, what) in enumerate((("json", "spec"), ("zig", "structs"), ("js", "JSDoc"), ("go", "structs"))):
        y, k = 166 + i * 62, ease(t, at[0] + 1.8 + i * 0.25)
        c.line([(790, 290), (830, 290), (830, y + 24), (830 + 32 * k, y + 24)], LINE, 3, k)
        c.panel(872, y, W - M, y + 48, k)
        c.text(890, y + 31, "eth_getBalance." + ext, 19, TEAL if ext == "zig" else INK, k, "mono", bg=PANEL)
        c.text(W - M - 14, y + 31, what, 18, MUTE, k, anchor="rs", bg=PANEL)
    k = ease(t, at[1])
    c.text(M, 484, f"{MEASURED['regenerated_identical']} of {MEASURED['committed_generated_files']}", 44, TEAL, k, "head")
    c.text(350, 468, "committed generated files came out byte-identical", 23, INK, k)
    c.text(350, 498, "when the pinned spec was rebuilt and the generator was rerun", 23, INK, k)
    c.source("tools/generate.zig lines 10-147. Regenerated locally with Zig 0.17.1 on 25 Dec 2026.", ease(t, 1))


def inference(c, t, at):
    c.title("inferZigType picks the type from the schema", t)
    cards = [("infer_address", "the address parameter", AMBER, at[1]), ("infer_quantity", "the balance result", TEAL, at[1] + 1.6),
             ("infer_default", "everything else", CORAL, at[2])]
    y = 126
    now = max([i for i, s in enumerate(cards) if t >= s[3]], default=None)
    for i, (key, label, col, start) in enumerate(cards):
        e = EXC[key]
        h = len(e["lines"]) * 30 + 26
        c.panel(M - 16, y, W - M + 16, y + h, ease(t, 0.1 + i * 0.15), outline=col if i == now else None)
        c.code(M, y + 36, e["lines"], 20, ease(t, 0.3 + i * 0.15), 1.5, e["first"])
        c.text(W - M - 8, y + h - 20, label, 23, col, ease(t, start), "semi", "rs", PANEL)
        y += h + 14
    c.source("tools/generate.zig, parts of lines 364-404, at 91e167d. Block has an anyOf schema, so line 366 makes it BlockSpec.", ease(t, 0.5))


def wire(c, t, at):
    c.title("At run time, each type writes its own bytes", t)
    steps = [("params", "Params opens the array", AMBER, "["), ("address", "Address: 20 bytes to lowercase hex", BLUE, '"' + RUN["address"] + '"'),
             ("block", "BlockSpec: the tag writes itself", TEAL, ',"latest"'), (None, "", AMBER, "]")]
    now = 0 if t < at[1] else 1 if t < at[2] else 2
    key, label, col, _ = steps[now]
    e = EXC[key]
    c.panel(M - 16, 124, W - M + 16, 410, ease(t, 0.1))
    c.text(M, 162, label, 24, col, 1, "semi", bg=PANEL)
    c.text(W - M, 162, e["file"].split("/")[-1], 19, MUTE, 1, "mono", "rs", PANEL)
    c.code(M, 202, e["lines"], 20, ease(t, at[now], 0.4), 1.5, e["first"])
    c.panel(M - 16, 440, W - M + 16, 546, ease(t, 0.2), fill=(11, 15, 22), outline=LINE)
    c.text(M, 472, "params on the wire", 18, MUTE, ease(t, 0.3), bg=(11, 15, 22))
    x, f = M, font("mono", 23)
    starts = [0.8, at[1] + 0.6, at[2] + 0.8, at[2] + 1.8]
    for (_, _, cc, s), st in zip(steps, starts):
        n = int(max(0, t - st) * 40)
        x = c.text(x, 518, s[:n], 23, cc, 1, "mono", bg=(11, 15, 22))
    cite(c, key, 1)


def graph(c, t, at):
    c.title("Only 46 of 149 schemas match a rule", t)
    assert N == 149 and N - MEASURED["inferred"]["default"] == 46
    names = [("Quantity", TEAL), ("Hash", BLUE), ("BlockSpec", AMBER), ("Address", VIOLET)]
    x, y, scale = M, 170, (W - 2 * M) / N
    for i, (n, col) in enumerate([*names, ("default", CORAL)]):
        v = MEASURED["inferred"][n]
        k = ease(t, 0.3 + i * 0.2 if n != "default" else at[1])
        c.d.rectangle((x, y, x + max(0, v * scale * k - 3), y + 80), fill=mix(BG, col, k))
        c.text(x + 2, y + 112, str(v), 27, INK, k, "semi")
        c.text(x + 2, y + 112 + 28 + (28 if n == "Address" else 0), n if n != "default" else "no rule matched, typed as Quantity", 20, MUTE, k)
        x += v * scale
    shapes = MEASURED["default_shapes"]
    k = ease(t, at[2])
    c.text(M, 402, "What those 103 really are", 22, CORAL, k, "semi")
    cells = [("object", "object"), ("oneOf", "oneOf"), ("array", "array"), ("string", "other string"), ("boolean", "boolean"), ("untyped", "untyped")]
    for i, (key, lab) in enumerate(cells):
        q, xx = ease(t, at[2] + 0.2 + i * 0.12), M + i * 190
        c.text(xx, 478, str(shapes[key]), 46, INK, q, "head")
        c.text(xx, 512, lab, 21, MUTE, q)
    c.source("Every parameter and result schema in the pinned spec, run through the same rules (measure.py).", ease(t, 0.8))


def grid(c, t, at):
    c.title("34 of 65 generated Zig files do not parse", t)
    assert len(OK) == 31
    y = 150
    for ns, rows in (("eth", 2), ("engine", 1), ("debug", 1)):
        total = MEASURED["namespaces"][ns]
        good = sum(m.startswith(ns + "_") for m in OK)
        c.text(M, y + 30, ns, 24, INK, ease(t, 0.2), "mono")
        for i in range(total):
            xx, yy = 190 + (i % 20) * 40, y + (i // 20) * 40
            k = ease(t, 0.3 + i * 0.02, 0.4)
            shown = t > at[0] + 1.6
            c.d.rounded_rectangle((xx, yy, xx + 32, yy + 32), 5, fill=mix(BG, (TEAL if i < good else CORAL) if shown else LINE, k))
        c.text(W - M, y + 30, f"{good} of {total} parse", 24, TEAL if good else CORAL, ease(t, at[0] + 1.8), "semi", "rs")
        y += rows * 40 + 26
    k = ease(t, at[1])
    e = EXC["broken"]
    c.panel(M - 16, 392, W - M + 16, 548, k)
    c.code(M, 432, e["lines"], 21, k, 1.5, e["first"])
    c.text(M, 526, "error: expected ',' after field", 21, CORAL, ease(t, at[1] + 1), "mono", bg=PANEL)
    c.text(W - M, 526, "spec name: \"Hydrated transactions\"", 21, MUTE, ease(t, at[1] + 1), anchor="rs", bg=PANEL)
    c.source("zig ast-check on each file. Excerpt: src/eth/getBlockByNumber/eth_getBlockByNumber.zig, lines 21-22.", ease(t, 0.8))


def green(c, t, at):
    c.title("Why the test suite is still green", t)
    e = EXC["root"]
    c.panel(M - 16, 130, W - M + 16, 330, ease(t, 0.1))
    c.code(M, 172, e["lines"], 21, ease(t, 0.3), 1.6, e["first"])
    k = ease(t, at[1])
    for x, big, l1, l2, col in ((M, "3", "methods reach the compiler", "through root.zig", TEAL),
                                (470, "62", "generated Zig files are never", "analysed by zig build test", CORAL),
                                (868, "41", "tests pass:", "23 in Zig, 18 in Bun", TEAL)):
        c.text(x, 430, big, 60, col, k, "head")
        c.text(x, 472, l1, 21, INK, k)
        c.text(x, 500, l2, 21, INK, k)
    cite(c, "root", ease(t, 0.5))


def closing(c, t, at):
    c.title("What the trace shows", t)
    rows = [("Solid", TEAL, "Deterministic generation, and exact bytes for eth_getBalance"),
            ("Next", AMBER, "Turn spaced parameter names into valid identifiers"),
            ("Next", AMBER, "Give objects, arrays, bytes and booleans their own types"),
            ("Next", AMBER, "Compile all 65 modules in zig build test")]
    for i, (tag, col, s) in enumerate(rows):
        y, k = 194 + i * 88, ease(t, 0.3 if i == 0 else at[1] + 0.2 + (i - 1) * 0.7)
        c.text(M, y, tag, 27, col, k, "semi", rise=8)
        c.text(190, y, s, 27, INK, k, rise=8)
        c.line([(M, y + 32), (W - M, y + 32)], LINE, 1, k)
    c.source("Suggestions are this video's reading of the measurements, not a project roadmap.", ease(t, at[1]))


SCENES = [
    Scene("open", opening, ["Follow one request, eth_getBalance, through the code that builds it.",
                            "First from spec to type, at build time. Then from value to bytes, at run time."]),
    Scene("pipeline", pipeline, ["The generator writes four files for each method in the spec.",
                                 "Rerunning it reproduced every committed generated file, byte for byte."]),
    Scene("infer", inference, ["One function picks each Zig type by searching the schema's regex.",
                               "{40} means Address. [1-9a-f] means Quantity, the type of the balance.",
                               "Anything unrecognised also becomes a Quantity."]),
    Scene("wire", wire, ["At run time, Params writes a positional JSON array.",
                         "Address turns its 20 bytes back into lowercase hex.",
                         "BlockSpec is a tagged union. It hands over to whichever variant is set."], hold=0.6),
    Scene("graph", graph, ["eth_getBalance fits those rules. Most of the spec does not.",
                           "103 of 149 parameter and result schemas fall through to the default.",
                           "Objects, unions, arrays, byte strings and booleans: all typed as one integer."]),
    Scene("grid", grid, ["Naming is a second gap. Over half the generated Zig files are not valid Zig.",
                         "Parameter names keep their spaces, so the field name breaks."], hold=0.8),
    Scene("green", green, ["Tests stay green because root.zig imports only three simple methods.",
                           "Zig analyses only what is imported, so the other 62 go unchecked."], hold=0.6),
    Scene("close", closing, ["The core path is sound: one spec, repeatable output, exact bytes.",
                             "Valid names, richer types and full compilation would extend it to all 65."], hold=1.0),
]
