#!/usr/bin/env python3
"""The whole MicroPython system on the instruction-level simulator (tools/mpysim.py), from the boot ROM on, with the
SHT40 and LCD models, checking what the terminal and the LCD show:

  1. boot: the ROM's SDRAM test and image check, MicroPython's banner, the application starting by itself,
     "HELLO SHT40" on UART1 (to the ESP32-C3)
  2. readings #1 and #2, 10 s apart, with the model's values (terminal, LCD, and the UART1 line
     "SHT n secs T RH" with the terminal's digits)
  3. new values (a negative temperature, humidity above 100 % shown as 100.00)
  4. the sensor unplugged: an error on the terminal, "no sensor" in red and --.-- on the LCD, "SHT n secs ERR no
     sensor" on UART1; plugged in again: back
  5. Ctrl-C: KeyboardInterrupt, the >>> prompt
  6. the REPL: app.read(), arithmetic and floats, math, help(), drawing on the LCD with board.lcd_text, gc
  7. Ctrl-D: soft reset, the application starts again
  8. boot errors: no image in the flash, a corrupted image, an SDRAM with a broken address line (bit 20 stuck)

    python3 tools/mpy_check.py boot/boot.hex flash.bin     (flash.bin: tools/mkimage.py --combine ...)
"""
import os
import re
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import mpysim       # noqa: E402
import lcdmodel     # noqa: E402
import sht40model   # noqa: E402

DEGREE = [0x00, 0x00, 0x30, 0x48, 0x48, 0x30] + [0] * 10
P = []


def esp_lines(sim):
    """the complete lines sent on UART1 so far"""
    return "".join(sim.uart1).split("\n")[:-1]


class Run:
    def __init__(self, rom, flash, sim_class=mpysim.MpySim):
        words = [int(l, 16) for l in open(rom) if l.strip()]
        self.s = sim_class(words, flash)
        lcdmodel.read_char(self.s.lcd.frame, 0, 0, 1)
        lcdmodel.FONT["\x7f"] = DEGREE

    def out(self):
        return "".join(self.s.uart)

    def until(self, cond, what, limit_s=60.0):
        t_end = self.s.mtime + limit_s * 1e6
        while not cond():
            if self.s.mtime > t_end:
                raise SystemExit("FAIL: waiting for %s (board time %.1f s); terminal so far:\n%s"
                                 % (what, self.s.mtime / 1e6, self.out()[-2000:]))
            for _ in range(20000):
                self.s.step()

    def type(self, text):
        for ch in text:
            self.s.receive(ord(ch))

    def repl(self, line, expect, what):
        n = self.out().count(">>> ")
        start = len(self.out())
        self.type(line + "\r")
        self.until(lambda: self.out().count(">>> ") > n, "the prompt after %r" % line, 30)
        ans = self.out()[start:]
        if not re.search(expect, ans, re.S):
            P.append("REPL %s: %r answered %r" % (what, line, ans))
        print("  >>> %-45s %s" % (line, ans.replace("\r\n", " | ")[len(line):].strip(" |")[:70]))
        return ans

    def lcd(self):
        f = self.s.lcd.frame
        t = lcdmodel.read_text
        return t(f, 0, 0, 2, 6), t(f, 0, 32, 2, 6), t(f, 0, 64, 1, 20)


def exact(temp, rh):
    rt, rr = sht40model.raw_temp(temp), sht40model.raw_rh(rh)
    return -45 + 175 * rt / 65535, min(max(-6 + 125 * rr / 65535, 0.0), 100.0)


def settle(r):
    """the line is printed before the LCD is redrawn: give the drawing 1 s (it takes well under 0.1 s)"""
    t = r.s.mtime + 1e6
    r.until(lambda: r.s.mtime >= t, "time", 5)


def check_reading(r, n, temp, rh, what, since=0):
    """reading #n in the terminal output after position `since`"""
    pat = re.compile(r"#%d  (\d+):(\d\d):(\d\d)  T = (-?\d+\.\d\d) C  RH = (\d+\.\d\d) %%\r\n" % n)
    r.until(lambda: pat.search(r.out(), since) is not None, "reading #%d (%s)" % (n, what), 30)
    m = pat.search(r.out(), since)
    t, h = float(m.group(4)), float(m.group(5))
    et, eh = exact(temp, rh)
    if abs(t - et) > 0.011 or abs(h - eh) > 0.011:
        P.append("reading #%d (%s): T %s RH %s, the sensor model gives %.4f %.4f" % (n, what, t, h, et, eh))
    # the LCD: the same numbers, after its redraw (the line is printed first)
    settle(r)
    lt, lh, st = r.lcd()
    if lt.strip() != m.group(4) or lh.strip() != m.group(5) or not st.endswith("cloud"):
        P.append("LCD #%d (%s): %r %r %r, terminal %s %s" % (n, what, lt, lh, st, m.group(4), m.group(5)))
    # UART1: the same reading for the ESP32-C3, with the seconds since the start
    secs = int(m.group(1)) * 3600 + int(m.group(2)) * 60 + int(m.group(3))
    want = "SHT %d %d %s %s" % (n, secs, m.group(4), m.group(5))
    if want not in esp_lines(r.s):
        P.append("UART1 #%d (%s): %r not among %r" % (n, what, want, esp_lines(r.s)[-3:]))
    print("  #%d at %s:%s:%s  T = %s  RH = %s   LCD: %r %r %r   UART1: %r"
          % (n, m.group(1), m.group(2), m.group(3), t, h, lt, lh, st, want))
    return int(m.group(2)) * 60 + int(m.group(3))


def main():
    rom, flash = sys.argv[1], sys.argv[2]
    t_start = time.time()
    r = Run(rom, open(flash, "rb").read())
    s = r.s

    print("1. boot")
    r.until(lambda: "SHT40 every 10 s" in r.out(), "the application", 60)
    for want in ("boot ROM: SDRAM ok", "checksum ok; starting MicroPython", "MicroPython 1.24.1 on the iCESugar-Pro",
                 "heap 1024 KiB"):
        if want not in r.out():
            P.append("boot: %r missing" % want)
    print("  " + r.out().strip().replace("\r\n", "\n  ").replace("\n\n", "\n"))
    r.until(lambda: esp_lines(s), "the first line on UART1", 5)
    if esp_lines(s)[:1] != ["HELLO SHT40"]:
        P.append("UART1 at start: %r" % esp_lines(s)[:2])
    if not s.flash.awake or s.flash.log[:2] != [0xAB, 0x03]:
        P.append("flash: commands %s, expected 0xAB then 0x03" % s.flash.log[:3])

    print("2. readings every 10 s")
    s1 = check_reading(r, 1, 23.45, 41.27, "start")
    s2 = check_reading(r, 2, 23.45, 41.27, "10 s later")
    if s2 - s1 != 10:
        P.append("readings %d s apart, expected 10" % (s2 - s1))

    print("3. new values")
    s.i2c_dev.temp, s.i2c_dev.rh = -5.5, 101.0
    check_reading(r, 3, -5.5, 101.0, "negative T, RH above 100")

    print("4. sensor unplugged, then back")
    s.i2c_dev.present = False
    pat = re.compile(r"#4  sensor error: ([^\r]*)\r\n")
    r.until(lambda: pat.search(r.out()) is not None, "the error of reading #4", 30)
    print("  " + pat.search(r.out()).group(0).strip())
    settle(r)
    lt, lh, st = r.lcd()
    reds = {c for y in range(64, 80) for x in range(160) for c in [s.lcd.frame[y][x]] if c != 0}
    if lt.strip() != "--.--" or lh.strip() != "--.--" or not st.endswith("no sensor") or reds != {0xF800} or s.led != 1:
        P.append("sensor unplugged: LCD %r %r %r colours %s, LED %d" % (lt, lh, st, reds, s.led))
    print("  LCD: %r %r %r, red status line, LED red; UART1: %r" % (lt, lh, st, esp_lines(s)[-1]))
    if not re.fullmatch(r"SHT 4 \d+ ERR no sensor", esp_lines(s)[-1]):
        P.append("UART1 for the failed reading: %r" % esp_lines(s)[-1])
    s.i2c_dev.present = True
    s.i2c_dev.temp, s.i2c_dev.rh = 21.0, 55.5
    check_reading(r, 5, 21.0, 55.5, "plugged in again")

    print("5. Ctrl-C")
    n = r.out().count(">>> ")
    r.type("\x03")
    r.until(lambda: r.out().count(">>> ") > n, "the prompt after Ctrl-C", 15)
    if "KeyboardInterrupt" not in r.out():
        P.append("Ctrl-C: no KeyboardInterrupt shown")
    print("  " + r.out()[r.out().rindex("Traceback") if "Traceback" in r.out() else -200:].strip().replace("\r\n", " | "))

    print("6. the REPL")
    s.i2c_dev.temp, s.i2c_dev.rh = 30.0, 60.0
    ans = r.repl("app.read()", r"\((29\.99|30\.0)\d*, (59\.99|60\.0)\d*\)", "app.read()")
    r.repl("print(2 ** 20, 7 // 2, 10 / 4, '%.3f' % (1 / 3))", r"1048576 3 2\.5 0\.333", "arithmetic")
    r.repl("import math; print('%.4f %.4f' % (math.sin(1.0), math.sqrt(2)))", r"0\.841[45] 1\.414[12]", "math")
    r.repl("board.i2c_lines()", r"\(1, 1, \d+, \d+\)", "the I2C lines, released")
    r.repl("board.i2c_speed(2)", r"\r\n250\r\n", "a slower I2C bus (2 kHz)")
    r.repl("app.read()", r"\((29\.99|30\.0)\d*, (59\.99|60\.0)\d*\)", "a reading at 2 kHz")
    r.repl("board.i2c_speed(25)", r"\r\n20\r\n", "the default I2C speed again")
    r.repl("[x * x for x in range(6)]", r"\[0, 1, 4, 9, 16, 25\]", "list comprehension")
    r.repl("help()", r"app\.run\(\).*app\.esp.*board\.lcd_text", "help")
    r.repl("app.esp('SHT 99 0 12.34 56.78')", r"", "app.esp")
    if esp_lines(s)[-1] != "SHT 99 0 12.34 56.78":
        P.append("app.esp: UART1 %r" % esp_lines(s)[-1])
    r.repl("board.lcd_fill(0, 64, 160, 16, 0); board.lcd_text(0, 64, 'Hello RV32IMF', 1, 0xffff, 0)", r"\d+", "LCD text")
    if r.lcd()[2] != "Hello RV32IMF":
        P.append("LCD after board.lcd_text: %r" % (r.lcd()[2],))
    r.repl("import gc; gc.collect(); gc.mem_free() > 900000", r"True", "gc")
    # a function typed at the prompt: the REPL indents by itself; Backspace (removes the indent) + Enter ends it
    r.repl("def f(n):\rreturn 1 if n < 2 else n * f(n - 1)\r\x08", r"\.\.\.", "a function at the prompt")
    r.repl("f(12)", r"479001600", "calling it")

    print("7. Ctrl-D: soft reset")
    k = r.out().count("SHT40 every 10 s")
    since = len(r.out())
    r.type("\x04")
    r.until(lambda: r.out().count("SHT40 every 10 s") > k, "the application after Ctrl-D", 30)
    if "soft reset" not in r.out():
        P.append("Ctrl-D: no 'soft reset'")
    check_reading(r, 1, 30.0, 60.0, "after the soft reset", since)
    if esp_lines(s).count("HELLO SHT40") != 2:
        P.append("UART1: HELLO SHT40 %d times after Ctrl-D, expected 2" % esp_lines(s).count("HELLO SHT40"))
    print("  MicroPython: %d instructions, %.1f s of board time; UART bytes lost %d" % (s.cycle, s.mtime / 1e6, s.rx_dropped))

    print("8. boot errors")
    tmp = tempfile.mkdtemp()
    img = open(flash, "rb").read()
    open(os.path.join(tmp, "flash_noimg.bin"), "wb").write(img[:0x100000])
    bad = bytearray(img)
    bad[0x100000 + 16 + 5000] ^= 0x40
    open(os.path.join(tmp, "flash_bad.bin"), "wb").write(bytes(bad))

    class StuckSim(mpysim.MpySim):            # SDRAM address bit 20 (byte address) stuck at 0
        def load32(self, a):
            if mpysim.SDRAM_BASE <= a < mpysim.SDRAM_BASE + mpysim.SDRAM_SIZE:
                a &= ~(1 << 20)
            return super().load32(a)

        def store(self, a, v, size):
            if mpysim.SDRAM_BASE <= a < mpysim.SDRAM_BASE + mpysim.SDRAM_SIZE:
                a &= ~(1 << 20)
            return super().store(a, v, size)

    for name, fl, cls, want in [("no image", "flash_noimg.bin", mpysim.MpySim, "no MicroPython image in the flash"),
                                ("corrupted image", "flash_bad.bin", mpysim.MpySim, "image checksum"),
                                ("SDRAM address bit 20 stuck", None, StuckSim, "boot: address test at 0x80")]:
        path = flash if fl is None else os.path.join(tmp, fl)
        e = Run(rom, open(path, "rb").read(), cls)
        e.until(lambda: "boot: " in e.out() and e.out().endswith("\r\n"), "the boot error (%s)" % name, 30)
        blinks = []
        e.until(lambda: (blinks.append(e.s.led) or len(set(blinks[-50:])) > 1), "the LED blinking", 2)
        line = e.out()[e.out().index("boot: "):].strip()
        print("  %-28s %s" % (name + ":", line))
        if want not in line or "MicroPython 1.24" in e.out():
            P.append("%s: %r" % (name, e.out()[-300:]))
    print("(%.0f s of simulation)" % (time.time() - t_start))
    for p in P:
        print("FAIL: " + p)
    print("PASS" if not P else "FAIL")
    sys.exit(0 if not P else 1)


if __name__ == "__main__":
    main()
