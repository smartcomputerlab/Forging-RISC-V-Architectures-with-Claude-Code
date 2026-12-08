# SHT40 + MAX44009 on an HDMI screen, in MicroPython, on the RV32IMF core of the iCESugar-Pro.
#
# Every 2 s (app.run(period)): the temperature and the humidity from the SHT40 and the ambient light from the MAX44009
# (GY-49 module), both on the same I2C bus (P5), shown on an HDMI monitor (the board's HDMI socket, 1280 x 720 at
# 60 Hz) and on the terminal. The screen is a 320 x 180 framebuffer of 16 colours, each pixel 4 x 4 (board.hdmi_*):
# a card for each value (the value, its unit, a chart of the last 96 readings and their range), and a status line.
# Each reading is drawn in the board's copy of the framebuffer and shown at once in the vertical blank.
#
# Started at boot; Ctrl-C stops it (then the REPL: app.run() starts it again, app.read() reads the SHT40,
# app.read_lux() the MAX44009).
import board

ADDRS = (0x44, 0x45, 0x46)      # SHT40-AD1B, -BD1B, -CD1B
LUX_ADDRS = (0x4A, 0x4B)        # MAX44009: A0 to GND, A0 to 3V3
addr = None
lux_addr = None

# the palette: colour numbers and what they are (0xRRGGBB)
BACK, WHITE, ORANGE, CYAN, YELLOW, PANEL, GREY, RED, DIM, CARD, GREEN = range(11)
PALETTE = (0x0A1020, 0xFFFFFF, 0xFF9A3A, 0x4AD8FF, 0xFFD84A, 0x1C2C50, 0x8890A8, 0xFF4A4A, 0x101A33, 0x16203C,
           0x5AE06A)
W, H = 320, 180                 # the framebuffer; the screen is 4 times larger
N = 96                          # readings in a chart (one pixel column each)

# the three cards: x, title, unit, colour, the smallest range a chart shows, the value's text
CARDS = ((4, "Temperature", "\x7fC", ORANGE, 1.0), (110, "Humidity", "% RH", CYAN, 2.0),
         (216, "Light", "lux", YELLOW, 10.0))
CARD_Y, CARD_H = 22, 134
VALUE_Y, UNIT_Y, CHART_Y, CHART_H, RANGE_Y, STATUS_Y = 44, 80, 98, 36, 138, 162


def crc8(b0, b1):
    """CRC-8 of the SHT4x: polynomial 0x31, initial value 0xFF"""
    c = 0xFF
    for d in (b0, b1):
        c ^= d
        for _ in range(8):
            c = ((c << 1) ^ 0x31) & 0xFF if c & 0x80 else (c << 1) & 0xFF
    return c


def find():
    """the SHT40's address (0x44, 0x45 or 0x46), or None"""
    global addr
    for a in ADDRS:
        if board.i2c_write(a, b""):
            addr = a
            return a
    addr = None
    return None


def read():
    """one measurement: (T in degrees C, RH in %); OSError if the sensor does not answer, ValueError on a bad CRC"""
    if addr is None and find() is None:
        raise OSError("no SHT40 on P5 (3V3 col 1, GND col 2, SCL col 3, SDA col 4)")
    if not board.i2c_write(addr, b"\xfd"):              # measure, high repeatability: 8.3 ms
        find()
        raise OSError("SHT40 did not answer")
    board.sleep_ms(10)
    for _ in range(5):
        d = board.i2c_read(addr, 6)                     # T MSB, LSB, CRC, RH MSB, LSB, CRC
        if d is not None:
            break
        board.sleep_ms(5)                               # still measuring
    else:
        raise OSError("SHT40: no data")
    if crc8(d[0], d[1]) != d[2] or crc8(d[3], d[4]) != d[5]:
        raise ValueError("SHT40: CRC error")
    t = -45 + 175 * ((d[0] << 8) | d[1]) / 65535
    rh = -6 + 125 * ((d[3] << 8) | d[4]) / 65535
    return t, min(max(rh, 0.0), 100.0)


def find_lux():
    """the MAX44009's address (0x4A or 0x4B), or None"""
    global lux_addr
    for a in LUX_ADDRS:
        if board.i2c_write(a, b""):
            lux_addr = a
            return a
    lux_addr = None
    return None


def read_lux():
    """the ambient light in lux from the MAX44009; OSError if it does not answer, ValueError if over its range.
    The chip measures by itself every 800 ms (automatic range). Its lux value is split over two registers: 0x03
    (exponent, high half of the mantissa) and 0x04 (low half). They are read as the datasheet asks, with a repeated
    START and no STOP in between, so that a new measurement cannot land between the two bytes."""
    if lux_addr is None and find_lux() is None:
        raise OSError("no MAX44009 (GY-49) on P5")
    hi = board.i2c_rd(lux_addr, b"\x03", 1, False)        # no STOP: the bus stays with the chip
    lo = board.i2c_rd(lux_addr, b"\x04", 1) if hi is not None else None
    if hi is None or lo is None:
        find_lux()
        raise OSError("MAX44009 did not answer")
    e = hi[0] >> 4
    if e == 15:
        raise ValueError("MAX44009: over its range")
    m = ((hi[0] & 0x0F) << 4) | (lo[0] & 0x0F)
    return (1 << e) * m * 0.045                          # lux = 2^exponent * mantissa * 0.045


# ---------------------------------------------------------------------------------------------- the screen

def value_text(k, v):
    """the value as the card shows it: 6 characters"""
    if v is None:
        return " --.--"
    if k == 2 and v >= 999.995:
        return "%6d" % int(v + 0.5)                      # a bright light: whole lux (up to 188000)
    return "%6.2f" % v


def short(v):
    """a chart's limit, short"""
    a = abs(v)
    return "%.0f" % v if a >= 100 else "%.1f" % v


def screen():
    """the parts that do not change"""
    board.hdmi_init()
    for k, rgb in enumerate(PALETTE):
        board.hdmi_palette(k, rgb)
    board.hdmi_hold(True)
    board.hdmi_fill(0, 0, W, H, BACK)
    board.hdmi_fill(0, 0, W, 18, PANEL)
    board.hdmi_text(8, 1, "Environment", 1, WHITE, PANEL)
    board.hdmi_text(W - 8 - 8 * 16, 1, "SHT40 + MAX44009", 1, GREY, PANEL)
    for x, title, unit, colour, _ in CARDS:
        board.hdmi_fill(x, CARD_Y, 100, CARD_H, CARD)
        board.hdmi_fill(x, CARD_Y, 100, 2, colour)                  # a line in the card's colour on top
        board.hdmi_text(x + 6, CARD_Y + 6, title, 1, GREY, CARD)
        board.hdmi_text(x + 98 - 8 * len(unit), UNIT_Y, unit, 1, colour, CARD)
    board.hdmi_fill(0, H - 2, W, 2, PANEL)
    board.hdmi_hold(False)


def chart(k, values):
    """the last N readings of value k as columns (None: a gap), scaled to their range; and the range as text"""
    x0, _, _, colour, span = CARDS[k]
    x0 += 2
    board.hdmi_fill(x0, CHART_Y, N, CHART_H, DIM)
    vs = [v for v in values if v is not None]
    if not vs:
        board.hdmi_text(x0, RANGE_Y, " " * 12, 1, GREY, CARD)
        return
    lo, hi = min(vs), max(vs)
    if hi - lo < span:                                  # a steady value: a range of at least `span`, centred
        mid = (hi + lo) / 2
        lo, hi = mid - span / 2, mid + span / 2
    first = N - len(values)                             # the newest reading on the right
    for i, v in enumerate(values):
        if v is not None:
            h = 1 + int((v - lo) * (CHART_H - 1) / (hi - lo))
            board.hdmi_fill(x0 + first + i, CHART_Y + CHART_H - h, 1, h, colour)
    text = "%s..%s" % (short(min(vs)), short(max(vs)))
    board.hdmi_text(x0, RANGE_Y, ("%-12s" % text)[:12], 1, GREY, CARD)


def status(text, colour):
    board.hdmi_text(8, STATUS_Y, ("%-38s" % text)[:38], 1, colour, BACK)


def show(n, secs, values, history, err):
    """one reading on the screen: values (T, RH, lux; None for a sensor that failed), the histories, the status"""
    board.hdmi_hold(True)                               # drawn in the copy, then shown at once in the vertical blank
    for k, (x, _, _, colour, _) in enumerate(CARDS):
        v = values[k]
        board.hdmi_text(x + 2, VALUE_Y, value_text(k, v), 2, GREY if v is None else colour, CARD)
        chart(k, history[k])
    left = "#%d  %d:%02d:%02d" % (n, secs // 3600, secs // 60 % 60, secs % 60)
    right = "sensors ok" if err is None else err
    status(left + " " * max(1, 38 - len(left) - len(right)) + right, GREEN if err is None else RED)
    board.hdmi_vsync()
    board.hdmi_hold(False)


def run(period=2):
    """measure every period seconds until Ctrl-C"""
    screen()
    status("starting", GREY)
    print("SHT40 + MAX44009 every %d s on the HDMI screen (1280 x 720) and here; Ctrl-C for the REPL" % period)
    history = ([], [], [])
    t0 = board.ticks_ms()
    n = 0
    while True:
        n += 1
        secs = ((board.ticks_ms() - t0) & 0x3FFFFFFF) // 1000
        notes, errs = [], []
        try:
            t, rh = read()
        except (OSError, ValueError) as e:
            t = rh = None
            notes.append("SHT40: %s" % e)
            errs.append("no SHT40" if isinstance(e, OSError) else "SHT40 CRC error")
        try:
            lux = read_lux()
        except (OSError, ValueError) as e:
            lux = None
            notes.append("MAX44009: %s" % e)
            errs.append("no light" if isinstance(e, OSError) else "light over")
        board.led(2 if not errs else 1)
        values = (t, rh, lux)
        for k in range(3):
            history[k].append(values[k])
            if len(history[k]) > N:
                history[k].pop(0)
        print("#%d  %d:%02d:%02d  T = %s C  RH = %s %%  L = %s lx%s"
              % (n, secs // 3600, secs // 60 % 60, secs % 60, "--" if t is None else "%.2f" % t,
                 "--" if rh is None else "%.2f" % rh, "--" if lux is None else "%.2f" % lux,
                 ("  (" + "; ".join(notes) + ")") if notes else ""))
        show(n, secs, values, history, ", ".join(errs) if errs else None)
        wait = period * 1000 * n - ((board.ticks_ms() - t0) & 0x3FFFFFFF)   # the next reading on time (no drift)
        board.sleep_ms(wait if wait > 0 else 0)
