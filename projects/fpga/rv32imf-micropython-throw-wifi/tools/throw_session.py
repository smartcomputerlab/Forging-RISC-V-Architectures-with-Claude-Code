#!/usr/bin/env python3
"""The throw session of the FreeRTOS throw-wifi project (tools/throw_check.py: 30 lines typed on the terminal and
sent by the ESP32, the model of the computation, the checks of the terminal, the LCD and the lines to the ESP32),
played against the MicroPython system in the instruction-level simulator: the boot ROM (boot/boot.hex) copies
MicroPython from the flash file into the SDRAM, MicroPython runs app.py. The same checks as the FreeRTOS firmware's,
unchanged: every digit of every result, every reply in order, the prompts, the LCD screens, the ESP32 lines.

    python3 tools/throw_session.py boot/boot.hex <flash file> [--png DIR]
"""
import argparse
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import lcdmodel                   # noqa: E402
import mpysim                     # noqa: E402
import throw_check as fact_check  # noqa: E402


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("rom")
    ap.add_argument("flash")
    ap.add_argument("--png", help="directory for the LCD frames (PNG)")
    ap.add_argument("--limit", type=float, default=2000.0, help="give up after this much mtime, in board seconds")
    args = ap.parse_args()
    place = fact_check.DEFAULT_PLACE                                   # the LCD model sits at placement 4
    s = mpysim.load(args.rom, args.flash)
    session = fact_check.session_for(place)
    t_limit = int(args.limit * 1e6)
    out = lambda: "".join(s.uart)
    problems = []

    def run_until(cond):
        while not cond():
            if s.mtime >= t_limit:
                raise SystemExit("FAIL: time limit reached; UART so far:\n" + out())
            for _ in range(2000):
                s.step()

    def prompts():
        return fact_check.count_prompts(out())

    def look(k, want, label):
        bad = s.lcd.errors[:] + ([] if want is None else fact_check.check_lcd(s.lcd.frame, want))
        s.lcd.errors.clear()
        print("  LCD after %-16s %s" % (label, "not checked" if want is None else ("ok" if not bad else "WRONG")))
        for b in bad:
            problems.append("LCD after %s: %s" % (label, b))
        if args.png:
            lcdmodel.save_png(s.lcd.frame, "%s/lcd_%02d.png" % (args.png, k))

    run_until(lambda: prompts() >= 1)                                  # boot, banner, display started, first prompt
    if not s.lcd.ready():
        problems.append("LCD not set up at start-up")
    look(99, ("welcome", str(place), False), "start-up")
    gap = 20000                                                        # 20 ms between two characters
    typed = 0
    for k, (line, _, want) in enumerate(session):
        if line == "WAIT":                                             # the search reaches the real placement
            run_until(lambda: s.lcd.ready() and not fact_check.check_lcd(s.lcd.frame, want))
            t = s.mtime + 500000
            run_until(lambda: s.mtime >= t)
            look(k, want, "search")
            continue
        if line.startswith("@web "):                                   # from the ESP32: the whole line at once
            t = s.mtime + gap
            run_until(lambda: s.mtime >= t)
            s.receive1(line[5:])
        else:
            for ch in line:
                t = s.mtime + gap
                run_until(lambda: s.mtime >= t)
                s.receive(ord(ch))
        typed += 1
        run_until(lambda: prompts() >= typed + 1)
        if line.strip() == "pos %d" % place and not s.lcd.ready():
            problems.append("LCD not set up after %r" % line.strip())
        look(k, want, repr(line.strip()))
    for _ in range(200000):                                            # anything more must not come
        s.step()

    uart = out()
    shown = uart if len(uart) < 7000 else uart[:7000] + "..."
    print("UART:\n" + shown.replace("\r\n", "\n").replace("\r", "\\r").replace("\b", "<BS>"))
    print("%d instructions, %.1f s of board time, %d received bytes" % (s.cycle, s.mtime / 1e6, s.rx_bytes))
    ok, report = fact_check.check_terminal(uart, place)
    uart1 = "".join(s.uart1)
    print("UART1 (to the ESP32):\n" + uart1)
    ok1, report1 = fact_check.check_esp(uart1, place)
    ok = ok and ok1
    report += report1
    if s.rx_dropped or s.rx1_dropped:
        ok = False
        report.append("FAIL: received bytes lost (USB %d, UART1 %d)" % (s.rx_dropped, s.rx1_dropped))
    if s.lcd.madctl not in (0x78, 0xa8):
        ok = False
        report.append("FAIL: MADCTL 0x%02x at the end, expected a landscape setting" % (s.lcd.madctl or 0))
    for p in problems:
        ok = False
        report.append("FAIL: " + p)
    print("\n".join(report))
    print("PASS" if ok else "FAIL")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
