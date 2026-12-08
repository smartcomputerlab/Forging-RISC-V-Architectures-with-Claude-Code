# The NTP clock, in MicroPython, on the RV32IMF core of the iCESugar-Pro.
#
# An ESP32-C3 (esp32c3_micropython/main.py) gets the time from an NTP server over WiFi and sends it on UART1 (P2),
# one line at the start of every second, in local time:
#
#     TIME 2026-12-05 09:31:07 5 CET +60 12     date, time, weekday (0 Monday), zone, UTC offset (min), minutes since
#                                               the ESP32-C3's last NTP answer
#     NOTIME waiting for NTP (WiFi PhoneAP)     before the first answer
#
# This program shows it on an HDMI screen (the board's HDMI socket, 1280 x 720 at 60 Hz): the time large, a bar of the
# seconds, the date with the weekday, the zone, a status line; and on the terminal once a minute. The picture is a
# 320 x 180 framebuffer of 16 colours, each pixel 4 x 4 on the screen (board.hdmi_*). If the lines stop, the clock goes on by itself (the board's 1 MHz timer)
# and the status line says how long the ESP32-C3 has been silent; the next line sets it right again.
#
# Started at boot; Ctrl-C stops it (then the REPL: app.run() starts it again; app.add_seconds(t, s) is the calendar
# step it uses, app.parse(line) its reading of a line).
import board

# the palette: colour numbers 0..15 and what they are (0xRRGGBB)
BACK, WHITE, YELLOW, CYAN, GREEN, ORANGE, PANEL, GREY, RED, DIM = range(10)
PALETTE = (0x0A1020, 0xFFFFFF, 0xFFD84A, 0x4AD8FF, 0x5AE06A, 0xFF9A3A, 0x1C2C50, 0x8890A8, 0xFF4A4A, 0x26324E)
W, H = 320, 180                  # the framebuffer; the screen is 4 times larger
DAYS = ("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun")
SILENT_MS = 2500                  # no line for this long: the ESP32-C3 is silent, the board counts by itself


def esp(text):
    board.esp_send(text + "\n")


def parse(line):
    """("time", (y, mo, d, h, mi, s, wd), zone, offset_min, synced_min), ("wait", text) or None"""
    w = line.split()
    if len(w) == 7 and w[0] == "TIME":
        try:
            y, mo, d = (int(x) for x in w[1].split("-"))
            h, mi, s = (int(x) for x in w[2].split(":"))
            wd, off, age = int(w[3]), int(w[5]), int(w[6])
        except ValueError:
            return None
        if 1 <= mo <= 12 and 1 <= d <= 31 and h < 24 and mi < 60 and s < 61 and 0 <= wd <= 6:
            return ("time", (y, mo, d, h, mi, s, wd), w[4], off, age)
        return None
    if w and w[0] == "NOTIME":
        return ("wait", line[7:].strip())
    return None


def days_in(y, mo):
    if mo == 2:
        return 29 if (y % 4 == 0 and y % 100 != 0) or y % 400 == 0 else 28
    return 30 if mo in (4, 6, 9, 11) else 31


def add_seconds(t, n):
    """(y, mo, d, h, mi, s, wd) n seconds later (n >= 0): the board's own count while the ESP32-C3 is silent"""
    y, mo, d, h, mi, s, wd = t
    s += n
    mi += s // 60
    s %= 60
    h += mi // 60
    mi %= 60
    days = h // 24
    h %= 24
    wd = (wd + days) % 7
    while days:
        d += 1
        days -= 1
        if d > days_in(y, mo):
            d = 1
            mo += 1
            if mo > 12:
                mo = 1
                y += 1
    return (y, mo, d, h, mi, s, wd)


def utc_text(off):
    sign = "+" if off >= 0 else "-"
    return "UTC%s%02d:%02d" % (sign, abs(off) // 60, abs(off) % 60)


drawn = {}                        # what each part of the screen shows now: only the parts that change are drawn


def draw(part, y, text, scale, colour, width):
    """text centred on a line of `width` characters (padded with spaces, so that a shorter text clears the old one)"""
    text = text[:width]
    pad = (width - len(text)) // 2
    text = " " * pad + text + " " * (width - len(text) - pad)
    if drawn.get(part) != (text, colour):
        board.hdmi_text((W - 8 * scale * width) // 2, y, text, scale, colour, BACK)
        drawn[part] = (text, colour)


def seconds_bar(s):
    """60 steps of 4 pixels under the time: lit up to second s"""
    if drawn.get("bar") != s:
        n = 4 * (s + 1)
        board.hdmi_fill(40, 94, n, 4, CYAN)
        board.hdmi_fill(40 + n, 94, 240 - n, 4, DIM)
        drawn["bar"] = s


def screen():
    board.hdmi_init()
    for k, rgb in enumerate(PALETTE):
        board.hdmi_palette(k, rgb)
    board.hdmi_fill(0, 0, W, H, BACK)
    board.hdmi_fill(0, 0, W, 18, PANEL)
    board.hdmi_text(8, 1, "NTP clock", 1, WHITE, PANEL)
    board.hdmi_text(W - 8 - 8 * 21, 1, "iCESugar-Pro RV32IMF", 1, GREY, PANEL)
    board.hdmi_fill(0, H - 2, W, 2, PANEL)
    drawn.clear()


def show(t, zone, off, status, colour):
    """the clock; only what changed is drawn (each second: the time digits and the bar)"""
    y, mo, d, h, mi, s, wd = t
    board.hdmi_hold(True)         # drawn in the board's copy first, then all at once in the vertical blank
    draw("time", 26, "%02d:%02d:%02d" % (h, mi, s), 4, WHITE, 8)
    seconds_bar(s)
    draw("date", 106, "%s %04d-%02d-%02d" % (DAYS[wd], y, mo, d), 2, CYAN, 14)
    draw("zone", 140, "%s %s" % (zone, utc_text(off)), 1, ORANGE, 38)
    status_line(status, colour)
    board.hdmi_vsync()
    board.hdmi_hold(False)


def status_line(text, colour):
    draw("status", 158, text, 1, colour, 38)


def stamp(t):
    y, mo, d, h, mi, s, wd = t
    return "%02d:%02d:%02d %s %04d-%02d-%02d" % (h, mi, s, DAYS[wd], y, mo, d)


def run():
    """the clock, until Ctrl-C"""
    screen()
    draw("time", 26, "--:--:--", 4, GREY, 8)
    status_line("waiting for the ESP32-C3", YELLOW)
    print("NTP clock: the time from the ESP32-C3 (UART1, P2) on the HDMI screen (1280 x 720); Ctrl-C for the REPL")
    esp("HELLO CLOCK")
    board.led(4)
    rx = []
    last = None                         # (t, zone, off, age) of the last TIME line
    last_ms = board.ticks_ms()          # when it came
    shown_s = None                      # the seconds shown while counting alone
    silent = False
    last_min = None
    while True:
        board.usb_read()                                # (Ctrl-C raises KeyboardInterrupt; other keys are ignored)
        c = board.esp_read()
        if c >= 0:
            if c == 10:
                msg = parse("".join(rx))
                rx = []
                if msg and msg[0] == "time":
                    _, t, zone, off, age = msg
                    last, last_ms, shown_s = (t, zone, off, age), board.ticks_ms(), 0
                    if silent:
                        print("%s  the ESP32-C3 again" % stamp(t))
                        silent = False
                    status = "NTP %d min ago" % age if age else "NTP synced"
                    show(t, zone, off, status, GREEN if age < 120 else YELLOW)
                    board.led(2)
                    if t[4] != last_min:
                        last_min = t[4]
                        print("%s  %s (%s)  NTP sync %d min ago" % (stamp(t), zone, utc_text(off), age))
                elif msg and msg[0] == "wait":
                    status_line(msg[1], YELLOW)
                    if last is None:
                        print("ESP32-C3: %s" % msg[1])
            elif c != 13 and len(rx) < 80:
                rx.append(chr(c))
            continue
        # no line: if the ESP32-C3 is silent, count by ourselves (once a second)
        if last is not None:
            gone = (board.ticks_ms() - last_ms) & 0x3FFFFFFF
            if gone >= SILENT_MS:
                n = gone // 1000
                if n != shown_s:
                    shown_s = n
                    t, zone, off, age = last
                    now = add_seconds(t, n)
                    show(now, zone, off, "ESP32 silent %d s" % n, RED)
                    board.led(1)
                    if not silent:
                        silent = True
                        print("%s  no time from the ESP32-C3 for %d s: counting alone" % (stamp(now), n))
