"""The test session of the factorial firmware (PMOD-LCD 0.96 inch on P3) and the checks of what the terminal and the
LCD show. Used by tools/rvsim.py. The expected values come from Python's own arithmetic (math.factorial), not from
the firmware.

Each entry: (bytes typed, what the terminal must show for it (regular expression) or None, what the LCD must show
afterwards or None). A line typed as "WAIT" is not typed: the harness waits until the LCD (searching) shows the
welcome screen of the real placement.
"""
import math
import re

import lcdmodel

PROMPT = "> "
BANNER = "factorial on the 0.96-inch LCD"
W, H = lcdmodel.W, lcdmodel.H
AREA_Y, AREA_H, STATUS_Y = 16, 48, 64          # layout, as documented in the README


def fact(n):
    return str(math.factorial(n))


def result_reply(n, on_lcd=True):
    d = fact(n)
    head = re.escape("%d! = %s\r\n(%d digit%s, computed in " % (n, d, len(d), "" if len(d) == 1 else "s")) + \
        r"\d+\.\d{3} ms\)\r\n"
    if on_lcd:
        return head + r"\(LCD drawn in \d+\.\d{3} ms\)\r\n"
    return head + re.escape("(not on the LCD yet: first type pos <k> with the number the LCD shows)\r\n")


NAMES = {1: "P3 left, CS row A", 2: "P3 left, CS row B", 3: "P3 right, CS row A", 4: "P3 right, CS row B"}

DEFAULT_PLACE = 4          # where the firmware starts the display (found on the board)

SESSION = [
    ("7\r",        result_reply(7),                      ("result", 7)),
    ("pos {P}\r",  re.escape("LCD: placement {P} (") + r"[^)]*\)\r\n", ("result", 7)),
    ("5\r",        result_reply(5),                      ("result", 5)),           # 3 digits: 3x
    ("12\r",       result_reply(12),                     ("result", 12)),          # 9 digits: 2x
    ("20\r",       result_reply(20),                     ("result", 20)),          # 19 digits: 1x
    ("0\r",        result_reply(0),                      ("result", 0)),
    ("1!\r",       result_reply(1),                      ("result", 1)),
    ("44\r",       result_reply(44),                     ("result", 44)),          # 55 digits: 1x, all
    ("100\r",      result_reply(100),                    ("result", 100)),         # 158 digits: cut
    ("1000\r",     re.escape("n must be between 0 and 999\r\n"),                   ("result", 100)),
    ("12x\r",      re.escape("not a number or a command: '12x' (type help)\r\n"), ("result", 100)),
    ("\r",         None,                                 ("result", 100)),
    ("help\r",     r"(?s)Commands:\r\n.*this list\r\n",  ("result", 100)),
    ("pos\r",      re.escape("LCD: placement {P} (") + r"[^)]*\)\r\n", ("result", 100)),
    ("pos 9\r",    re.escape("pos takes a number from 1 to 4\r\n"),              ("result", 100)),
    ("turn\r",     re.escape("LCD picture: turned by 180 degrees\r\n"),          ("result", 100)),
    ("999\r",      result_reply(999),                    ("result", 999)),         # 2,565 digits
    ("search\r",   re.escape("LCD: searching; type pos <k> with the number the LCD shows\r\n"), None),
    ("3\r",        result_reply(3, on_lcd=False),        None),                    # while searching
    ("WAIT",       None,                                 ("welcome", "{P}", True)),
    ("pos {P}\r",  re.escape("LCD: placement {P} (") + r"[^)]*\)\r\n", ("welcome", "{P}", False)),
    ("2\r",        result_reply(2),                      ("result", 2)),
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
    """Prompts so far. A prompt always starts a line ("<n>  " in the help text is not one)."""
    return uart.count("\n" + PROMPT)


def scale_for(digits):
    for s in (3, 2):
        if digits <= (W // (8 * s)) * (AREA_H // (16 * s)):
            return s
    return 1


def check_lcd(frame, want):
    """Reads the LCD frame back and compares it with `want`: ("welcome", place, searching) or ("result", n).
    Returns a list of problems (empty: all right)."""
    bad = []
    t = lcdmodel.read_text
    if want[0] == "welcome":
        _, place, searching = want
        place = int(place)
        exp = [(0, "    Factorial n!"), (16, "This is placement %d" % place), (32, NAMES[place]),
               (48, ("Type: pos %d" % place) if searching else "LCD ready."), (64, "Type n on terminal")]
        for y, e in exp:
            got = t(frame, 0, y, 1, 20)
            if got != e:
                bad.append("welcome line at y=%d reads %r, expected %r" % (y, got, e))
        return bad
    n = want[1]
    d = fact(n)
    got = t(frame, 0, 0, 1, 20)
    if got != "%d! =" % n:
        bad.append("title reads %r, expected %r" % (got, "%d! =" % n))
    s = scale_for(len(d))
    cols, rows = W // (8 * s), AREA_H // (16 * s)
    x0 = (W - cols * 8 * s) // 2
    fits = len(d) <= cols * rows
    shown_rows = rows if fits else rows - 1
    digits = "".join(t(frame, x0, AREA_Y + r * 16 * s, s, cols) for r in range(shown_rows))
    want_digits = d if fits else d[:cols * (rows - 1)]
    if digits != want_digits:
        bad.append("digits on the LCD (scale %d) read %r, expected %r" % (s, digits[:40], want_digits[:40]))
    if not fits:
        got = t(frame, 0, AREA_Y + (rows - 1) * 16, 1, 20)
        if got != "+%d more: terminal" % (len(d) - len(want_digits)):
            bad.append("last digit row reads %r" % got)
    got = t(frame, 0, STATUS_Y, 1, 20)
    if not re.fullmatch(r"%d dig, \d+\.\d{3} ms" % len(d), got):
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
            report.append("FAIL: line %d %r: reply /%s/ not found after position %d" % (k + 1, typed, reply[:60], pos))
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
