"""A model of the SX1278 LoRa modem (Semtech SX1276/77/78/79 datasheet) at the level of its SPI registers, for
tools/rvsim.py and tools/sht_check.py.

SPI: while NSS is low, the first byte is the address (bit 7 = 1: write), the next bytes are data; the address goes up
by one after each data byte (burst), except register 0x00, the FIFO, which reads or writes at RegFifoAddrPtr and
moves that pointer instead. While RESET is low the chip does nothing and its registers return to their reset values.

Modes (RegOpMode 0x01): bit 7 LongRangeMode (LoRa) can only be changed in sleep mode; mode 011 = TX sends
RegPayloadLength bytes of the FIFO from RegFifoTxBaseAddr; after the time on air (Semtech's formula, from the
modem settings) RegIrqFlags bit 3 (TxDone) is set, DIO0 goes high if RegDioMapping1 bits 7:6 = 01, and the modem
returns to standby. RegIrqFlags bits are cleared by writing 1.

Every packet is recorded with the settings it was sent with (frequency, spreading factor, bandwidth, coding rate,
CRC, header mode, preamble, sync word, PA): what a receiver would need to match.
`present = False`: no module (MISO pulled up: every byte reads 0xFF). `dio0_wired = False`: DIO0 not connected
(it stays low: the pull-down in the FPGA).
"""
import math

RESET_REGS = {0x01: 0x09, 0x06: 0x6c, 0x07: 0x80, 0x08: 0x00, 0x09: 0x4f, 0x0b: 0x2b, 0x0d: 0x00, 0x0e: 0x80,
              0x0f: 0x00, 0x12: 0x00, 0x1d: 0x72, 0x1e: 0x70, 0x20: 0x00, 0x21: 0x08, 0x22: 0x01, 0x26: 0x00,
              0x39: 0x12, 0x40: 0x00, 0x42: 0x12}
BW_HZ = [7800, 10400, 15600, 20800, 31250, 41700, 62500, 125000, 250000, 500000]


def time_on_air_us(sf, bw_hz, cr, preamble, payload, crc, implicit, ldro):
    """Semtech's formula (SX1276/77/78/79 datasheet, section 4.1.1.7); cr = 1..4 for 4/5..4/8."""
    tsym = (2 ** sf) / bw_hz
    tpre = (preamble + 4.25) * tsym
    n = 8 + max(math.ceil((8 * payload - 4 * sf + 28 + 16 * crc - 20 * implicit) / (4 * (sf - 2 * ldro))) * (cr + 4), 0)
    return (tpre + n * tsym) * 1e6


class Sx1278:
    def __init__(self, sim):
        self.sim = sim
        self.present = True
        self.dio0_wired = True
        self.selected = False
        self.in_reset = False
        self.resets = 0
        self.reset_regs()
        self.addr = None
        self.write = False
        self.tx_end = None             # mtime at which the packet in the air is finished
        self.packets = []              # dicts: payload, the settings, start, time on air
        self.errors = []
        self.bytes = 0

    def reset_regs(self):
        self.regs = dict(RESET_REGS)
        self.fifo = bytearray(256)
        self.tx_end = None

    # ---- the pins
    def select(self, on):
        if on and not self.selected:
            self.addr = None
        self.selected = on

    def reset(self, on):
        if on and not self.in_reset:
            self.resets += 1
        self.in_reset = on
        if on:
            self.reset_regs()

    def dio0(self):
        self.tick()
        if not self.present or not self.dio0_wired:
            return 0
        return 1 if (self.regs[0x12] & 0x08) and (self.regs[0x40] >> 6) == 1 else 0

    def xfer(self, b):
        """one byte on the SPI (NSS low); returns the byte on MISO"""
        self.tick()
        if not self.present:
            return 0xff
        if self.in_reset or not self.selected:
            if self.in_reset:
                self.errors.append("SPI byte 0x%02x while RESET is low" % b)
            return 0xff
        self.bytes += 1
        if self.addr is None:
            self.addr, self.write = b & 0x7f, bool(b & 0x80)
            return 0x00
        a = self.addr
        if a == 0x00:                                            # the FIFO
            p = self.regs[0x0d]
            if self.write:
                self.fifo[p] = b
            else:
                b = self.fifo[p]
            self.regs[0x0d] = (p + 1) & 0xff
        else:
            self.addr = (a + 1) & 0x7f
            if self.write:
                self.write_reg(a, b)
            else:
                return self.regs.get(a, 0x00)
        return 0x00 if self.write else b

    def write_reg(self, a, v):
        if a == 0x12:                                            # IRQ flags: write 1 to clear
            self.regs[0x12] &= ~v & 0xff
            return
        if a == 0x42:
            return                                               # read-only
        if a == 0x01:
            old = self.regs[0x01]
            if (old ^ v) & 0x80 and (old & 0x07) != 0:
                self.errors.append("LongRangeMode changed outside sleep mode (0x%02x -> 0x%02x): ignored" % (old, v))
                v = (v & 0x7f) | (old & 0x80)
            self.regs[0x01] = v
            if (v & 0x80) and (v & 0x07) == 0x03:
                self.start_tx()
            return
        self.regs[a] = v

    def settings(self):
        r = self.regs
        frf = (r[0x06] << 16) | (r[0x07] << 8) | r[0x08]
        bw = BW_HZ[r[0x1d] >> 4] if (r[0x1d] >> 4) < len(BW_HZ) else None
        pa = r[0x09]
        return {"freq_hz": frf * 32e6 / 2 ** 19, "sf": r[0x1e] >> 4, "bw_hz": bw, "cr": (r[0x1d] >> 1) & 7,
                "implicit": r[0x1d] & 1, "crc": (r[0x1e] >> 2) & 1, "preamble": (r[0x20] << 8) | r[0x21],
                "sync": r[0x39], "pa_boost": pa >> 7, "power_dbm": (17 - (15 - (pa & 15))) if pa & 0x80 else None,
                "ldro": (r[0x26] >> 3) & 1, "lora": r[0x01] >> 7}

    def start_tx(self):
        st = self.settings()
        n = self.regs[0x22]
        base = self.regs[0x0e]
        payload = bytes(self.fifo[(base + k) & 0xff] for k in range(n))
        toa = time_on_air_us(st["sf"], st["bw_hz"], st["cr"], st["preamble"], n, st["crc"], st["implicit"], st["ldro"])
        self.tx_end = self.sim.mtime + toa
        self.packets.append(dict(st, payload=payload, start=self.sim.mtime, toa_us=toa))

    def tick(self):
        if self.tx_end is not None and self.sim.mtime >= self.tx_end:
            self.tx_end = None
            self.regs[0x12] |= 0x08                              # TxDone
            self.regs[0x01] = (self.regs[0x01] & ~0x07) | 0x01   # back to standby
