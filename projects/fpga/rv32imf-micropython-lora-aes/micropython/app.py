# The SHT40 + MAX44009 LoRa station with encrypted packets, in MicroPython, on the RV32IMF core of the iCESugar-Pro.
#
# Every 10 s: T and RH from the SHT40 and the light from the MAX44009 (GY-49), both on the I2C bus (P5), on the
# PMOD-LCD 0.96 inch (P3), on the terminal, and by radio through the SX1278 LoRa modem (SPI, P2) as one binary packet
# of 32 bytes, encrypted with AES-128:
#
#     plain = struct.pack("<i16s3f", n, b"smartcomputerlab", lux, t, rh)      32 bytes, little-endian:
#         i    int32    the packet number (1, 2, 3, ...)
#         16s  16 bytes the station's name, NAME (padded with zero bytes if shorter)
#         3f   3 x float32: luminosity (lux), temperature (degrees C), relative humidity (%); NaN for a sensor that
#              did not answer
#     packet = cryptolib.aes(KEY, 1).encrypt(plain)                          AES-128, ECB: two 16-byte blocks
#
# A receiver with the same KEY gets the values back with
#     n, name, lux, t, rh = struct.unpack("<i16s3f", cryptolib.aes(KEY, 1).decrypt(packet))
# (MicroPython on an ESP32: the same lines; "i16s3f" without "<" gives the same layout there.)
#
# The radio settings are those of the LoRa projects: 433.0 MHz, SF7, 125 kHz, CR 4/5, sync word 0x12, CRC on,
# +17 dBm (lora.py). Started at boot; Ctrl-C stops it (then the REPL: app.run() starts it again, app.read() reads
# the SHT40, app.read_lux() the MAX44009, app.packet(...) builds a packet, app.unpack(packet) decrypts one).
import board
import lora
import struct
import cryptolib

# the AES-128 key, 16 bytes (hex a452ad0e65374823df28ad30e75d6f31): the receiver needs the same one. Change it for your own
# (e.g. on a PC: python3 -c "import secrets; print(secrets.token_bytes(16))"), here and in the receiver.
KEY = b"\xa4\x52\xad\x0e\x65\x37\x48\x23\xdf\x28\xad\x30\xe7\x5d\x6f\x31"
NAME = b"smartcomputerlab"   # the 16s field (at most 16 bytes)
FORMAT = "<i16s3f"           # int32, 16 bytes, 3 x float32: 32 bytes
NAN = float("nan")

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


def packet(n, lux, t, rh):
    """the 32-byte radio packet: struct "<i16s3f" (n, NAME, lux, t, rh), encrypted with AES-128 (ECB);
    None for a value gives NaN"""
    f = lambda v: NAN if v is None else v
    plain = struct.pack(FORMAT, n, NAME, f(lux), f(t), f(rh))
    return cryptolib.aes(KEY, 1).encrypt(plain)


def unpack(pkt):
    """a packet decrypted and unpacked: (n, name, lux, t, rh), as the receiver does it"""
    n, name, lux, t, rh = struct.unpack(FORMAT, cryptolib.aes(KEY, 1).decrypt(pkt))
    return n, name.rstrip(b"\x00"), lux, t, rh


def radio(data):
    """send one packet; the result as a short text for the terminal, and True if it went out"""
    if lora.version != 0x12:
        lora.begin()                                    # (plugged in later: found at the next reading)
    try:
        ms = lora.send(data)
        return "sent in %d ms" % ms, True
    except OSError as e:
        return str(e), False


def screen():
    board.lcd_fill(0, 0, 160, 80, BLACK)
    board.lcd_text(96, 0, "\x7fC", 2, ORANGE, BLACK)
    board.lcd_text(128, 8, "temp", 1, GREY, BLACK)
    board.lcd_text(0, 32, "RH", 1, GREY, BLACK)
    board.lcd_text(136, 32, "%", 1, CYAN, BLACK)
    board.lcd_text(0, 48, "light", 1, GREY, BLACK)
    board.lcd_text(136, 48, "lx", 1, YELLOW, BLACK)


def show(n, secs, t, rh, lux, err=None, sent=False):
    """t, rh, lux: None if that sensor failed; err: the status text, None if both worked"""
    board.lcd_text(0, 0, " --.--" if t is None else "%6.2f" % t, 2, GREY if t is None else ORANGE, BLACK)
    board.lcd_text(48, 32, "    --.--" if rh is None else "%9.2f" % rh, 1, GREY if rh is None else CYAN, BLACK)
    board.lcd_text(48, 48, "    --.--" if lux is None else "%9.2f" % lux, 1, GREY if lux is None else YELLOW, BLACK)
    left = "#%d %d:%02d:%02d" % (n, secs // 3600, secs // 60 % 60, secs % 60)
    right = ("LoRa AES" if sent else "no LoRa") if err is None else err[:20 - len(left) - 1]
    line = left + " " * (20 - len(left) - len(right)) + right
    board.lcd_text(0, 64, line[:20], 1, WHITE if err is None else RED, BLACK)


def hexs(b):
    return "".join("%02x" % x for x in b)


def run(period=10, lcd=True):
    """measure every period seconds until Ctrl-C"""
    if lcd:
        board.lcd_init(3)                               # placement 4 (P3 right, signal row on row B)
        screen()
    found = lora.begin()
    print("SHT40 + MAX44009 every %d s on the LCD, here and by LoRa (32-byte packets, AES-128); Ctrl-C for the REPL"
          % period)
    if found:
        print("LoRa: SX1278 found, 433.0 MHz SF7 125 kHz CR 4/5 sync 0x12 +17 dBm; packets \"%s\" (n, %s, lux, T, RH), "
              "AES-128 ECB" % (FORMAT, NAME.decode()))
    else:
        print("LoRa: no SX1278 found (check P2); the readings go on")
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
        pkt = packet(n, lux, t, rh)
        msg, sent = radio(pkt)
        print("#%d  %d:%02d:%02d  T = %s C  RH = %s %%  L = %s lx%s"
              % (n, secs // 3600, secs // 60 % 60, secs % 60, "--" if t is None else "%.2f" % t,
                 "--" if rh is None else "%.2f" % rh, "--" if lux is None else "%.2f" % lux,
                 ("  (" + "; ".join(notes) + ")") if notes else ""))
        print("    LoRa: %s  (%s)" % (hexs(pkt), msg))
        if lcd:
            show(n, secs, t, rh, lux, ", ".join(errs) if errs else None, sent)
        board.sleep_ms(period * 1000)
