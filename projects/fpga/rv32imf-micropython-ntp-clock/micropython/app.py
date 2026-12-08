# The NTP clock, in MicroPython, on the RV32IMF core of the iCESugar-Pro.
#
# An ESP32-C3 (esp32c3_micropython/main.py) gets the time from an NTP server over WiFi and sends it on UART1 (P2),
# one line at the start of every second, in local time:
#
#     TIME 2026-12-05 09:31:07 5 CET +60 12     date, time, weekday (0 Monday), zone, UTC offset (min), minutes since
#                                               the ESP32-C3's last NTP answer
#     NOTIME waiting for NTP (WiFi PhoneAP)     before the first answer
#
# This program shows it on the PMOD-LCD 0.96 inch (P3): the time large, the date with the weekday, the zone, a status
# line; and on the terminal once a minute. If the lines stop, the clock goes on by itself (the board's 1 MHz timer)
# and the status line says how long the ESP32-C3 has been silent; the next line sets it right again.
#
# Started at boot; Ctrl-C stops it (then the REPL: app.run() starts it again; app.add_seconds(t, s) is the calendar
# step it uses, app.parse(line) its reading of a line).
import board

BLACK, WHITE, YELLOW, CYAN, GREEN, ORANGE, NAVY, GREY, RED = 0, 0xFFFF, 0xFFE0, 0x07FF, 0x07E0, 0xFD20, 0x0010, 0x8410, 0xF800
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


def draw(part, x, y, text, scale, colour):
    if drawn.get(part) != (text, colour):
        board.lcd_text(x, y, text, scale, colour, BLACK)
        drawn[part] = (text, colour)


def centred(text):
    text = text[:20]
    pad = (20 - len(text)) // 2
    return " " * pad + text + " " * (20 - len(text) - pad)


def screen():
    board.lcd_fill(0, 0, 160, 80, BLACK)
    drawn.clear()


def show(t, zone, off, status, colour):
    """the clock; only what changed is drawn (each second: the time digits), so a redraw is short"""
    y, mo, d, h, mi, s, wd = t
    draw("zone", 0, 48, centred("%s %s" % (zone, utc_text(off))), 1, ORANGE)
    draw("date", 24, 32, "%s %04d-%02d-%02d" % (DAYS[wd], y, mo, d), 1, CYAN)
    draw("time", 16, 0, "%02d:%02d:%02d" % (h, mi, s), 2, WHITE)
    status_line(status, colour)


def status_line(text, colour):
    draw("status", 0, 64, centred(text), 1, colour)


def stamp(t):
    y, mo, d, h, mi, s, wd = t
    return "%02d:%02d:%02d %s %04d-%02d-%02d" % (h, mi, s, DAYS[wd], y, mo, d)


def run():
    """the clock, until Ctrl-C"""
    board.lcd_init(3)                                   # placement 4 (P3 right, signal row on row B)
    screen()
    draw("time", 16, 0, "--:--:--", 2, GREY)
    status_line("waiting for ESP32", YELLOW)
    print("NTP clock: the time from the ESP32-C3 (UART1, P2) on the LCD; Ctrl-C for the REPL")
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
                    status_line(msg[1][:20] if len(msg[1]) <= 20 else "waiting for NTP", YELLOW)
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
