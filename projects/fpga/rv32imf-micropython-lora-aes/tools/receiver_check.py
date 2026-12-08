#!/usr/bin/env python3
"""Runs receiver/main.py (the ESP32 receiver, MicroPython) on a PC, unchanged: stand-ins replace `machine` (SPI,
Pin), the SX127x on the SPI bus (in receive mode: the register protocol of the datasheet, a FIFO, RxDone and CRC
flags, RSSI and SNR) and `cryptolib` (AES from Python's `cryptography`). Packets are given to the stand-in modem as
if they had come over the air:

  - packets made by the station's own code path (the struct and the AES are checked against the board's packets
    elsewhere: tools/mpy_check.py); one is a real packet the simulated board sent (hex given on the command line)
  - a packet with a CRC error, one of 20 bytes, one encrypted with another key, the same packet twice, a gap

and the receiver's output is checked line by line. Also checks the modem set-up the receiver writes: LoRa mode,
433.0 MHz, SF7, 125 kHz, CR 4/5, CRC on, sync word 0x12, DIO0 = RxDone, continuous receive.

    python3 tools/receiver_check.py [packet hex from the board ...]
"""
import os
import struct
import sys
import threading
import time
import types

from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import lora_decode  # noqa: E402

KEY = lora_decode.project_key()


def aes_ecb(key, data, encrypt):
    c = Cipher(algorithms.AES(key), modes.ECB())
    return (c.encryptor() if encrypt else c.decryptor()).update(data)


class Modem:
    """an SX127x in LoRa receive mode, at the register level"""
    def __init__(self):
        self.regs = {0x42: 0x12, 0x01: 0x09}
        self.fifo = bytearray(256)
        self.queue = []                   # (data, crc_ok, rssi_reg, snr_reg)
        self.lock = threading.Lock()
        self.cs = 1
        self.addr = None
        self.write_mode = False
        self.log = []

    def deliver(self):
        """one queued packet arrives (if the modem listens and the last one was taken)"""
        with self.lock:
            if not self.queue or (self.regs.get(0x12, 0) & 0x40) or self.regs.get(0x01) != 0x85:
                return False
            data, crc_ok, rssi, snr = self.queue.pop(0)
            base = self.regs.get(0x0F, 0)
            for i, b in enumerate(data):
                self.fifo[(base + i) & 0xFF] = b
            self.regs[0x10] = base
            self.regs[0x13] = len(data)
            self.regs[0x1A], self.regs[0x19] = rssi, snr & 0xFF
            self.regs[0x12] = 0x40 | (0 if crc_ok else 0x20)
            return True

    # the SPI transactions of the receiver: NSS low, address byte, data, NSS high
    def xfer(self, out):
        res = bytearray()
        with self.lock:
            for b in out:
                if self.addr is None:
                    self.addr, self.write_mode = b & 0x7F, bool(b & 0x80)
                    res.append(0)
                    continue
                a = self.addr
                if a == 0x00:
                    p = self.regs.get(0x0D, 0)
                    if self.write_mode:
                        self.fifo[p] = b
                        v = 0
                    else:
                        v = self.fifo[p]
                    self.regs[0x0D] = (p + 1) & 0xFF
                else:
                    if self.write_mode:
                        if a == 0x12:
                            self.regs[0x12] = self.regs.get(0x12, 0) & ~b & 0xFF
                        else:
                            self.regs[a] = b
                            self.log.append((a, b))
                        v = 0
                    else:
                        v = self.regs.get(a, 0)
                    self.addr = (a + 1) & 0x7F
                res.append(v)
        return bytes(res)


def board_modules(modem):
    machine = types.ModuleType("machine")

    class Pin:
        OUT, IN = 1, 0

        def __init__(self, n, mode=None, value=None):
            self.n = n
            if value is not None:
                self.value(value)

        def value(self, v=None):
            if v is not None and self.n == 18:            # NSS
                modem.cs = v
                if v:
                    modem.addr = None
            return 0

    class SPI:
        def __init__(self, n, **k):
            assert k["polarity"] == 0 and k["phase"] == 0 and k["baudrate"] <= 10000000

        def write(self, b):
            assert modem.cs == 0, "SPI write with NSS high"
            modem.xfer(b)

        def read(self, n, filler=0):
            assert modem.cs == 0, "SPI read with NSS high"
            return modem.xfer(bytes([filler] * n))

    machine.Pin, machine.SPI = Pin, SPI
    crypto = types.ModuleType("cryptolib")

    class aes:
        def __init__(self, key, mode, iv=None):
            assert mode == 1 and len(key) == 16
            self.key = key

        def encrypt(self, d):
            return aes_ecb(self.key, d, True)

        def decrypt(self, d):
            return aes_ecb(self.key, d, False)

    crypto.aes = aes
    sys.modules["machine"], sys.modules["cryptolib"] = machine, crypto


def station_packet(n, lux, t, rh, key=KEY):
    return aes_ecb(key, struct.pack("<i16s3f", n, b"smartcomputerlab", lux, t, rh), True)


def main():
    P = []
    modem = Modem()
    board_modules(modem)
    sys.path.insert(0, os.path.join(HERE, "..", "receiver"))
    import main as rx   # noqa: E402  (the receiver program, unchanged)
    real = [bytes.fromhex(h) for h in sys.argv[1:]]
    nan = float("nan")
    plan = [  # (data, crc ok, what the receiver must print, a part of it)
        (station_packet(1, 321.12, 23.45, 41.27), True, "#1 smartcomputerlab: T 23.45 C, RH 41.27 %, light 321.12 lx"),
        (station_packet(2, 321.12, 23.45, 41.27), False, "packet dropped: CRC error"),
        (station_packet(3, 54321.0, -5.5, 100.0), True, "#3 smartcomputerlab: T -5.50 C, RH 100.00 %, light 54321.00 lx   RSSI -60 dBm, SNR 9.5 dB  (1 missed)"),
        (station_packet(3, 54321.0, -5.5, 100.0), True, "(the same packet again)"),
        (b"x" * 20, True, "packet of 20 bytes: not from the station"),
        (station_packet(4, 1.0, 2.0, 3.0, key=bytes(16)), True, "does not decrypt to the station's format (another key?)"),
        (station_packet(5, 777.6, nan, nan), True, "#5 smartcomputerlab: T --, RH --, light 777.60 lx"),
        (station_packet(1, 321.12, 30.0, 60.0), True, "(the station restarted)"),
    ]
    for pkt in real:
        n, name, lux, t, rh = lora_decode.decode(pkt, KEY)
        plan.append((pkt, True, "#%d %s: T %.2f C" % (n, name.decode(), t)))
    for data, ok, _ in plan:
        modem.queue.append((data, ok, 104, 38))        # RSSI register 104: -60 dBm; SNR 38: 9.5 dB
    out = []
    rx.print = lambda *a: out.append(" ".join(str(x) for x in a))     # the receiver's print, collected

    def run():
        try:
            rx.main()
        except Exception as e:
            out.append("receiver stopped: %s" % e)
    threading.Thread(target=run, daemon=True).start()
    t_end = time.time() + 30
    while time.time() < t_end and modem.queue:
        modem.deliver()
        time.sleep(0.05)
    time.sleep(0.5)
    lines = list(out)
    print("\n".join("  " + l for l in lines))
    if not lines or not lines[0].startswith("listening: 433.0 MHz"):
        P.append("no 'listening' line")
    got = lines[1:]
    if len(got) != len(plan):
        P.append("%d lines for %d packets" % (len(got), len(plan)))
    for (data, ok, want), line in zip(plan, got):
        if want not in line:
            P.append("expected %r in %r" % (want, line))
    # the set-up the receiver wrote
    w = dict(modem.log)
    want = {0x06: 0x6C, 0x07: 0x40, 0x08: 0x00, 0x1D: 0x72, 0x1E: 0x74, 0x39: 0x12, 0x40: 0x00, 0x21: 0x08, 0x01: 0x85}
    bad = {hex(k): (w.get(k), v) for k, v in want.items() if w.get(k) != v}
    if bad:
        P.append("modem set-up (register: written, expected): %s" % bad)
    if [v for a, v in modem.log if a == 0x01][:2] != [0x08, 0x88]:
        P.append("LoRa mode not set in sleep mode first: %s" % [v for a, v in modem.log if a == 0x01])
    for p in P:
        print("FAIL: " + p)
    print("PASS" if not P else "FAIL")
    sys.exit(1 if P else 0)


if __name__ == "__main__":
    main()
