#!/usr/bin/env python3
"""The whole MicroPython system on the instruction-level simulator (tools/mpysim.py), from the boot ROM on, with the
SHT40, MAX44009 (same I2C bus), SX1278 and LCD models, checking what the terminal, the LCD and the radio show:

  1. boot: the ROM's SDRAM test and image check, MicroPython's banner, the application starting by itself; the
     SX1278 found and set up
  2. readings #1 and #2, 10 s apart: terminal, LCD, and the LoRa packet: 32 bytes, decrypted here with an
     independent AES (Python's `cryptography`) and the project's key, unpacked with struct "<i16s3f": the packet
     number, b"smartcomputerlab", the light, T and RH as the terminal shows them and the sensor models give
  3. new values (a negative temperature, humidity above 100 % shown as 100.00, a bright light)
  4. the SHT40 unplugged: "--" on the terminal and the LCD, NaN for T and RH in the packet, the light still there;
     back; the MAX44009 unplugged: NaN for the light; back
  5. the LoRa module: unplugged (the readings go on, "no SX1278 found"), plugged in again (found at the next
     reading), DIO0 not wired (TxDone read from RegIrqFlags: the packets still go out)
  6. Ctrl-C: KeyboardInterrupt, the >>> prompt
  7. the REPL: AES on the board against the FIPS-197 and NIST SP 800-38A vectors, CBC against `cryptography`,
     app.packet / app.unpack, struct.calcsize("<i16s3f") == 32, app.read(), app.read_lux(), help(), gc
  8. Ctrl-D: soft reset, the application starts again (packet numbers from 1 again)
  9. boot errors: no image in the flash, a corrupted image, an SDRAM with a broken address line (bit 20 stuck)
Every packet is checked against the settings a standard receiver needs: 433.0 MHz, SF7, 125 kHz, CR 4/5, explicit
header, CRC on, preamble 8, sync word 0x12, +17 dBm on PA_BOOST; and two packets never have the same bytes.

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
import math         # noqa: E402
import struct       # noqa: E402
from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes   # noqa: E402


def project_key():
    """the AES key, read from micropython/app.py (the line KEY = b"\\x..")"""
    src = open(os.path.join(HERE, "..", "micropython", "app.py")).read()
    m = re.search(r'^KEY = b"((?:\\x[0-9a-f]{2}){16})"', src, re.M)
    return bytes(int(h, 16) for h in re.findall(r"\\x([0-9a-f]{2})", m.group(1)))


KEY = project_key()


def decrypt(pkt):
    """(n, name, lux, t, rh) from a packet, with an AES independent of the board's"""
    plain = Cipher(algorithms.AES(KEY), modes.ECB()).decryptor().update(pkt)
    return struct.unpack("<i16s3f", plain)

DEGREE = [0x00, 0x00, 0x30, 0x48, 0x48, 0x30] + [0] * 10
P = []
RADIO = dict(freq_hz=433000000.0, sf=7, bw_hz=125000, cr=1, implicit=0, crc=1, preamble=8, sync=0x12, pa_boost=1,
             power_dbm=17, lora=1)


def check_packets(sim, since, want, what):
    """the packets sent after index `since`: their texts (`want`, a list) and their radio settings"""
    got = sim.radio.packets[since:]
    texts = [p["payload"].decode("ascii", "replace") for p in got]
    if want is not None and texts != want:
        P.append("LoRa %s: packets %r, expected %r" % (what, texts, want))
    for p in got:
        bad = {k: p[k] for k in RADIO if p[k] != RADIO[k]}
        if bad or len(p["payload"]) > 64:
            P.append("LoRa %s: packet %r sent with %s (%d bytes)" % (what, p["payload"], bad, len(p["payload"])))
    if sim.radio.errors:
        P.append("LoRa %s: modem model errors %s" % (what, sim.radio.errors))
    return texts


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
        return t(f, 0, 0, 2, 6), t(f, 48, 32, 1, 9), t(f, 48, 48, 1, 9), t(f, 0, 64, 1, 20)


def exact(temp, rh):
    rt, rr = sht40model.raw_temp(temp), sht40model.raw_rh(rh)
    return -45 + 175 * rt / 65535, min(max(-6 + 125 * rr / 65535, 0.0), 100.0)


def settle(r):
    """the line is printed before the LCD is redrawn: give the drawing 1 s (it takes well under 0.1 s)"""
    t = r.s.mtime + 1e6
    r.until(lambda: r.s.mtime >= t, "time", 5)


SEEN = set()                     # every packet's bytes: never twice the same


def check_aes_packet(r, k, n, t, rh, lux, what):
    """the packet sent after index k: 32 bytes, the radio settings, decrypted: (n, NAME, lux, t, rh); None: NaN"""
    got = r.s.radio.packets[k:]
    if len(got) != 1:
        P.append("LoRa %s: %d packets" % (what, len(got)))
        return None
    p = got[0]
    pay = p["payload"]
    bad = {kk: p[kk] for kk in RADIO if p[kk] != RADIO[kk]}
    if bad or len(pay) != 32:
        P.append("LoRa %s: %d bytes, settings %s" % (what, len(pay), bad))
        return None
    if pay in SEEN:
        P.append("LoRa %s: the same bytes as an earlier packet" % what)
    SEEN.add(pay)
    dn, name, dl, dt, dh = decrypt(pay)
    ok = dn == n and name == b"smartcomputerlab"
    for want, v in ((lux, dl), (t, dt), (rh, dh)):
        ok = ok and ((want is None and math.isnan(v)) or (want is not None and abs(v - want) < 0.006))
    if not ok:
        P.append("LoRa %s: decrypted %s, expected (%d, smartcomputerlab, %s, %s, %s)" % (what, (dn, name, dl, dt, dh),
                                                                                         n, lux, t, rh))
    return dn, name, dl, dt, dh


def check_reading(r, n, temp, rh, what, since=0, radio_ok=True):
    """reading #n in the terminal output after position `since`, its LCD and its LoRa packet"""
    pat = re.compile(r"#%d  (\d+):(\d\d):(\d\d)  T = (-?\d+\.\d\d) C  RH = (\d+\.\d\d) %%  L = (\d+\.\d\d) lx\r\n"
                     r"    LoRa: ([0-9a-f]{64})  \((.*)\)\r\n" % n)
    k = len(r.s.radio.packets)
    r.until(lambda: pat.search(r.out(), since) is not None, "reading #%d (%s)" % (n, what), 30)
    m = pat.search(r.out(), since)
    t, h, lx = float(m.group(4)), float(m.group(5)), float(m.group(6))
    et, eh = exact(temp, rh)
    elx = r.s.light.value()
    if abs(t - et) > 0.011 or abs(h - eh) > 0.011 or abs(lx - elx) > 0.011:
        P.append("reading #%d (%s): T %s RH %s L %s, the models give %.4f %.4f %.4f" % (n, what, t, h, lx, et, eh, elx))
    settle(r)
    lt, lh, ll, st = r.lcd()
    tail = "LoRa AES" if radio_ok else "no LoRa"
    if lt.strip() != m.group(4) or lh.strip() != m.group(5) or ll.strip() != m.group(6) or not st.endswith(tail):
        P.append("LCD #%d (%s): %r %r %r %r" % (n, what, lt, lh, ll, st))
    if radio_ok:
        if not m.group(8).startswith("sent in "):
            P.append("reading #%d (%s): LoRa %r" % (n, what, m.group(8)))
        d = check_aes_packet(r, k, n, t, h, lx, "#%d (%s)" % (n, what))
        if d and r.s.radio.packets[-1]["payload"].hex() != m.group(7):
            P.append("#%d: the terminal shows %s, the radio sent %s" % (n, m.group(7), r.s.radio.packets[-1]["payload"].hex()))
    else:
        d = None
        if r.s.radio.packets[k:]:
            P.append("#%d (%s): a packet went out" % (n, what))
        if m.group(8) != "no SX1278 found (check P2)":
            P.append("#%d (%s): LoRa %r" % (n, what, m.group(8)))
    print("  #%d at %s:%s:%s  T = %s  RH = %s  L = %s   LCD: %r %r %r %r" % (n, m.group(1), m.group(2), m.group(3),
                                                                            t, h, lx, lt, lh, ll, st))
    print("      LoRa %s -> %s" % (m.group(7), d if d else m.group(8)))
    return int(m.group(2)) * 60 + int(m.group(3))


def main():
    rom, flash = sys.argv[1], sys.argv[2]
    t_start = time.time()
    r = Run(rom, open(flash, "rb").read())
    s = r.s

    print("1. boot")
    r.until(lambda: "SHT40 + MAX44009 every 10 s" in r.out(), "the application", 60)
    for want in ("boot ROM: SDRAM ok", "checksum ok; starting MicroPython", "MicroPython 1.24.1 on the iCESugar-Pro",
                 "heap 1024 KiB"):
        if want not in r.out():
            P.append("boot: %r missing" % want)
    r.until(lambda: "LoRa: SX1278 found" in r.out(), "the LoRa line", 10)
    if 'LoRa: SX1278 found, 433.0 MHz SF7 125 kHz CR 4/5 sync 0x12 +17 dBm; packets "<i16s3f"' not in r.out():
        P.append("boot: the LoRa line is missing")
    print("  " + r.out().strip().replace("\r\n", "\n  ").replace("\n\n", "\n"))
    if not s.flash.awake or s.flash.log[:2] != [0xAB, 0x03]:
        P.append("flash: commands %s, expected 0xAB then 0x03" % s.flash.log[:3])

    print("2. readings every 10 s")
    s1 = check_reading(r, 1, 23.45, 41.27, "start")
    s2 = check_reading(r, 2, 23.45, 41.27, "10 s later")
    if s2 - s1 != 10:
        P.append("readings %d s apart, expected 10" % (s2 - s1))

    print("3. new values")
    s.sht.temp, s.sht.rh = -5.5, 101.0
    s.light.lux = 54321.0
    check_reading(r, 3, -5.5, 101.0, "negative T, RH above 100, bright light")

    print("4. a sensor unplugged, then back")
    s.light.lux = 321.0
    s.sht.present = False
    k = len(s.radio.packets)
    pat = re.compile(r"#4  \d+:\d\d:\d\d  T = -- C  RH = -- %  L = (\d+\.\d\d) lx  \(SHT40: ([^)]*)\)\r\n    LoRa: [0-9a-f]{64}  \(sent in \d+ ms\)\r\n")
    r.until(lambda: pat.search(r.out()) is not None, "reading #4 without the SHT40", 30)
    print("  " + pat.search(r.out()).group(0).strip().replace("\r\n", " | "))
    settle(r)
    lt, lh, ll, st = r.lcd()
    if lt.strip() != "--.--" or lh.strip() != "--.--" or not st.endswith("no SHT40") or s.led != 1:
        P.append("SHT40 unplugged: LCD %r %r %r %r, LED %d" % (lt, lh, ll, st, s.led))
    d = check_aes_packet(r, k, 4, None, None, float(pat.search(r.out()).group(1)), "#4 without the SHT40")
    print("  LCD: %r %r %r %r; LoRa decrypted: %s" % (lt, lh, ll, st, d))
    s.sht.present = True
    s.sht.temp, s.sht.rh = 21.0, 55.5
    check_reading(r, 5, 21.0, 55.5, "SHT40 plugged in again")
    s.light.present = False
    k = len(s.radio.packets)
    pat = re.compile(r"#6  \d+:\d\d:\d\d  T = 21\.00 C  RH = 55\.50 %  L = -- lx  \(MAX44009: ([^)]*)\)\r\n")
    r.until(lambda: pat.search(r.out()) is not None, "reading #6 without the MAX44009", 30)
    settle(r)
    d = check_aes_packet(r, k, 6, 21.0, 55.5, None, "#6 without the MAX44009")
    print("  #6 without the MAX44009; LoRa decrypted: %s" % (d,))
    s.light.present = True
    check_reading(r, 7, 21.0, 55.5, "MAX44009 plugged in again")

    print("5. the LoRa module unplugged, plugged in again, DIO0 not wired")
    s.radio.present = False
    check_reading(r, 8, 21.0, 55.5, "no LoRa module", radio_ok=False)
    s.radio.present = True
    check_reading(r, 9, 21.0, 55.5, "LoRa module plugged in again")
    s.radio.dio0_wired = False
    check_reading(r, 10, 21.0, 55.5, "DIO0 not wired")
    s.radio.dio0_wired = True

    print("6. Ctrl-C")
    n = r.out().count(">>> ")
    r.type("\x03")
    r.until(lambda: r.out().count(">>> ") > n, "the prompt after Ctrl-C", 15)
    if "KeyboardInterrupt" not in r.out():
        P.append("Ctrl-C: no KeyboardInterrupt shown")
    print("  " + r.out()[r.out().rindex("Traceback") if "Traceback" in r.out() else -200:].strip().replace("\r\n", " | "))

    print("7. the REPL")
    s.sht.temp, s.sht.rh = 30.0, 60.0
    r.repl("app.read()", r"\((29\.99|30\.0)\d*, (59\.99|60\.0)\d*\)", "app.read()")
    r.repl("app.read_lux()", r"\r\n321\.1\d*\r\n", "app.read_lux()")
    r.repl("import cryptolib, struct; struct.calcsize('<i16s3f')", r"\r\n32\r\n", "the packet's size")
    # AES on the board: the standard vectors
    vectors = [("000102030405060708090a0b0c0d0e0f", "00112233445566778899aabbccddeeff", "69c4e0d86a7b0430d8cdb78070b4c55a"),
               ("2b7e151628aed2a6abf7158809cf4f3c", "6bc1bee22e409f96e93d7e117393172a", "3ad77bb40d7a3660a89ecaf32466ef97"),
               ("2b7e151628aed2a6abf7158809cf4f3c", "f69f2445df4f9b17ad2b417be66c3710", "7b0c785e27e8ad3f8223207104725dd4")]
    r.repl("h = lambda b: ''.join('%02x' % x for x in b); u = lambda t: bytes(int(t[i:i + 2], 16) for i in range(0, len(t), 2))",
           r"", "helpers")
    for k_, p_, c_ in vectors:
        r.repl("h(cryptolib.aes(u('%s'), 1).encrypt(u('%s')))" % (k_, p_), r"'%s'" % c_, "AES-128 vector %s" % c_[:8])
        r.repl("h(cryptolib.aes(u('%s'), 1).decrypt(u('%s')))" % (k_, c_), r"'%s'" % p_, "AES-128 inverse %s" % c_[:8])
    # CBC, 48 bytes, against `cryptography`
    import random
    rnd = random.Random(5)
    ck, civ, cp = rnd.randbytes(16), rnd.randbytes(16), rnd.randbytes(48)
    enc = Cipher(algorithms.AES(ck), modes.CBC(civ)).encryptor().update(cp).hex()
    r.repl("h(cryptolib.aes(u('%s'), 2, u('%s')).encrypt(u('%s')))" % (ck.hex(), civ.hex(), cp.hex()), r"'%s'" % enc, "CBC")
    r.repl("h(cryptolib.aes(u('%s'), 2, u('%s')).decrypt(u('%s')))" % (ck.hex(), civ.hex(), enc), r"'%s'" % cp.hex(),
           "CBC inverse")
    # the packet functions: the board's packet, decrypted here, and app.unpack
    ans = r.repl("h(app.packet(1234, 77.5, -12.25, 99.5))", r"'[0-9a-f]{64}'", "app.packet")
    pk = re.search(r"'([0-9a-f]{64})'", ans)
    if pk and decrypt(bytes.fromhex(pk.group(1))) != (1234, b"smartcomputerlab", 77.5, -12.25, 99.5):
        P.append("app.packet decrypted here: %s" % (decrypt(bytes.fromhex(pk.group(1))),))
    r.repl("app.unpack(app.packet(7, None, 23.5, 41.25))", r"\(7, b'smartcomputerlab', nan, 23\.5, 41\.25\)", "app.unpack")
    r.repl("help()", r"app\.run\(\).*app\.packet.*cryptolib\.aes", "help")
    r.repl("board.lcd_fill(0, 64, 160, 16, 0); board.lcd_text(0, 64, 'Hello RV32IMF', 1, 0xffff, 0)", r"\d+", "LCD text")
    if r.lcd()[3] != "Hello RV32IMF":
        P.append("LCD after board.lcd_text: %r" % (r.lcd()[3],))
    r.repl("import gc; gc.collect(); gc.mem_free() > 900000", r"True", "gc")

    print("8. Ctrl-D: soft reset")
    k = r.out().count("SHT40 + MAX44009 every 10 s")
    since = len(r.out())
    r.type("\x04")
    r.until(lambda: r.out().count("SHT40 + MAX44009 every 10 s") > k, "the application after Ctrl-D", 30)
    if "soft reset" not in r.out():
        P.append("Ctrl-D: no 'soft reset'")
    check_reading(r, 1, 30.0, 60.0, "after the soft reset", since)
    print("  MicroPython: %d instructions, %.1f s of board time; UART bytes lost %d; %d packets, all different"
          % (s.cycle, s.mtime / 1e6, s.rx_dropped, len(SEEN)))

    print("9. boot errors")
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
