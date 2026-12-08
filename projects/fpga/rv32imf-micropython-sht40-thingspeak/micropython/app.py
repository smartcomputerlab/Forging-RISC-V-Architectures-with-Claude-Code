# The SHT40 ThingSpeak station in MicroPython, on the RV32IMF core of the iCESugar-Pro.
# Every 10 s: T and RH from the SHT40 (I2C, P5) on the PMOD-LCD 0.96 inch (P3), on the terminal, and as one text
# line on UART1 (P2 column 1, 115200 baud) to the ESP32-C3, which sends it over WiFi to the ThingSpeak channel
# (esp32c3_micropython/main.py: field 1 temperature, field 2 humidity). The lines (as in the MQTT project):
#     HELLO SHT40                    at start
#     SHT 7 60 23.45 41.27           reading number, seconds since start, T (C), RH (%)
#     SHT 9 80 ERR no sensor         a failed reading (or ERR CRC error)
# Started at boot; Ctrl-C stops it (then the REPL: app.run() starts it again, app.read() makes one reading,
# app.esp("text") sends a line to the ESP32-C3).
import board

ADDRS = (0x44, 0x45, 0x46)      # SHT40-AD1B, -BD1B, -CD1B
ORANGE, CYAN, GREY, WHITE, RED, BLACK, NAVY, YELLOW = 0xFD20, 0x07FF, 0x8410, 0xFFFF, 0xF800, 0x0000, 0x0010, 0xFFE0
addr = None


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


def screen():
    board.lcd_fill(0, 0, 160, 80, BLACK)
    board.lcd_text(96, 0, "\x7fC", 2, ORANGE, BLACK)
    board.lcd_text(128, 8, "temp", 1, GREY, BLACK)
    board.lcd_text(112, 32, "%", 2, CYAN, BLACK)
    board.lcd_text(128, 40, " RH", 1, GREY, BLACK)


def show(n, secs, t, rh, err=None):
    if err is None:
        board.lcd_text(0, 0, "%6.2f" % t, 2, ORANGE, BLACK)
        board.lcd_text(0, 32, "%6.2f" % rh, 2, CYAN, BLACK)
    else:
        board.lcd_text(0, 0, " --.--", 2, GREY, BLACK)
        board.lcd_text(0, 32, " --.--", 2, GREY, BLACK)
    left = "#%d %d:%02d:%02d" % (n, secs // 3600, secs // 60 % 60, secs % 60)
    right = "cloud" if err is None else err[:20 - len(left) - 1]
    line = left + " " * (20 - len(left) - len(right)) + right
    board.lcd_text(0, 64, line[:20], 1, WHITE if err is None else RED, BLACK)


def run(period=10, lcd=True):
    """measure every period seconds until Ctrl-C"""
    if lcd:
        board.lcd_init(3)                               # placement 4 (P3 right, signal row on row B)
        screen()
    print("SHT40 every %d s on the LCD, here and to the ESP32-C3 (ThingSpeak); Ctrl-C for the REPL" % period)
    esp("HELLO SHT40")
    t0 = board.ticks_ms()
    n = 0
    while True:
        n += 1
        secs = ((board.ticks_ms() - t0) & 0x3FFFFFFF) // 1000
        try:
            t, rh = read()
            board.led(2)
            esp("SHT %d %d %.2f %.2f" % (n, secs, t, rh))
            print("#%d  %d:%02d:%02d  T = %.2f C  RH = %.2f %%" % (n, secs // 3600, secs // 60 % 60, secs % 60, t, rh))
            if lcd:
                show(n, secs, t, rh)
        except (OSError, ValueError) as e:
            board.led(1)
            err = "no sensor" if isinstance(e, OSError) else "CRC error"
            esp("SHT %d %d ERR %s" % (n, secs, err))
            print("#%d  sensor error: %s" % (n, e))
            if lcd:
                show(n, secs, 0, 0, err)
        board.sleep_ms(period * 1000)
