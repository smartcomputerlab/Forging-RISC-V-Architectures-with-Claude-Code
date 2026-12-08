#!/usr/bin/env python3
"""The whole MicroPython system on the instruction-level simulator (tools/mpysim.py), from the boot ROM on, with the
SHT40 and MAX44009 models on the I2C bus and the HDMI video model, checking what the terminal and the screen show
(the screen read back from the framebuffer: the characters recognised from the font):

  1. boot: the ROM's SDRAM test and image check, MicroPython's banner, the application starting by itself; the
     screen: the palette, the cards' titles and units, the picture on
  2. readings #1 and #2, 2 s apart, with the models' values (terminal and screen: the three values, the status line,
     the charts: one column per reading, the newest the highest when the value rose)
  3. new values (a negative temperature, humidity above 100 % shown as 100.00, a bright light in whole lux)
  4. the SHT40 unplugged: "--" and the reason on the terminal, " --.--" in grey and "no SHT40" in red on the screen,
     a gap in the charts, the light still read; plugged in again: back. The same for the MAX44009 ("no light")
  5. the screen is never seen half drawn (every reading drawn in the copy, then shown at once)
  6. Ctrl-C: KeyboardInterrupt, the >>> prompt; the REPL: app.read(), app.read_lux() and the MAX44009's torn read,
     I2C speed, drawing on the screen with board.hdmi_text, help(), gc
  7. Ctrl-D: soft reset, the application starts again
  8. boot errors: no image in the flash, a corrupted image, an SDRAM with a broken address line (bit 20 stuck)

    python3 tools/mpy_check.py boot/boot.hex flash.bin     (flash.bin: tools/mkimage.py --combine ...;
                                                             SCREEN_PNG=screen.png: the screen at the end of step 3)
"""
import os
import re
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import mpysim       # noqa: E402
import videomodel   # noqa: E402
import sht40model   # noqa: E402

DEGREE = [0x00, 0x00, 0x30, 0x48, 0x48, 0x30] + [0] * 10
P = []


class Run:
    def __init__(self, rom, flash, sim_class=mpysim.MpySim):
        words = [int(l, 16) for l in open(rom) if l.strip()]
        self.s = sim_class(words, flash)
        videomodel.read_char([[0] * 8 for _ in range(16)], 0, 0, 1)    # (loads the font)
        videomodel.lcdmodel.FONT["\x7f"] = DEGREE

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
            if getattr(self, "watch", None):
                self.watch.look()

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

    def screen(self):
        """the three values, the status line, the three ranges (as text) and the colour numbers"""
        f = self.s.video.frame()
        t = videomodel.read_text
        vals = tuple(t(f, x + 2, VALUE_Y, 2, 6) for x in CARD_X)
        rng = tuple(t(f, x + 2, RANGE_Y, 1, 12) for x in CARD_X)
        return vals, t(f, 8, STATUS_Y, 1, 38), rng, f

    def charts(self):
        """per card, the heights of the N columns of its chart (0: empty)"""
        f = self.s.video.frame()
        out = []
        for x in CARD_X:
            hs = []
            for i in range(N):
                col = [f[CHART_Y + j][x + 2 + i] for j in range(CHART_H)]
                hs.append(sum(1 for c in col if c != DIM))
            out.append(hs)
        return out


# the screen's layout (micropython/app.py)
CARD_X = (4, 110, 216)
VALUE_Y, CHART_Y, CHART_H, RANGE_Y, STATUS_Y, N, DIM = 44, 98, 36, 138, 162, 96, 8
COLOURS = (2, 3, 4)            # orange, cyan, yellow: the values' colours
GREY, RED, GREEN = 6, 7, 10


def exact(temp, rh):
    rt, rr = sht40model.raw_temp(temp), sht40model.raw_rh(rh)
    return -45 + 175 * rt / 65535, min(max(-6 + 125 * rr / 65535, 0.0), 100.0)


def settle(r):
    """the line is printed before the screen is redrawn: wait until the screen has been written and then stayed
    unchanged for 50 ms"""
    w0 = r.s.video.writes
    r.until(lambda: r.s.video.writes != w0, "the screen's redraw", 5)
    while True:
        w, t = r.s.video.writes, r.s.mtime
        r.until(lambda: r.s.mtime >= t + 50000, "time", 5)
        if r.s.video.writes == w:
            return


def value_text(k, v):
    if k == 2 and v >= 999.995:
        return "%d" % int(v + 0.5)
    return "%.2f" % v


def check_reading(r, n, temp, rh, what, since=0):
    """reading #n in the terminal output after position `since`: T and RH from the SHT40 model, the light from the
    MAX44009 model; the screen the same"""
    pat = re.compile(r"#%d  (\d+):(\d\d):(\d\d)  T = (-?\d+\.\d\d) C  RH = (\d+\.\d\d) %%  L = (\d+\.\d\d) lx\r\n" % n)
    r.until(lambda: pat.search(r.out(), since) is not None, "reading #%d (%s)" % (n, what), 30)
    m = pat.search(r.out(), since)
    t, h, lx = float(m.group(4)), float(m.group(5)), float(m.group(6))
    et, eh = exact(temp, rh)
    elx = r.s.light.value()
    if abs(t - et) > 0.011 or abs(h - eh) > 0.011 or abs(lx - elx) > 0.011:
        P.append("reading #%d (%s): T %s RH %s L %s, the models give %.4f %.4f %.4f" % (n, what, t, h, lx, et, eh, elx))
    settle(r)
    vals, st, rng, f = r.screen()
    want = (m.group(4), m.group(5), value_text(2, lx))
    secs = int(m.group(1)) * 3600 + int(m.group(2)) * 60 + int(m.group(3))
    left = "#%d  %d:%02d:%02d" % (n, secs // 3600, secs // 60 % 60, secs % 60)
    if vals != want or not st.startswith(left) or not st.endswith("sensors ok"):
        P.append("screen #%d (%s): %r %r, terminal %s" % (n, what, vals, st, want))
    colours = [f[VALUE_Y + 8][CARD_X[k] + 2 + j] for k in range(3) for j in range(96)]
    for k in range(3):
        cs = {f[VALUE_Y + y][CARD_X[k] + 2 + x] for y in range(32) for x in range(96)} - {9}
        if cs != {COLOURS[k]}:
            P.append("screen #%d: value %d in colours %s, expected %d" % (n, k, cs, COLOURS[k]))
    sc = {f[STATUS_Y + y][8 + x] for y in range(16) for x in range(304)} - {0}
    if sc != {GREEN}:
        P.append("screen #%d: status in colours %s" % (n, sc))
    print("  #%d at %s:%s:%s  T = %s  RH = %s  L = %s   screen: %s | %r | ranges %s"
          % (n, m.group(1), m.group(2), m.group(3), t, h, lx, " ".join(vals), st, " ".join(rng)))
    return secs


def unplugged(r, n, which, pat, want_vals, want_status):
    """reading #n with a sensor missing: the terminal line, the screen (grey dashes, the reason in red), the LED"""
    r.until(lambda: pat.search(r.out()) is not None, "reading #%d without the %s" % (n, which), 30)
    print("  " + pat.search(r.out()).group(0).strip())
    settle(r)
    vals, st, rng, f = r.screen()
    sc = {f[STATUS_Y + y][8 + x] for y in range(16) for x in range(304)} - {0}
    grey = [{f[VALUE_Y + y][CARD_X[k] + 2 + x] for y in range(32) for x in range(96)} - {9} for k in range(3)]
    ok = all(vals[k] == want_vals[k] for k in range(3) if want_vals[k] is not None)
    ok = ok and all(grey[k] == {GREY} for k in range(3) if want_vals[k] == "--.--")
    if not ok or not st.endswith(want_status) or sc != {RED} or r.s.led != 1:
        P.append("%s unplugged: screen %r %r, colours %s / %s, LED %d" % (which, vals, st, grey, sc, r.s.led))
    print("  screen: %s | %r (red), LED red" % (" ".join(vals), st))
    return vals


class Watch:
    """every state of the screen that stays (no framebuffer write between two looks): its values and the reading
    number in its status line must be those of one reading of the terminal"""
    def __init__(self, r):
        self.r, self.last, self.seen, self.states = r, -1, -1, 0
        self.bad = []

    def look(self):
        w = self.r.s.video.writes
        if w == self.last and w != self.seen and self.r.s.video.on:
            self.seen = w
            vals, st, _, _ = self.r.screen()
            m = re.match(r"#(\d+) ", st)
            if m:
                n = int(m.group(1))
                lines = re.findall(r"#%d  \d+:\d\d:\d\d  T = (\S+) C  RH = (\S+) %%  L = (\S+) lx" % n, self.r.out())
                if lines:
                    t, h, lx = lines[-1]
                    want = (t if t != "--" else "--.--", h if h != "--" else "--.--",
                            value_text(2, float(lx)) if lx != "--" else "--.--")
                    self.states += 1
                    if vals != want:
                        self.bad.append((st, vals, want))
        self.last = w


def main():
    rom, flash = sys.argv[1], sys.argv[2]
    t_start = time.time()
    r = Run(rom, open(flash, "rb").read())
    s = r.s
    watch = Watch(r)
    r.watch = watch

    print("1. boot")
    r.until(lambda: "SHT40 + MAX44009 every 2 s" in r.out(), "the application", 60)
    for want in ("boot ROM: SDRAM ok", "checksum ok; starting MicroPython", "MicroPython 1.24.1 on the iCESugar-Pro",
                 "heap 1024 KiB"):
        if want not in r.out():
            P.append("boot: %r missing" % want)
    print("  " + r.out().strip().replace("\r\n", "\n  ").replace("\n\n", "\n"))
    if not s.flash.awake or s.flash.log[:2] != [0xAB, 0x03]:
        P.append("flash: commands %s, expected 0xAB then 0x03" % s.flash.log[:3])
    f = s.video.frame()
    t = videomodel.read_text
    titles = (t(f, 8, 1, 1, 11), t(f, 10, 28, 1, 11), t(f, 116, 28, 1, 8), t(f, 222, 28, 1, 5),
              t(f, 102 - 16, 80, 1, 2), t(f, 208 - 32, 80, 1, 4), t(f, 314 - 24, 80, 1, 3))
    if titles != ("Environment", "Temperature", "Humidity", "Light", "\x7fC", "% RH", "lux") or not s.video.on:
        P.append("screen at start: %r, picture on %s" % (titles, s.video.on))
    if s.video.palette[2] != 0xFF9A3A or s.video.palette[3] != 0x4AD8FF:
        P.append("palette: %s" % ["%06x" % c for c in s.video.palette])
    print("  screen: %s; picture on" % " | ".join(titles))

    print("2. readings every 2 s")
    s1 = check_reading(r, 1, 23.45, 41.27, "start")
    s.sht.temp = 24.45
    s2 = check_reading(r, 2, 24.45, 41.27, "2 s later, 1 degree warmer")
    if s2 - s1 != 2:
        P.append("readings %d s apart, expected 2" % (s2 - s1))
    c = r.charts()
    if (not 0 < c[0][-2] < c[0][-1] or c[0][-1] < CHART_H - 1 or c[1][-2] != c[1][-1] or c[1][-1] == 0
            or any(c[k][:-2] != [0] * (N - 2) for k in range(3))):
        P.append("charts after 2 readings: %s" % [x[-3:] for x in c])
    print("  charts: the last columns %s (temperature: the lowest and the highest of its range)"
          % [x[-2:] for x in c])

    print("3. new values")
    s.sht.temp, s.sht.rh = -5.5, 101.0
    s.light.lux = 54321.0
    check_reading(r, 3, -5.5, 101.0, "negative T, RH above 100, a bright light")
    if os.environ.get("SCREEN_PNG"):
        videomodel.save_png(s.video.rgb(), os.environ["SCREEN_PNG"])
        print("  (the screen: %s)" % os.environ["SCREEN_PNG"])
    s.sht.temp, s.sht.rh, s.light.lux = 22.8, 47.3, 412.0
    check_reading(r, 4, 22.8, 47.3, "room values")

    print("4. sensor unplugged, then back")
    s.sht.present = False
    pat = re.compile(r"#5  \d+:\d\d:\d\d  T = -- C  RH = -- %  L = (\d+\.\d\d) lx  \(SHT40: ([^)]*)\)\r\n")
    unplugged(r, 5, "SHT40", pat, ("--.--", "--.--", value_text(2, s.light.value())), "no SHT40")
    c = r.charts()
    if c[0][-1] != 0 or c[1][-1] != 0 or c[2][-1] == 0:
        P.append("charts without the SHT40: %s" % [x[-3:] for x in c])
    s.sht.present = True
    s.sht.temp, s.sht.rh = 21.0, 55.5
    check_reading(r, 6, 21.0, 55.5, "SHT40 plugged in again")
    s.light.present = False
    pat = re.compile(r"#7  \d+:\d\d:\d\d  T = 21\.00 C  RH = 55\.50 %  L = -- lx  \(MAX44009: ([^)]*)\)\r\n")
    unplugged(r, 7, "MAX44009", pat, ("21.00", "55.50", "--.--"), "no light")
    s.light.present = True
    s.light.lux = 777.0
    check_reading(r, 8, 21.0, 55.5, "MAX44009 plugged in again")
    c = r.charts()
    print("  charts (the last 8 columns): T %s, RH %s, light %s" % (c[0][-8:], c[1][-8:], c[2][-8:]))
    if [h == 0 for h in c[0][-8:]] != [False] * 4 + [True] + [False] * 3 or c[2][-2] != 0:
        P.append("charts with the gaps: %s" % [x[-8:] for x in c])

    print("5. the screen, seen at every moment")
    if watch.bad or watch.states < 8:
        P.append("the screen half drawn: %s (%d states seen)" % (watch.bad[:3], watch.states))
    print("  %d states of the screen seen, each one reading's values (%d mixed)" % (watch.states, len(watch.bad)))
    r.watch = None

    print("6. Ctrl-C and the REPL")
    n = r.out().count(">>> ")
    r.type("\x03")
    r.until(lambda: r.out().count(">>> ") > n, "the prompt after Ctrl-C", 15)
    if "KeyboardInterrupt" not in r.out():
        P.append("Ctrl-C: no KeyboardInterrupt shown")
    s.sht.temp, s.sht.rh = 30.0, 60.0
    r.repl("app.read()", r"\((29\.99|30\.0)\d*, (59\.99|60\.0)\d*\)", "app.read()")
    r.repl("print(2 ** 20, 7 // 2, 10 / 4, '%.3f' % (1 / 3))", r"1048576 3 2\.5 0\.333", "arithmetic")
    r.repl("board.i2c_lines()", r"\(1, 1, \d+, \d+\)", "the I2C lines, released")
    r.repl("board.i2c_speed(2)", r"\r\n250\r\n", "a slower I2C bus (2 kHz)")
    r.repl("app.read()", r"\((29\.99|30\.0)\d*, (59\.99|60\.0)\d*\)", "a reading at 2 kHz")
    r.repl("board.i2c_speed(25)", r"\r\n20\r\n", "the default I2C speed again")
    r.repl("help()", r"app\.run\(period=2\).*app\.read_lux.*board\.hdmi_text.*board\.i2c_rd", "help")
    s.light.lux = 777.0
    s.light.latch()
    r.repl("app.read_lux()", r"\r\n%s\d*\r\n" % re.escape(("%.2f" % s.light.value())[:-1]), "app.read_lux()")
    s.light.lux = 321.0
    s.light.latch()
    s.light.flip = (9876.0, 321.0)
    both = {"%.2f" % s.light.value(321.0), "%.2f" % s.light.value(9876.0)}
    ans = r.repl("['%.2f' % app.read_lux() for _ in range(8)]", r"\[", "eight readings of the MAX44009")
    got = set(re.findall(r"'(\d+\.\d\d)'", ans))
    if not got or not got <= both or len(got) != 2:
        P.append("MAX44009 with a new measurement at every STOP: the app read %s, expected only %s" % (got, both))
    ans = r.repl("hi = board.i2c_rd(0x4a, b'\\x03', 1); lo = board.i2c_rd(0x4a, b'\\x04', 1); "
                 "'%.2f' % ((1 << (hi[0] >> 4)) * (((hi[0] & 15) << 4) | (lo[0] & 15)) * 0.045)", r"'", "a torn read")
    torn = re.findall(r"'(\d+\.\d\d)'", ans)
    if not torn or torn[0] in both:
        P.append("the torn-read trap did not show: a read with a STOP in between gave %s" % torn)
    print("  (repeated START: only %s; with a STOP in between: %s, neither: the trap works)" % (sorted(got), torn))
    s.light.flip = None
    s.light.lux = 321.0
    r.repl("board.hdmi_fill(0, 162, 320, 16, 0); board.hdmi_text(8, 162, 'Hello RV32IMF', 1, 1, 0)", r"\d+",
           "text on the screen")
    if videomodel.read_text(s.video.frame(), 8, 162, 1, 13) != "Hello RV32IMF":
        P.append("screen after board.hdmi_text: %r" % videomodel.read_text(s.video.frame(), 8, 162, 1, 13))
    r.repl("board.hdmi_info()[:4]", r"\(320, 180, 1280, 720\)", "hdmi_info")
    r.repl("import gc; gc.collect(); gc.mem_free() > 900000", r"True", "gc")
    r.repl("def f(n):\rreturn 1 if n < 2 else n * f(n - 1)\r\x08", r"\.\.\.", "a function at the prompt")
    r.repl("f(12)", r"479001600", "calling it")

    print("7. Ctrl-D: soft reset")
    k = r.out().count("SHT40 + MAX44009 every 2 s")
    since = len(r.out())
    r.type("\x04")
    r.until(lambda: r.out().count("SHT40 + MAX44009 every 2 s") > k, "the application after Ctrl-D", 30)
    if "soft reset" not in r.out():
        P.append("Ctrl-D: no 'soft reset'")
    check_reading(r, 1, 30.0, 60.0, "after the soft reset", since)
    c = r.charts()
    if any(x[:-1] != [0] * (N - 1) or x[-1] == 0 for x in c):
        P.append("charts after the soft reset: not one reading only: %s" % [x[-3:] for x in c])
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
