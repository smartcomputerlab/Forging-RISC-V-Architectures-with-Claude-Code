#!/usr/bin/env python3
"""Runs the SHT40 firmware (firmware/freertos.hex) on the instruction-level simulator (tools/rvsim.py) with a model
of the sensor on the I2C bus (tools/sht40model.py) and the LCD model (tools/lcdmodel.py), and checks what the
terminal and the LCD show, step by step:

  1. start-up: banner, prompt, reading #1 at 0:00:00 (23.45 C, 41.27 %) on the terminal and on the LCD
  2. the sensor's values change: reading #2 comes by itself 10 s after #1, with the new values (a negative
     temperature; a humidity above 100 % that is shown as 100.00)
  3. "read": a reading at once, with the sensor's raw words; the periodic schedule does not move
  4. the sensor is unplugged: "read" reports "no answer", the LCD shows --.-- and "no sensor" in red, the LED is red
  5. a wrong CRC on the bus: "CRC error"
  6. "period 2": a reading at once, then one every 2 s
  7. "log off": readings only on the LCD (its number goes up), nothing printed; "log on" again
  8. a reading arrives while a command is half typed: the line is cleared, the report printed, then the prompt and
     the half-typed text come back, and finishing the line works
  9. help, pos, unknown command, period out of range

and at the end, what went to the ESP32-C3 on UART1: "HELLO SHT40", then one line per reading ("SHT n s T RH" or
"SHT n s ERR text"), numbered without gaps, equal to what the terminal printed (also the readings made while
"log off" kept the terminal quiet); and the memory margins: the FreeRTOS heap's lowest free size and the use of the
interrupt stack (filled with a pattern at start).

The expected numbers come from the firmware's formula computed here in binary32, each operation rounded as on the
FPU. The I2C timing seen by the sensor model is reported (it must be at least the I2C standard-mode minimum: SCL
low 4.7 us, high 4.0 us).

    python3 tools/sht_check.py [firmware/freertos.hex] [--png dir]
"""
import argparse
import os
import re
import struct
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import rvsim          # noqa: E402
import lcdmodel       # noqa: E402
import sht40model     # noqa: E402

DIV = 5               # instructions per mtime count (microsecond) in the simulator; 25 clock cycles on the board
CYCLES_PER_US = 25    # the firmware's I2C delays count clock cycles (mcycle): 25 per microsecond on the board

DEGREE = [0x00, 0x00, 0x30, 0x48, 0x48, 0x30] + [0] * 10   # the firmware's degree sign (character 0x7f)


def f32(x):
    return struct.unpack("<f", struct.pack("<f", x))[0]


def temp_of(raw):
    return f32(f32(-45.0) + f32(f32(f32(175.0) * float(raw)) / 65535.0))


def rh_of(raw):
    h = f32(f32(-6.0) + f32(f32(f32(125.0) * float(raw)) / 65535.0))
    return min(max(h, 0.0), 100.0)


def fix2(f):
    """the firmware's prvPutFix2: sign, then (uint32_t)(|f| * 100 + 0.5) in binary32"""
    s = "-" if f < 0 else ""
    h = int(f32(f32(abs(f) * f32(100.0)) + 0.5))
    return "%s%d.%02d" % (s, h // 100, h % 100)


def expected(temp, rh):
    return fix2(temp_of(sht40model.raw_temp(temp))), fix2(rh_of(sht40model.raw_rh(rh)))


def clock(s):
    return "%d:%02d:%02d" % (s // 3600, s // 60 % 60, s % 60)


class Run:
    def __init__(self, hexfile, png):
        words = [int(l, 16) for l in open(hexfile) if l.strip()]
        self.s = rvsim.Sim(words, DIV, 1, 4)
        self.dev = sht40model.Sht40(self.s)
        self.s.i2c_dev = self.dev
        self.png = png
        self.problems = []
        self.shot = 0
        lcdmodel.read_char(self.s.lcd.frame, 0, 0, 1)                 # loads the font
        lcdmodel.FONT["\x7f"] = DEGREE
        # the symbols, for the memory margins: the interrupt stack is filled with a pattern
        elf = os.path.splitext(hexfile)[0] + ".elf"
        nm = subprocess.run(["llvm-nm", elf], capture_output=True, text=True).stdout.splitlines()
        self.syms = {l.split()[2]: int(l.split()[0], 16) for l in nm if len(l.split()) == 3}
        self.stack_lo = self.syms["__bss_end"] - rvsim.RAM_BASE
        self.stack_hi = self.syms["__stack_top"] - rvsim.RAM_BASE
        for a in range(self.stack_lo, self.stack_hi - 64, 4):   # (the top 64 bytes: _start's first pushes)
            self.s.mem[a:a + 4] = b"\xa5" * 4

    def memory(self):
        """(lowest free heap bytes, interrupt stack bytes used, its size)"""
        o = self.syms["xMinimumEverFreeBytesRemaining"] - rvsim.RAM_BASE
        free = int.from_bytes(self.s.mem[o:o + 4], "little")
        used = 0
        for a in range(self.stack_lo, self.stack_hi, 4):
            if self.s.mem[a:a + 4] != b"\xa5" * 4:
                used = self.stack_hi - a
                break
        return free, used, self.stack_hi - self.stack_lo

    def out(self):
        return "".join(self.s.uart)

    def run_until(self, cond, what, limit_s=30.0):
        t_end = self.s.mtime + int(limit_s * 1e6)
        while not cond():
            if self.s.mtime > t_end:
                raise SystemExit("FAIL: waiting for %s; terminal so far:\n%s" % (what, self.out()[-1500:]))
            for _ in range(2000):
                self.s.step()

    def run_for(self, seconds):
        t = self.s.mtime + int(seconds * 1e6)
        self.run_until(lambda: self.s.mtime >= t, "time")

    def type(self, text):
        for ch in text:
            self.run_for(0.02)
            self.s.receive(ord(ch))

    def command(self, line, expect_re, what):
        """types a line and Enter, waits for the prompt after the answer, checks the answer"""
        start = len(self.out())
        self.type(line + "\r")
        self.run_until(lambda: re.search(r"\r\n> $", self.out()[start:]) is not None, "the prompt after " + repr(line))
        ans = self.out()[start:]
        if not re.search(expect_re, ans, re.S):
            self.problems.append("%s: %r answered %r" % (what, line, ans))
        return ans

    def wait_reading(self, n, what):
        pat = re.compile(r"#%d  (\d+:\d\d:\d\d)  ([^\r]*)\r\n" % n)
        self.run_until(lambda: pat.search(self.out()) is not None, "reading #%d (%s)" % (n, what))
        m = pat.search(self.out())
        self.run_until(lambda: self.s.lcd_free <= self.s.cycle and self.lcd_number() == n, "LCD showing #%d" % n, 5)
        return m.group(1), m.group(2)

    def lcd_number(self):
        t = lcdmodel.read_text(self.s.lcd.frame, 0, 64, 1, 20)
        m = re.match(r"#(\d+) ", t)
        return int(m.group(1)) if m else None

    def check_lcd(self, temp, rh, n, secs, status, what):
        f = self.s.lcd.frame
        rt = lcdmodel.read_text
        got = {"temp": rt(f, 0, 0, 2, 6), "unit_t": rt(f, 96, 0, 2, 2), "label_t": rt(f, 128, 8, 1, 4),
               "rh": rt(f, 0, 32, 2, 6), "unit_rh": rt(f, 112, 32, 2, 1), "label_rh": rt(f, 128, 40, 1, 3),
               "status": rt(f, 0, 64, 1, 20)}
        left = "#%d %s" % (n, clock(secs))
        want = {"temp": temp.rjust(6), "unit_t": "\x7fC", "label_t": "temp", "rh": rh.rjust(6), "unit_rh": "%",
                "label_rh": " RH", "status": left + " " * (20 - len(left) - len(status)) + status}
        for k in want:
            if got[k] != want[k]:
                self.problems.append("LCD %s (%s): reads %r, expected %r" % (k, what, got[k], want[k]))
        ink = {c for y in range(0, 32) for x in range(0, 96) for c in [f[y][x]] if c != 0}
        if temp == "--.--":
            if ink != {0x8410}:
                self.problems.append("LCD (%s): the missing temperature is not grey: colours %s" % (what, sorted(ink)))
        elif ink != {0xfd20}:
            self.problems.append("LCD (%s): the temperature is not orange: colours %s" % (what, sorted(ink)))
        st_ink = {c for y in range(64, 80) for x in range(0, 160) for c in [f[y][x]] if c != 0}
        if st_ink != ({0xf800} if temp == "--.--" else {0xffff}):
            self.problems.append("LCD (%s): status line colours %s" % (what, sorted(st_ink)))
        if self.png:
            self.shot += 1
            lcdmodel.save_png(f, os.path.join(self.png, "lcd_%02d.png" % self.shot))
        print("  LCD %-34s %s | %s | %s" % (what + ":", got["temp"] + " " + got["unit_t"].replace("\x7f", "deg "),
                                            got["rh"] + " " + got["unit_rh"], got["status"]))

    def check_led(self, want, what):
        if self.s.led != want:
            self.problems.append("LED after %s: %d, expected %d" % (what, self.s.led, want))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("hex", nargs="?", default=os.path.join(HERE, "..", "firmware", "freertos.hex"))
    ap.add_argument("--png", help="directory for pictures of the LCD")
    args = ap.parse_args()
    if args.png:
        os.makedirs(args.png, exist_ok=True)
    r = Run(args.hex, args.png)
    s, dev, P = r.s, r.dev, r.problems
    GREEN, RED = 2, 1

    def reading_ok(n, temp, rh, what, secs=None):
        when, text = r.wait_reading(n, what)
        t, h = expected(temp, rh)
        want = "T = %s C  RH = %s %%" % (t, h)
        if not text.startswith(want):
            P.append("reading #%d (%s): %r, expected %r" % (n, what, text, want))
        if secs is not None and when != clock(secs):
            P.append("reading #%d (%s): at %s, expected %s" % (n, what, when, clock(secs)))
        r.check_lcd(t, h, n, int(when.split(":")[2]) + 60 * int(when.split(":")[1]), "every %ds" % period[0], what)
        r.check_led(GREEN, "reading #%d" % n)
        print("  #%d at %s: %s" % (n, when, text))
        return when

    period = [10]
    print("1. start-up")
    r.run_until(lambda: "\r\n> " in r.out(), "the first prompt")
    if "SHT40 temperature and humidity" not in r.out():
        P.append("banner missing")
    if not s.lcd.ready():
        P.append("LCD not set up at start-up")
    if [e[0] for e in dev.log if e[0] != "sent"][:3] != ["soft reset", "serial", "measure"]:
        P.append("start-up: expected soft reset, serial number, measurement; the sensor saw %s" % dev.log[:3])
    reading_ok(1, 23.45, 41.27, "start-up", 0)
    t1 = s.mtime

    print("2. new values, the next reading comes by itself after 10 s")
    dev.temp, dev.rh = -5.5, 101.0
    reading_ok(2, -5.5, 101.0, "periodic, 10 s later", 10)
    if expected(-5.5, 101.0)[1] != "100.00":
        P.append("model: RH above 100 should show 100.00")

    print("3. read")
    dev.temp, dev.rh = 21.0, 55.5
    ans = r.command("read", r"#3  0:00:1\d  T = ", "read")
    rt, rh = sht40model.raw_temp(21.0), sht40model.raw_rh(55.5)
    m = re.search(r"sensor words T 0x([0-9a-f]{4}), RH 0x([0-9a-f]{4}); SHT40 at 0x44, serial 0x1234abcd; "
                  r"converted on the FPU in (\d+) clock cycles", ans)
    if not m or int(m.group(1), 16) != rt or int(m.group(2), 16) != rh:
        P.append("read: raw words %r, expected 0x%04x 0x%04x" % (m and m.groups(), rt, rh))
    else:
        print("  read: sensor words 0x%s 0x%s, FPU conversion %s cycles" % m.groups())
    reading_ok(3, 21.0, 55.5, "read")
    when4 = reading_ok(4, 21.0, 55.5, "periodic after read", 20)      # schedule kept: 20 s after #1

    print("4. sensor unplugged")
    dev.present = False
    ans = r.command("read", r"#5  \d:\d\d:\d\d  sensor error: no answer \(P5 row A", "unplugged")
    r.run_until(lambda: r.lcd_number() == 5, "LCD #5")
    secs = int(re.search(r"#5  0:00:(\d\d)", ans).group(1))
    r.check_lcd("--.--", "--.--", 5, secs, "no sensor", "sensor unplugged")
    r.check_led(RED, "sensor unplugged")

    print("5. CRC errors: one is retried, three in a row are reported")
    dev.present, dev.bad_crc = True, 3
    r.command("read", r"#6  \d:\d\d:\d\d  sensor error: CRC error", "3 bad CRCs")
    r.run_until(lambda: r.lcd_number() == 6, "LCD #6")
    r.check_led(RED, "CRC error")
    dev.bad_crc = 1
    r.command("read", r"#7  \d:\d\d:\d\d  T = 21\.00 C  RH = 55\.50 %  \(1 retry\)", "1 bad CRC, retried")
    r.check_led(GREEN, "a retried reading")

    print("6. period 2")
    period[0] = 2
    r.command("period 2", r"period: 2 s, starting now", "period 2")
    w7 = reading_ok(8, 21.0, 55.5, "after period 2")
    t7 = s.mtime
    w8 = reading_ok(9, 21.0, 55.5, "2 s later")
    secs7, secs8 = (int(w.split(":")[2]) + 60 * int(w.split(":")[1]) for w in (w7, w8))
    if secs8 - secs7 != 2:
        P.append("period 2: readings at %s and %s" % (w7, w8))
    r.command("period", r"period: 2 s\r\n", "period")

    print("7. log off")
    r.command("log off", r"log: readings only on the LCD", "log off")
    start = len(r.out())
    n0 = r.lcd_number()
    r.run_for(4.5)
    if r.out()[start:] != "":
        P.append("log off: printed %r" % r.out()[start:])
    if not (r.lcd_number() or 0) >= n0 + 2:
        P.append("log off: LCD reading number %s, expected at least %d" % (r.lcd_number(), n0 + 2))
    print("  4.5 s with log off: nothing printed, LCD went from #%d to #%s" % (n0, r.lcd_number()))
    r.command("log on", r"log: each reading is printed here", "log on")

    print("8. a reading while a line is half typed")
    start = len(r.out())
    r.type("peri")
    n = r.lcd_number() + 1
    pat = re.compile(r"\r\x1b\[K#%d  [^\r]*\r\n> peri" % n)
    r.run_until(lambda: pat.search(r.out()[start:]) is not None, "the report and the half-typed line again", 5)
    print("  terminal: %r" % r.out()[start:])
    r.command("od", r"period: 2 s\r\n", "the line finished after the report")

    print("9. other commands")
    r.command("help", r"read +measure now.*period <s>.*log on\|off.*pos <k>.*search.*turn", "help")
    r.command("pos", r"LCD: placement 4 \(P3 right, CS row B\)", "pos")
    r.command("hello", r"unknown command 'hello': type help", "unknown")
    r.command("period 1", r"period takes a number of seconds from 2 to 3600", "period 1")
    r.command("period 99999", r"period takes a number of seconds from 2 to 3600", "period 99999")

    print("10. the lines sent to the ESP32-C3 on UART1")
    esp = "".join(s.uart1)
    lines = esp.split("\n")
    if lines[-1] != "":
        P.append("UART1: the last line is not finished: %r" % lines[-1])
    lines = lines[:-1]
    if not lines or lines[0] != "HELLO SHT40":
        P.append("UART1: first line %r, expected 'HELLO SHT40'" % (lines[:1],))
    term = {int(m.group(1)): (m.group(2), m.group(3))
            for m in re.finditer(r"#(\d+)  (\d+:\d\d:\d\d)  ([^\r]*)\r\n", r.out())}
    n_ok = n_err = 0
    for k, line in enumerate(lines[1:], 1):
        m = re.fullmatch(r"SHT (\d+) (\d+) (-?\d+\.\d\d) (\d+\.\d\d)|SHT (\d+) (\d+) ERR (.+)", line)
        if not m:
            P.append("UART1: line %r" % line)
            continue
        n = int(m.group(1) or m.group(5))
        secs = int(m.group(2) or m.group(6))
        if n != k:
            P.append("UART1: reading number %d where %d was expected" % (n, k))
        if n in term:
            when, text = term[n]
            if clock(secs) != when:
                P.append("UART1: reading #%d at %d s, the terminal says %s" % (n, secs, when))
            if m.group(3):
                n_ok += 1
                want = "T = %s C  RH = %s %%" % (m.group(3), m.group(4))
                if not text.startswith(want):
                    P.append("UART1: #%d %r, the terminal says %r" % (n, line, text))
            else:
                n_err += 1
                short = {"no sensor": "no answer", "CRC error": "CRC error"}.get(m.group(7), "?")
                if "sensor error: " + short not in text:
                    P.append("UART1: #%d %r, the terminal says %r" % (n, line, text))
    unprinted = [l for l in lines[1:] if int(l.split()[1]) not in term]
    print("  %d lines: HELLO, %d readings (%d checked against the terminal: %d values, %d errors; %d made while "
          "'log off' kept the terminal quiet)" % (len(lines), len(lines) - 1, n_ok + n_err, n_ok, n_err, len(unprinted)))
    for l in lines[:3] + ["..."] + [l for l in lines if "ERR" in l]:
        print("    " + l)
    if len(unprinted) < 2:
        P.append("UART1: the readings made with 'log off' should still go to the ESP32-C3")
    free, used, size = r.memory()
    print("memory: heap never below %d bytes free; interrupt stack %d of %d bytes used" % (free, used, size))
    if free < 256:
        P.append("heap: only %d bytes left at the lowest" % free)
    if used > size // 2:
        P.append("interrupt stack: %d of %d bytes used" % (used, size))

    # bus timing and the rest
    tim = dev.timing_report(CYCLES_PER_US)
    print("I2C timing (board): SCL high >= %.2f us, low >= %.2f us, data setup >= %.2f us, hold after SCL falls "
          ">= %.2f us; SCL about %.0f kHz" % (tim["scl_high_us"], tim["scl_low_us"], tim["setup_us"], tim["hold_us"],
                                               1000 / (tim["scl_high_us"] + tim["scl_low_us"])))
    if tim["scl_high_us"] < 18 or tim["scl_low_us"] < 18 or tim["setup_us"] < 18 or tim["hold_us"] < 1.9:
        P.append("I2C timing below the standard-mode minimum: %s" % tim)
    print("sensor: %d results sent, %d read addresses refused while measuring; %d overruns, %d timer interrupts, "
          "%d instructions, board time %.1f s" % (dev.readings, dev.nacked_reads, s.overruns, s.interrupts, s.cycle,
                                                  s.mtime / 1e6))
    if s.overruns:
        P.append("%d received bytes were overwritten before the firmware read them" % s.overruns)
    if dev.nacked_reads:
        P.append("%d read addresses came before the measurement time (the firmware should sleep long enough)"
                 % dev.nacked_reads)
    bad_log = [e for e in dev.log if e[0] in ("unsupported command", "read without measurement")]
    if bad_log:
        P.append("sensor model saw: %s" % bad_log)
    if s.led == 7:
        P.append("fault: all LED colours on")

    print("11. an SHT40 of the 0x45 variant (SHT40-BD1B): found by the address search")
    r2 = Run(args.hex, None)
    r2.dev.addr = 0x45
    r2.dev.temp, r2.dev.rh = 30.0, 60.0
    r2.run_until(lambda: re.search(r"#1  [^\r]*\r\n", r2.out()) is not None, "reading #1 with the 0x45 sensor", 5)
    got = re.search(r"#1  [^\r]*", r2.out()).group(0)
    t, h = expected(30.0, 60.0)
    print("  " + got)
    if "T = %s C  RH = %s %%" % (t, h) not in got:
        P.append("0x45 variant: %r, expected T = %s, RH = %s" % (got, t, h))
    del t1, t7, when4
    for p in P:
        print("FAIL: " + p)
    print("PASS" if not P else "FAIL")
    sys.exit(0 if not P else 1)


if __name__ == "__main__":
    main()
