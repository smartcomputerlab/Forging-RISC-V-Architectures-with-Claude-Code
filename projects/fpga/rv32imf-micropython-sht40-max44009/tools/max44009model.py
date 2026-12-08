"""A model of the MAX44009 ambient light sensor (the GY-49 module) on the I2C bus, for tools/mpysim.py, and a bus
with several devices on it (`I2cBus`).

It follows the two bus lines bit by bit: START (also a repeated START), STOP, the address byte (0x4A with A0 to GND,
0x4B with A0 to 3V3), the register number written after the address, and reads of that register. The lux value is
in two registers, as on the chip: 0x03 = exponent (bits 7:4) and the high half of the mantissa (bits 3:0), 0x04 = the
low half of the mantissa (bits 3:0); lux = 2^exponent * mantissa * 0.045. Other registers read as on the chip after
power-up (0x02 configuration 0x03, the thresholds 0xFF / 0x00 / 0xFF), writes to them are accepted.

The chip measures by itself every 800 ms; the datasheet asks to read 0x03 and 0x04 with a repeated START between
them (no STOP), so that a new measurement cannot change the registers in between. The model makes that testable:
the registers change only when the bus is free (at a STOP), and with `flip = (lux_a, lux_b)` the model takes a new
measurement at every STOP, alternating between two light levels whose register bytes all differ. A program that
put a STOP between the two registers would read the high byte of one level and the low byte of the other: a value
that is neither (counted in `torn` by the test). With a repeated START every value read is exactly one of the two.

`lux` sets the light; `present = False` takes the chip off the bus (no acknowledge).
"""

ADDR = 0x4A


def encode(lux):
    """(register 0x03, register 0x04) for a light level, with the most precise exponent (the chip's automatic
    range), and the value they stand for."""
    for e in range(15):
        m = int(round(lux / (0.045 * (1 << e))))
        if m <= 255:
            return (e << 4) | (m >> 4), m & 0x0F, (1 << e) * m * 0.045
    return 0xEF, 0x0F, (1 << 14) * 255 * 0.045                   # the top of the range


class Max44009:
    def __init__(self, sim, lux=321.0, addr=ADDR):
        self.sim = sim
        self.addr = addr
        self.lux = lux
        self.flip = None                     # (lux_a, lux_b): a new measurement at every STOP, alternating
        self._flip_k = 0
        self.present = True
        self.regs = {0x02: 0x03, 0x05: 0xFF, 0x06: 0x00, 0x07: 0xFF}
        self.latch()
        self.scl = self.sda = 1
        self.sda_low = False
        self.state = "idle"
        self.bits = self.byte = 0
        self.rw = 0
        self.ptr = 0
        self.wrote_ptr = False
        self.reads = []                      # (register, byte) of every byte sent, for the test
        self.stops = 0

    def latch(self):
        """a new measurement: the lux registers take the current light level"""
        hi, lo, _ = encode(self.lux)
        self.regs[0x03], self.regs[0x04] = hi, lo

    def value(self, lux=None):
        """the lux value the registers stand for (what a correct reading gives)"""
        return encode(self.lux if lux is None else lux)[2]

    # ---- the bus
    def level(self, master_scl, master_sda):
        return master_scl, (master_sda and not self.sda_low)

    def update(self, master_scl, master_sda):
        scl, sda = self.level(master_scl, master_sda)
        if sda != self.sda:
            if scl and self.scl:                 # SDA changes while SCL is high: START or STOP
                self.sda = sda
                if not sda:
                    self.start()
                else:
                    self.stop()
            else:
                self.sda = sda
        if scl != self.scl:
            self.scl = scl
            if scl:
                self.rising()
            else:
                self.falling()
            self.sda = master_sda and not self.sda_low

    def start(self):                             # also a repeated START: the register pointer stays
        self.state, self.bits, self.byte = "addr", 0, 0
        self.sda_low = False

    def stop(self):
        self.state = "idle"
        self.sda_low = False
        self.stops += 1
        if self.flip:                            # the bus is free: a new measurement may land now
            self.lux = self.flip[self._flip_k % 2]
            self._flip_k += 1
        self.latch()

    def rising(self):
        if self.state in ("addr", "reg"):
            self.byte = (self.byte << 1) | (1 if self.sda else 0)
            self.bits += 1
        elif self.state == "tx_ack":
            self.master_ack = not self.sda

    def falling(self):
        if self.state in ("addr", "reg") and self.bits == 8:
            self.got_byte()
        elif self.state == "ack":
            self.sda_low = False
            if self.rw:
                self.state, self.bits = "tx", 0
                self.tx = self.regs.get(self.ptr, 0)
                self.reads.append((self.ptr, self.tx))
                self.send_bit()
            else:
                self.state, self.bits, self.byte = "reg", 0, 0
        elif self.state == "tx":
            self.bits += 1
            if self.bits == 8:
                self.sda_low = False
                self.state = "tx_ack"
                self.master_ack = False
            else:
                self.send_bit()
        elif self.state == "tx_ack":
            if self.master_ack:                  # more bytes: the same register again (no auto-increment)
                self.state, self.bits = "tx", 0
                self.reads.append((self.ptr, self.tx))
                self.send_bit()
            else:
                self.state = "done"
                self.sda_low = False

    def send_bit(self):
        self.sda_low = not (self.tx & (0x80 >> self.bits))

    def got_byte(self):
        b = self.byte
        if self.state == "addr":
            if not self.present or (b >> 1) != self.addr:
                self.state = "done"
                return
            self.rw = b & 1
            self.ack()
        else:                                    # the register number, then data to write
            if not self.wrote_ptr:
                self.ptr = b
                self.wrote_ptr = True
            else:
                if self.ptr not in (0x03, 0x04):
                    self.regs[self.ptr] = b
            self.ack()

    def ack(self):
        if self.state == "addr" and not self.rw:
            self.wrote_ptr = False
        self.state = "ack"
        self.sda_low = True


class I2cBus:
    """Several devices on the two lines (open drain: a line is low if anyone pulls it low). Attributes that are not
    the bus's own are those of the first device (the SHT40), so tests written for one sensor keep working."""

    def __init__(self, devices):
        self.devices = devices

    def level(self, master_scl, master_sda):
        return master_scl, (master_sda and not any(d.sda_low for d in self.devices))

    def update(self, master_scl, master_sda):
        # each device sees SDA as the master and the other devices make it
        others = [any(o.sda_low for o in self.devices if o is not d) for d in self.devices]
        for d, low in zip(self.devices, others):
            d.update(master_scl, master_sda and not low)

    def __getattr__(self, name):
        return getattr(self.__dict__["devices"][0], name)

    def __setattr__(self, name, value):
        if name == "devices" or name in self.__dict__:
            object.__setattr__(self, name, value)
        else:
            setattr(self.devices[0], name, value)
