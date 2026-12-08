# The SHT40 + MAX44009 ThingSpeak station in MicroPython, on the RV32IMF core of the iCESugar-Pro.
# Every 10 s: T and RH from the SHT40 and the ambient light from the MAX44009 (GY-49 module), both on the same I2C
# bus (P5), on the PMOD-LCD 0.96 inch (P3), on the terminal, and as one text line on UART1 (P2 column 1, 115200 baud)
# to the ESP32-C3, which sends it over WiFi to the ThingSpeak channel (esp32c3_micropython/main.py: field 1
# temperature, field 2 humidity, field 3 light). The lines:
#     HELLO SHT40 MAX44009           at start
#     ENV 7 60 23.45 41.27 1234.56   reading number, seconds since start, T (C), RH (%), light (lux)
#     ENV 9 80 - - 1234.56           a sensor that failed gives "-" for its values (here the SHT40)
# Started at boot; Ctrl-C stops it (then the REPL: app.run() starts it again, app.read() reads the SHT40,
# app.read_lux() the MAX44009, app.esp("text") sends a line to the ESP32-C3).
import board

ADDRS = (0x44, 0x45, 0x46)      # SHT40-AD1B, -BD1B, -CD1B
LUX_ADDRS = (0x4A, 0x4B)        # MAX44009: A0 to GND, A0 to 3V3
ORANGE, CYAN, GREY, WHITE, RED, BLACK, NAVY, YELLOW = 0xFD20, 0x07FF, 0x8410, 0xFFFF, 0xF800, 0x0000, 0x0010, 0xFFE0
addr = None
lux_addr = None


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


def esp(text):
    """one line to the ESP32-C3 (the line end is added)"""
    board.esp_send(text + "\n")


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


def screen():
    board.lcd_fill(0, 0, 160, 80, BLACK)
    board.lcd_text(96, 0, "\x7fC", 2, ORANGE, BLACK)
    board.lcd_text(128, 8, "temp", 1, GREY, BLACK)
    board.lcd_text(0, 32, "RH", 1, GREY, BLACK)
    board.lcd_text(136, 32, "%", 1, CYAN, BLACK)
    board.lcd_text(0, 48, "light", 1, GREY, BLACK)
    board.lcd_text(136, 48, "lx", 1, YELLOW, BLACK)


def show(n, secs, t, rh, lux, err=None):
    """t, rh, lux: None if that sensor failed; err: the status text, None if both worked"""
    board.lcd_text(0, 0, " --.--" if t is None else "%6.2f" % t, 2, GREY if t is None else ORANGE, BLACK)
    board.lcd_text(48, 32, "    --.--" if rh is None else "%9.2f" % rh, 1, GREY if rh is None else CYAN, BLACK)
    board.lcd_text(48, 48, "    --.--" if lux is None else "%9.2f" % lux, 1, GREY if lux is None else YELLOW, BLACK)
    left = "#%d %d:%02d:%02d" % (n, secs // 3600, secs // 60 % 60, secs % 60)
    right = "cloud" if err is None else err[:20 - len(left) - 1]
    line = left + " " * (20 - len(left) - len(right)) + right
    board.lcd_text(0, 64, line[:20], 1, WHITE if err is None else RED, BLACK)


def run(period=10, lcd=True):
    """measure every period seconds until Ctrl-C"""
    if lcd:
        board.lcd_init(3)                               # placement 4 (P3 right, signal row on row B)
        screen()
    print("SHT40 + MAX44009 every %d s on the LCD, here and to the ESP32-C3 (ThingSpeak); Ctrl-C for the REPL"
          % period)
    esp("HELLO SHT40 MAX44009")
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
            errs.append("no SHT40" if isinstance(e, OSError) else "CRC error")
        try:
            lux = read_lux()
        except (OSError, ValueError) as e:
            lux = None
            notes.append("MAX44009: %s" % e)
            errs.append("no light" if isinstance(e, OSError) else "light over")
        board.led(2 if not errs else 1)
        f = lambda v: "-" if v is None else "%.2f" % v
        esp("ENV %d %d %s %s %s" % (n, secs, f(t), f(rh), f(lux)))
        print("#%d  %d:%02d:%02d  T = %s C  RH = %s %%  L = %s lx%s"
              % (n, secs // 3600, secs // 60 % 60, secs % 60, "--" if t is None else "%.2f" % t,
                 "--" if rh is None else "%.2f" % rh, "--" if lux is None else "%.2f" % lux,
                 ("  (" + "; ".join(notes) + ")") if notes else ""))
        if lcd:
            show(n, secs, t, rh, lux, ", ".join(errs) if errs else None)
        board.sleep_ms(period * 1000)
