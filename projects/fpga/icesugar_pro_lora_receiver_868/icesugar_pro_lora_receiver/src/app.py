# The LoRa receiver of the SHT40 + MAX44009 station, in MicroPython, on the RV32IMF core of the iCESugar-Pro.
#
# The SX1278 (SPI, P2) listens all the time with the sender's settings. Each packet of the station is 32 bytes,
# encrypted with AES-128 (ECB):
#     plain = struct.pack("<i16s3f", n, b"smartcomputerlab", lux, t, rh)   int32, 16 bytes, 3 x float32 (NaN: no sensor)
#     packet = cryptolib.aes(KEY, 1).encrypt(plain)
# It is decrypted with the same KEY and checked: 32 bytes, the name (a wrong key gives noise there), and the packet
# number, which must grow (an old or repeated number is refused: a replay; 1 is a restarted sender). T, RH and light
# go to the PMOD-LCD 0.96 inch (P3) and to the terminal, with the packet number, the RSSI and the SNR, the time since
# the last packet and the packets lost (gaps in the numbers). Started at boot; Ctrl-C stops it (then the REPL:
# app.run() starts it again, app.unpack(packet) decrypts one, lora.receive() polls the modem).
import board
import lora
import struct
import cryptolib

# the AES-128 key, 16 bytes (hex a452ad0e65374823df28ad30e75d6f31): the sender's. Change both together.
KEY = b"\xa4\x52\xad\x0e\x65\x37\x48\x23\xdf\x28\xad\x30\xe7\x5d\x6f\x31"
NAME = b"smartcomputerlab"   # the 16s field the sender puts in
FORMAT = "<i16s3f"           # int32, 16 bytes, 3 x float32: 32 bytes
PERIOD = 10                  # the sender's period (s): no packet for 3 periods is shown as an error
ORANGE, CYAN, GREY, WHITE, RED, BLACK, GREEN, YELLOW = 0xFD20, 0x07FF, 0x8410, 0xFFFF, 0xF800, 0x0000, 0x07E0, 0xFFE0

last = 0                     # the last packet number accepted
got = lost = bad = 0         # packets accepted, missing numbers, packets refused
t_last = None                # ticks_ms of the last packet accepted
err = None                   # the last problem (text), None after a good packet
NOSX = "no SX1278 (P2)"
vals = None                  # the last values shown: (n, t, rh, lux, rssi, snr)


def unpack(pkt):
    """a packet decrypted and checked: (n, lux, t, rh); ValueError if it is not one of the station's"""
    if len(pkt) != 32:
        raise ValueError("%d bytes, not 32" % len(pkt))
    d = cryptolib.aes(KEY, 1).decrypt(pkt)
    if d[4:20].rstrip(b"\x00") != NAME.rstrip(b"\x00"):
        raise ValueError("wrong key")                   # or another station: the name did not decrypt
    if d[3] & 0xC0 not in (0, 0xC0):                    # no long integers here: |n| < 2^30
        raise ValueError("bad number")
    n, name, lux, t, rh = struct.unpack(FORMAT, d)
    return n, lux, t, rh


def fmt(v, f):
    return "--.--" if v != v else f % v                 # NaN: that sensor did not answer


def screen():
    board.lcd_fill(0, 0, 160, 80, BLACK)
    board.lcd_text(96, 0, "\x7fC", 2, ORANGE, BLACK)
    board.lcd_text(128, 8, "temp", 1, GREY, BLACK)
    board.lcd_text(0, 32, "RH", 1, GREY, BLACK)
    board.lcd_text(136, 32, "%", 1, CYAN, BLACK)
    board.lcd_text(0, 48, "light", 1, GREY, BLACK)
    board.lcd_text(136, 48, "lx", 1, YELLOW, BLACK)
    board.lcd_text(0, 64, "waiting for LoRa... ", 1, GREY, BLACK)


def show(n, t, rh, lux, rssi, snr, stale=False):
    c = lambda v, col: GREY if stale or v != v else col
    board.lcd_text(0, 0, "%6s" % fmt(t, "%.2f"), 2, c(t, ORANGE), BLACK)
    board.lcd_text(48, 32, "%9s" % fmt(rh, "%.2f"), 1, c(rh, CYAN), BLACK)
    board.lcd_text(48, 48, "%9s" % fmt(lux, "%.2f"), 1, c(lux, YELLOW), BLACK)


def status(now, lcd=True):
    """the bottom line: the age of the last packet and the losses, or the problem in red; True if late"""
    age = None if t_last is None else ((now - t_last) & 0x3FFFFFFF) // 1000
    late = age is not None and age >= 3 * PERIOD
    if not lcd:
        return late
    if err == NOSX or late:
        text, col = NOSX if err == NOSX else "no packet for %d s" % age, RED
    elif err:
        text, col = err, RED
    elif age is None:
        text, col = "waiting for LoRa...", GREY
    else:                                               # "#12 -71dBm 9dB   3s": number, RSSI, SNR, age
        n, rssi, snr = vals[0], vals[4], vals[5]
        left = "#%d %ddBm %s" % (n, rssi, "lost %d" % lost if lost else "%ddB" % round(snr))
        right = "%ds" % min(age, 9999)
        text, col = left + " " * max(1, 20 - len(left) - len(right)) + right, GREEN if age < 2 else WHITE
    board.lcd_text(0, 64, "%-20s" % text[:20], 1, col, BLACK)
    return late


def packet(pkt, rssi, snr, lcd=True):
    """one packet from the modem: checked, shown, printed; True if accepted"""
    global last, got, lost, bad, t_last, err, vals
    radio = "RSSI %d dBm  SNR %.1f dB" % (rssi, snr)
    try:
        n, lux, t, rh = unpack(pkt)
        if n <= last and not (n == 1 and last > 1):
            raise ValueError("old #%d" % n if n < last else "repeated #%d" % n)
    except ValueError as e:
        bad += 1
        err = str(e)
        board.led(1)
        print("LoRa: refused, %s (%d bytes, %s): %s" % (err, len(pkt), radio, "".join("%02x" % x for x in pkt)))
        return False
    note = ""
    if n == 1 and last:
        note = "  (sender restarted)"
    elif last and n > last + 1:
        lost += n - last - 1
        note = "  (%d lost)" % (n - last - 1)
    last, t_last, err = n, board.ticks_ms(), None
    got += 1
    board.led(2)
    print("#%d  T = %s C  RH = %s %%  L = %s lx  %s%s"
          % (n, fmt(t, "%.2f"), fmt(rh, "%.2f"), fmt(lux, "%.2f"), radio, note))
    vals = (n, t, rh, lux, rssi, snr)
    if lcd:
        show(*vals)
    return True


def run(lcd=True):
    """receive until Ctrl-C"""
    global err
    if lcd:
        board.lcd_init(3)                               # placement 4 (P3 right, signal row on row B)
        screen()
    board.led(4)                                        # blue: waiting
    found = lora.begin()
    print("LoRa receiver: T, RH, light of the station \"%s\" (32-byte packets \"%s\", AES-128 ECB) on the LCD and "
          "here; Ctrl-C for the REPL" % (NAME.decode(), FORMAT))
    if found:
        print("LoRa: SX127x found, receiving on %.1f MHz SF7 125 kHz CR 4/5 sync 0x12" % (lora.FREQ / 1000))
    else:
        err = NOSX
        print("LoRa: no SX1278 found (check P2); looking again every 2 s")
    shown = check = board.ticks_ms()
    was_late = False
    while True:
        try:
            r = lora.receive() if err != NOSX else None      # gone: only checked every 2 s
        except ValueError as e:                         # CRC error: noise, a collision, too far
            err = str(e)
            board.led(1)
            print("LoRa: %s" % e)
            r = False
        except OSError as e:
            err, r = NOSX, False
            board.led(1)
            print("LoRa: %s" % e)
        if r:
            try:
                packet(*r, lcd=lcd)
            except Exception as e:                      # never stop the receiver for one packet
                print("LoRa: packet not handled: %r" % e)
        if r is not None:                               # a packet or a problem: the bottom line at once
            status(board.ticks_ms(), lcd)
        now = board.ticks_ms()
        if (now - check) & 0x3FFFFFFF >= 2000:          # the modem: still there, still receiving
            check = now
            if not lora.alive():
                if err != NOSX:
                    print("LoRa: no SX1278 found (check P2)")
                err = NOSX
                board.led(1)
            elif err == NOSX:
                err = None
                board.led(4)
                print("LoRa: SX1278 back, receiving")
        if (now - shown) & 0x3FFFFFFF >= 1000:          # the bottom line, once a second
            shown = now
            late = status(now, lcd)
            if late and not was_late:
                board.led(1)
                print("LoRa: no packet for %d s" % (3 * PERIOD))
                if lcd:
                    show(*vals, stale=True)             # the old values in grey
            was_late = late
        board.sleep_ms(10)
