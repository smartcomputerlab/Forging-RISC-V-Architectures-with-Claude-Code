"""The test session of the throw firmware and the checks of what the terminal and the LCD show. Used by
tools/rvsim.py.

The expected results come from a model written here: the earlier RV32IMF throw program's computation (the same
single-precision constants and order of operations, each operation rounded to binary32), rounded half up to 2
decimals from the exact value of the float (Python's Decimal), and a sanity check against double precision.

Each entry: (bytes typed, what the terminal must show for it (regular expression) or None, what the LCD must show
afterwards or None). A line typed as "WAIT" is not typed: the harness waits until the LCD (searching) shows the
start screen of the real placement.
"""
import math
import re
import struct
from decimal import Decimal, ROUND_HALF_UP

import lcdmodel

PROMPT = "> "
BANNER = "the throw of an object"
W, H = lcdmodel.W, lcdmodel.H
DEFAULT_PLACE = 4          # where the firmware starts the display (found on the board)


def f32(x):
    """x (a double) rounded to binary32, as a double."""
    return struct.unpack("<f", struct.pack("<f", x))[0]


G = f32(9.81)
DEG_H = f32(math.pi / 18000.0)
SIN_C = [f32(c) for c in (-1.0 / 6, 1.0 / 120, -1.0 / 5040, 1.0 / 362880)]
COS_C = [f32(c) for c in (-1.0 / 2, 1.0 / 24, -1.0 / 720, 1.0 / 40320, -1.0 / 3628800)]


def sinp(x):
    x2 = f32(x * x)
    p = SIN_C[3]
    for c in (SIN_C[2], SIN_C[1], SIN_C[0]):
        p = f32(f32(p * x2) + c)
    return f32(f32(f32(p * x2) + 1.0) * x)


def cosp(x):
    x2 = f32(x * x)
    p = COS_C[4]
    for c in (COS_C[3], COS_C[2], COS_C[1], COS_C[0]):
        p = f32(f32(p * x2) + c)
    return f32(f32(p * x2) + 1.0)


def throw(v100, a100):
    """(R, T, H) as binary32 values, for V and A in hundredths."""
    v = f32(f32(float(v100)) / 100.0)
    if a100 <= 4500:
        x = f32(f32(float(a100)) * DEG_H)
        s, c = sinp(x), cosp(x)
    else:
        x = f32(f32(float(9000 - a100)) * DEG_H)
        s, c = cosp(x), sinp(x)
    v2 = f32(v * v)
    sc = f32(s * c)
    r = f32(f32(v2 * f32(sc + sc)) / G)
    vs = f32(v * s)
    t = f32(f32(vs + vs) / G)
    h = f32(f32(v2 * f32(s * s)) / f32(G + G))
    return r, t, h


def fix2(x):
    return str(Decimal(x).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP))


def hund(v100):
    return "%d.%02d" % (v100 // 100, v100 % 100)


def sanity(v100, a100):
    """The model against double precision: within 1e-5 relative (or 1e-4 absolute)."""
    r, t, h = throw(v100, a100)
    v, a = v100 / 100.0, math.radians(a100 / 100.0)
    rr, tt, hh = v * v * math.sin(2 * a) / 9.81, 2 * v * math.sin(a) / 9.81, (v * math.sin(a)) ** 2 / (2 * 9.81)
    for got, want in ((r, rr), (t, tt), (h, hh)):
        assert abs(got - want) <= max(1e-5 * abs(want), 1e-4), (v100, a100, got, want)


def result_reply(v100, a100, on_lcd=True):
    sanity(v100, a100)
    r, t, h = throw(v100, a100)
    text = ("V = %s m/s, A = %s deg\r\ndistance  R = %s m\r\ntime      T = %s s\r\nheight    H = %s m\r\n"
            % (hund(v100), hund(a100), fix2(r), fix2(t), fix2(h)))
    tail = r"\(computed in \d+\.\d{3} ms\)\r\n"
    if on_lcd:
        tail += r"\(LCD drawn in \d+\.\d{3} ms\)\r\n"
    else:
        tail += re.escape("(not on the LCD yet: first type pos <k> with the number the LCD shows)\r\n")
    return re.escape(text) + tail


NAMES = {1: "P3 left, CS row A", 2: "P3 left, CS row B", 3: "P3 right, CS row A", 4: "P3 right, CS row B"}
BAD = re.escape("type V and A, e.g. 20 45 (up to 4 digits and 2 decimals each), or help: '")

SESSION = [
    ("20 45\r",          result_reply(2000, 4500),   ("result", 2000, 4500)),
    ("pos {P}\r",        re.escape("LCD: placement {P} (") + r"[^)]*\)\r\n", ("result", 2000, 4500)),
    ("10 30\r",          result_reply(1000, 3000),   ("result", 1000, 3000)),
    ("12.5, 30.25\r",    result_reply(1250, 3025),   ("result", 1250, 3025)),
    ("25.5 60\r",        result_reply(2550, 6000),   ("result", 2550, 6000)),   # above 45: the other branch
    ("0 45\r",           result_reply(0, 4500),      ("result", 0, 4500)),
    ("30 0\r",           result_reply(3000, 0),      ("result", 3000, 0)),
    ("30 90\r",          result_reply(3000, 9000),   ("result", 3000, 9000)),
    ("9999.99 44.99\r",  result_reply(999999, 4499), ("result", 999999, 4499)),
    ("0.01 89.99\r",     result_reply(1, 8999),      ("result", 1, 8999)),
    ("100 91\r",         re.escape("A must be 0 to 90 degrees\r\n"),          ("result", 1, 8999)),
    ("20\r",             BAD + re.escape("20'\r\n"),                          ("result", 1, 8999)),
    ("12345 10\r",       BAD + re.escape("12345 10'\r\n"),                    ("result", 1, 8999)),
    ("1.234 10\r",       BAD + re.escape("1.234 10'\r\n"),                    ("result", 1, 8999)),
    ("abc\r",            BAD + re.escape("abc'\r\n"),                         ("result", 1, 8999)),
    ("\r",               None,                                                ("result", 1, 8999)),
    ("help\r",           r"(?s)Commands:\r\n.*this list\r\n",                ("result", 1, 8999)),
    ("pos\r",            re.escape("LCD: placement {P} (") + r"[^)]*\)\r\n", ("result", 1, 8999)),
    ("turn\r",           re.escape("LCD picture: turned by 180 degrees\r\n"), ("result", 1, 8999)),
    ("50 75.5\r",        result_reply(5000, 7550),   ("result", 5000, 7550)),
    ("search\r",         re.escape("LCD: searching; type pos <k> with the number the LCD shows\r\n"), None),
    ("7 20\r",           result_reply(700, 2000, on_lcd=False), None),                # while searching
    ("WAIT",             None,                       ("welcome", "{P}", True)),
    ("pos {P}\r",        re.escape("LCD: placement {P} (") + r"[^)]*\)\r\n", ("welcome", "{P}", False)),
    ("15 60\r",          result_reply(1500, 6000),   ("result", 1500, 6000)),
]


def session_for(place):
    """The session with the module's real placement (1 to 4) filled in."""
    def fill(x):
        if isinstance(x, str):
            return x.replace("\\{P\\}", str(place)).replace("{P}", str(place))
        if isinstance(x, tuple):
            return tuple(fill(e) for e in x)
        return x
    return [(fill(t), fill(r), fill(l)) for t, r, l in SESSION]


def count_prompts(uart):
    """Prompts so far. A prompt always starts a line."""
    return uart.count("\n" + PROMPT)


def check_lcd(frame, want):
    """Reads the LCD frame back and compares it with `want`: ("welcome", place, searching) or ("result", v100, a100).
    Returns a list of problems (empty: all right)."""
    bad = []
    t = lcdmodel.read_text
    if want[0] == "welcome":
        _, place, searching = want
        place = int(place)
        exp = [(0, "  Throw: R, T, H"), (16, "This is placement %d" % place), (32, NAMES[place]),
               (48, ("Type: pos %d" % place) if searching else "LCD ready."), (64, "Type V A, e.g. 20 45")]
    else:
        _, v100, a100 = want
        r, tt, h = throw(v100, a100)
        exp = [(0, "V=%s A=%s" % (hund(v100), hund(a100))), (16, "R = %s m" % fix2(r)), (32, "T = %s s" % fix2(tt)),
               (48, "H = %s m" % fix2(h))]
    for y, e in exp:
        got = t(frame, 0, y, 1, 20)
        if got != e:
            bad.append("line at y=%d reads %r, expected %r" % (y, got, e))
    if want[0] == "result":
        got = t(frame, 0, 64, 1, 20)
        if not re.fullmatch(r"computed in \d+\.\d{3} ms", got):
            bad.append("status line reads %r" % got)
    return bad


def check_terminal(uart, place):
    """The banner, each reply in order, the prompts. Returns (ok, report lines)."""
    report = []
    ok = True
    if BANNER not in uart:
        ok = False
        report.append("FAIL: no banner")
    pos = uart.find(PROMPT)
    if pos < 0:
        return False, report + ["FAIL: no prompt"]
    pos += len(PROMPT)
    session = [e for e in session_for(place) if e[0] != "WAIT"]
    for k, (typed, reply, _) in enumerate(session):
        if reply is None:
            continue
        m = re.compile(reply).search(uart, pos)
        if not m:
            ok = False
            report.append("FAIL: line %d %r: reply /%s/ not found after position %d" % (k + 1, typed, reply[:70], pos))
            break
        pos = m.end()
    prompts = count_prompts(uart)
    if prompts != len(session) + 1:
        ok = False
        report.append("FAIL: %d prompts, expected %d" % (prompts, len(session) + 1))
    if "dropped" in uart:
        ok = False
        report.append("FAIL: a line was dropped")
    report.append("%d lines, replies in order, %d prompts" % (len(session), prompts))
    return ok, report


if __name__ == "__main__":
    for v, a in ((2000, 4500), (1000, 3000), (2550, 6000), (999999, 4499)):
        print(v, a, [fix2(x) for x in throw(v, a)])
