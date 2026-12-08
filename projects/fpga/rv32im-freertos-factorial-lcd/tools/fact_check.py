"""The test session of the factorial firmware and the checks of what the terminal and the LCD show. Used by
tools/rvsim.py. The expected values come from Python's own arithmetic (math.factorial), not from the firmware.

Each entry: (bytes typed, what the terminal must show for it, what the LCD must show afterwards or None).
"""
import math
import re

import lcdmodel

PROMPT = "> "
BANNER = "factorial on the TFT LCD"
W, H = lcdmodel.W, lcdmodel.H

# LCD layout, as documented in the README (title, result area, status line)
TITLE_H, STATUS_Y = 36, H - 18
AREA_Y = TITLE_H + 4
AREA_H = STATUS_Y - 2 - AREA_Y


def fact(n):
    return str(math.factorial(n))


def result_reply(n):
    d = fact(n)
    return re.escape("%d! = %s\r\n(%d digit%s, computed in " % (n, d, len(d), "" if len(d) == 1 else "s")) + \
        r"\d+\.\d{3} ms\)\r\n\(LCD drawn in \d+\.\d{3} ms\)\r\n"


SESSION = [
    ("5\r",        result_reply(5),                     ("result", 5)),
    ("20\r",       result_reply(20),                    ("result", 20)),
    ("0\r",        result_reply(0),                     ("result", 0)),
    ("1!\r",       result_reply(1),                     ("result", 1)),
    ("69\r",       result_reply(69),                    ("result", 69)),          # 99 digits: scale 2 at most
    ("100\r",      result_reply(100),                   ("result", 100)),         # 158 digits: scale 1
    ("1000\r",     re.escape("n must be between 0 and 999\r\n"),            ("result", 100)),
    ("12x\r",      re.escape("not a number or a command: '12x' (type help)\r\n"), ("result", 100)),
    ("\r",         None,                                ("result", 100)),
    ("help\r",     r"(?s)Commands:\r\n.*this list\r\n", ("result", 100)),
    ("pos\r",      re.escape("LCD placements driven: " + " ".join(str(k) for k in range(1, 18)) + "\r\n"), ("result", 100)),
    ("pos {P}\r",  re.escape("LCD: only placement {P} (") + r"[^)]*\)\r\n", ("result", 100)),
    ("pos 18\r",   re.escape("pos takes a number from 1 to 17, or all\r\n"), ("result", 100)),
    ("999\r",      result_reply(999),                   ("result", 999)),         # 2,565 digits: cut on the LCD
    ("turn\r",     re.escape("LCD picture: turned by 180 degrees\r\n"),  ("result", 999)),
    ("pos all\r",  re.escape("LCD: all 17 placements driven\r\n"),       ("result", 999)),
    ("3\r",        result_reply(3),                     ("result", 3)),
]


def session_for(place):
    """The session with the module's real placement (1 to 4) filled in."""
    fill = lambda x: x.replace("\\{P\\}", str(place)).replace("{P}", str(place))
    return [(fill(t), r if r is None else fill(r), l) for t, r, l in SESSION]


def count_prompts(uart):
    """Prompts so far. A prompt always starts a line ("<n>  " in the help text is not one)."""
    return uart.count("\n" + PROMPT)


def scale_for(digits):
    for s in (3, 2):
        if digits <= (W // (8 * s)) * (AREA_H // (16 * s)):
            return s
    return 1


def check_lcd(frame, want):
    """Reads the LCD frame back and compares it with `want`: ("welcome", place) or ("result", n). Returns a list
    of problems (empty: all right)."""
    bad = []
    kind, v = want
    if kind == "welcome":
        t = lcdmodel.read_text(frame, 8, 2, 2, 20)
        if t != "Factorial n!":
            bad.append("welcome title reads %r" % t)
        y = AREA_Y + 4 + 18 + 30 + 18 + 30
        t = lcdmodel.read_text(frame, 8, y, 1, 30)
        if t != "This screen is placement %d" % v:
            bad.append("welcome placement line reads %r" % t)
        return bad
    n = v
    d = fact(n)
    t = lcdmodel.read_text(frame, 8, 2, 2, 20)
    if t != "%d! =" % n:
        bad.append("title reads %r, expected %r" % (t, "%d! =" % n))
    s = scale_for(len(d))
    cols, rows = W // (8 * s), AREA_H // (16 * s)
    x0 = (W - cols * 8 * s) // 2
    fits = len(d) <= cols * rows
    shown_rows = rows if fits else rows - 1
    got = "".join(lcdmodel.read_text(frame, x0, AREA_Y + r * 16 * s, s, cols) for r in range(shown_rows))
    want_digits = d if fits else d[:cols * (rows - 1)]
    if got != want_digits:
        bad.append("digits on the LCD (scale %d) differ: %r... expected %r..." % (s, got[:40], want_digits[:40]))
    if not fits:
        t = lcdmodel.read_text(frame, x0, AREA_Y + (rows - 1) * 16, 1, cols)
        if t != "... %d more digits on the terminal" % (len(d) - len(want_digits)):
            bad.append("last row reads %r" % t)
    t = lcdmodel.read_text(frame, 8, STATUS_Y, 1, 40)
    if not re.fullmatch(r"%d digits?, computed in \d+\.\d{3} ms" % len(d), t):
        bad.append("status line reads %r" % t)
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
    session = session_for(place)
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
