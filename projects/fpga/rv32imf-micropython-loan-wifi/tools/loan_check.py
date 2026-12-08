"""The test session of the loan application (micropython/app.py) and the checks of what the terminal, the LCD and
the ESP32 line show; the same form as tools/throw_check.py of the throw projects. Used by tools/loan_session.py and
tools/upy_check.py.

The expected results come from a model written here: the application's computation in the same order of
single-precision operations, each rounded to binary32 (struct), rounded half up to 2 decimals from the exact value of
the float (Python's Decimal); and a sanity check of the model against the exact formula in 60-digit decimal
arithmetic (relative error below 1e-6).

Each entry: (bytes typed, what the terminal must show for it (regular expression) or None, what the LCD must show
afterwards or None). "@web ..." lines come from the ESP32 (UART1). A line typed as "WAIT" is not typed: the harness
waits until the LCD (searching) shows the start screen of the real placement.
"""
import re
import struct
from decimal import Decimal, ROUND_HALF_UP, getcontext

import lcdmodel

getcontext().prec = 60
PROMPT = "> "
BANNER = "the monthly repayment of a loan"
DEFAULT_PLACE = 4          # where the application starts the display (found on the board)


def f32(x):
    """x (a double) rounded to binary32, as a double."""
    return struct.unpack("<f", struct.pack("<f", x))[0]


def loan(a100, i100, years):
    """(M, T, C) as binary32 values: the application's operations, in its order."""
    a = f32(f32(float(a100)) / 100.0)
    n = 12 * years
    if i100 == 0:
        m = f32(a / f32(float(n)))
    else:
        r = f32(f32(float(i100)) / 120000.0)
        u, b, k = 0.0, r, n
        while k:
            if k & 1:
                u = f32(f32(u + b) + f32(u * b))
            k >>= 1
            if k:
                b = f32(b * f32(2.0 + b))
        m = f32(f32(f32(a * r) * f32(1.0 + u)) / u)
    t = f32(m * f32(float(n)))
    c = f32(t - a)
    return m, t, c


def exact(a100, i100, years):
    """M by the formula, in 60-digit decimal arithmetic"""
    a, n = Decimal(a100) / 100, 12 * years
    if i100 == 0:
        return a / n
    r = Decimal(i100) / 120000
    return a * r / (1 - (1 + r) ** (-n))


def fix2(x):
    return str(Decimal(x).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP))


def hund(v100):
    return "%d.%02d" % (v100 // 100, v100 % 100)


def sanity(a100, i100, years):
    """The model against the exact formula: M within 1e-6 relative"""
    m = loan(a100, i100, years)[0]
    e = exact(a100, i100, years)
    if e:
        assert abs(Decimal(m) - e) / e < Decimal("1e-6"), (a100, i100, years, m, e)


def result_reply(a100, i100, years, on_lcd=True):
    sanity(a100, i100, years)
    m, t, c = loan(a100, i100, years)
    text = ("A = %s, I = %s %% per year, N = %d years (%d months)\r\nmonthly payment  M = %s\r\n"
            "total paid       T = %s\r\ntotal interest   C = %s\r\n"
            % (hund(a100), hund(i100), years, 12 * years, fix2(m), fix2(t), fix2(c)))
    tail = r"\(computed in \d+\.\d{3} ms\)\r\n"
    if on_lcd:
        tail += r"\(LCD drawn in \d+\.\d{3} ms\)\r\n"
    else:
        tail += re.escape("(not on the LCD yet: first type pos <k> with the number the LCD shows)\r\n")
    return re.escape(text) + tail


NAMES = {1: "P3 left, CS row A", 2: "P3 left, CS row B", 3: "P3 right, CS row A", 4: "P3 right, CS row B"}
BAD_TEXT = "type A I N, e.g. 200000 3.5 20 (A up to 7 digits and 2 decimals, I in % up to 99.99, N whole years)"
BAD = re.escape(BAD_TEXT + ", or help: '")
NERR = re.escape("N must be 1 to 50 years\r\n")

SESSION = [
    ("200000 3.5 20\r",        result_reply(20000000, 350, 20),   ("result", 20000000, 350, 20)),
    ("pos {P}\r",              re.escape("LCD: placement {P} (") + r"[^)]*\)\r\n", ("result", 20000000, 350, 20)),
    ("10000 5 3\r",            result_reply(1000000, 500, 3),     ("result", 1000000, 500, 3)),
    ("250000, 2.75, 25\r",     result_reply(25000000, 275, 25),   ("result", 25000000, 275, 25)),
    ("12000 0 2\r",            result_reply(1200000, 0, 2),       ("result", 1200000, 0, 2)),       # no interest
    ("9999999.99 99.99 50\r",  result_reply(999999999, 9999, 50), ("result", 999999999, 9999, 50)), # the largest
    ("0.01 0.01 1\r",          result_reply(1, 1, 1),             ("result", 1, 1, 1)),             # the smallest
    ("100000 12 1\r",          result_reply(10000000, 1200, 1),   ("result", 10000000, 1200, 1)),
    ("1000000 4.25 30\r",      result_reply(100000000, 425, 30),  ("result", 100000000, 425, 30)),
    ("5000 1.5 50\r",          result_reply(500000, 150, 50),     ("result", 500000, 150, 50)),
    ("100000 5 51\r",          NERR,                              ("result", 500000, 150, 50)),
    ("100000 5 0\r",           NERR,                              ("result", 500000, 150, 50)),
    ("100000 5\r",             BAD + re.escape("100000 5'\r\n"), ("result", 500000, 150, 50)),
    ("12345678 5 10\r",        BAD + re.escape("12345678 5 10'\r\n"), ("result", 500000, 150, 50)),
    ("1000 123 10\r",          BAD + re.escape("1000 123 10'\r\n"), ("result", 500000, 150, 50)),
    ("1000 5 2.5\r",           BAD + re.escape("1000 5 2.5'\r\n"), ("result", 500000, 150, 50)),
    ("1000.123 5 2\r",         BAD + re.escape("1000.123 5 2'\r\n"), ("result", 500000, 150, 50)),
    ("abc\r",                  BAD + re.escape("abc'\r\n"),       ("result", 500000, 150, 50)),
    ("\r",                     None,                              ("result", 500000, 150, 50)),
    ("help\r",                 r"(?s)Commands:\r\n.*this list\r\n", ("result", 500000, 150, 50)),
    ("pos\r",                  re.escape("LCD: placement {P} (") + r"[^)]*\)\r\n", ("result", 500000, 150, 50)),
    ("turn\r",                 re.escape("LCD picture: turned by 180 degrees\r\n"), ("result", 500000, 150, 50)),
    ("30000 7.9 4\r",          result_reply(3000000, 790, 4),     ("result", 3000000, 790, 4)),
    ("@web 200000 3.5 20\n",   re.escape("[web] 200000 3.5 20\r\n") + result_reply(20000000, 350, 20),
                               ("result", 20000000, 350, 20)),
    ("@web 15000,6,5\n",       re.escape("[web] 15000,6,5\r\n") + result_reply(1500000, 600, 5),
                               ("result", 1500000, 600, 5)),
    ("@web 1000 5 60\n",       re.escape("[web] 1000 5 60\r\n") + NERR, ("result", 1500000, 600, 5)),
    ("@web help\n",            re.escape("[web] help\r\n(only loans are accepted from the web page)\r\n"),
                               ("result", 1500000, 600, 5)),
    ("@web 7.5 abc\n",         re.escape("[web] 7.5 abc\r\n") + BAD + re.escape("7.5 abc'\r\n"), ("result", 1500000, 600, 5)),
    ("search\r",               re.escape("LCD: searching; type pos <k> with the number the LCD shows\r\n"), None),
    ("7000 3 2\r",             result_reply(700000, 300, 2, on_lcd=False), None),               # while searching
    ("WAIT",                   None,                              ("welcome", "{P}", True)),
    ("pos {P}\r",              re.escape("LCD: placement {P} (") + r"[^)]*\)\r\n", ("welcome", "{P}", False)),
    ("150000 3.9 15\r",        result_reply(15000000, 390, 15),   ("result", 15000000, 390, 15)),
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


def parse_loan(line):
    """The application's reading of a line: (a100, i100, years), or None if it is not three numbers (as app.parse)."""
    p, vals = line, []
    for k, (mi, mf) in enumerate(((7, 2), (2, 2), (2, 0))):
        if k > 0:
            q = p.lstrip(" ,\t")
            if q == p:
                return None
            p = q
        m = re.match(r"(\d*)(?:\.(\d*))?", p)
        ip, fp = m.group(1), m.group(2) or ""
        if len(ip) + len(fp) == 0 or len(ip) > mi or len(fp) > mf:
            return None
        vals.append(int(ip or "0") * 100 + int((fp + "00")[:2] or "0") if mf else int(ip or "0"))
        p = p[m.end():]
    return tuple(vals) if p == "" else None


def esp_expect(typed):
    """The line the application must send to the ESP32 for one session entry (a regular expression), or None."""
    web = typed.startswith("@web ")
    line = (typed[5:] if web else typed).strip().lower()
    src = "web" if web else "usb"
    if line == "" or line == "wait":
        return None
    if web and not line[0].isdigit():
        return re.escape("ERR web only loans: A I N")
    t = parse_loan(line)
    if t is None:
        return re.escape("ERR web " + BAD_TEXT) if web else None
    a100, i100, years = t
    if not 1 <= years <= 50:
        return re.escape("ERR %s N must be 1 to 50 years" % src)
    m, tt, c = loan(a100, i100, years)
    return re.escape("RES %s %s %s %d %s %s %s " % (src, hund(a100), hund(i100), years, fix2(m), fix2(tt), fix2(c))) + r"\d+"


def check_esp(uart1, place):
    """Everything sent to the ESP32: HELLO, then one RES or ERR line per loan or refused line, in order."""
    report = []
    lines = uart1.split("\n")
    if lines[-1] != "":
        return False, ["FAIL: the ESP32 output does not end with a whole line: %r" % lines[-1]]
    lines = lines[:-1]
    want = [re.escape("HELLO RV32IMF loan")] + [e for e in (esp_expect(t) for t, _, _ in session_for(place)) if e]
    ok = len(lines) == len(want) and all(re.fullmatch(w, l) for w, l in zip(want, lines))
    if not ok:
        for k, (w, l) in enumerate(zip(want, lines)):
            if not re.fullmatch(w, l):
                report.append("FAIL: ESP32 line %d is %r, expected /%s/" % (k + 1, l, w))
                break
        if len(lines) != len(want):
            report.append("FAIL: %d lines to the ESP32, expected %d" % (len(lines), len(want)))
    report.append("%d lines to the ESP32 (HELLO, RES, ERR), all as expected" % len(lines) if ok else "")
    return ok, [r for r in report if r]


def count_prompts(uart):
    """Prompts so far. A prompt always starts a line."""
    return uart.count("\n" + PROMPT)


def check_lcd(frame, want):
    """Reads the LCD frame back and compares it with `want`: ("welcome", place, searching) or
    ("result", a100, i100, years). Returns a list of problems (empty: all right)."""
    bad = []
    t = lcdmodel.read_text
    if want[0] == "welcome":
        _, place, searching = want
        place = int(place)
        exp = [(0, "  Loan: M, T, C"), (16, "This is placement %d" % place), (32, NAMES[place]),
               (48, ("Type: pos %d" % place) if searching else "LCD ready."), (64, "e.g. 200000 3.5 20")]
    else:
        _, a100, i100, years = want
        m, tt, c = loan(a100, i100, years)
        exp = [(0, "A=%s N=%dy" % (hund(a100), years)), (16, "I = %s %%/year" % hund(i100)),
               (32, "M = %s/month" % fix2(m)), (48, "Total = %s" % fix2(tt)), (64, "Int. = %s" % fix2(c))]
    for y, e in exp:
        got = t(frame, 0, y, 1, 20)
        if got != e:
            bad.append("line at y=%d reads %r, expected %r" % (y, got, e))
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
    for a, i, y in ((20000000, 350, 20), (1000000, 500, 3), (999999999, 9999, 50), (1200000, 0, 2)):
        print(hund(a), hund(i), y, [fix2(x) for x in loan(a, i, y)], "exact M", exact(a, i, y))
