"""A model of the SHT21 temperature and humidity sensor on the I2C bus, for tools/rvsim.py (and tools/sht_check.py).

It follows the two bus lines bit by bit, as the real chip does: START and STOP, the address byte, the command byte,
the acknowledge bits, and in "no hold master" mode (commands 0xF3, 0xF5) it does not acknowledge its read address
until the measurement time has passed (85 ms for the temperature, 29 ms for the humidity, in board time: the
simulator's mtime, 1 count = 1 microsecond). Then it sends MSB, LSB and the CRC-8 (polynomial 0x31, initial value 0).
It also checks the bus timing: the shortest SCL high and low times, the setup of data before the rising SCL edge,
and that SDA only changes while SCL is low (except for START and STOP).

The values it measures are set by the test: `temp` (degrees C), `rh` (percent); `present = False` takes it off the
bus (no acknowledge at all); `bad_crc = n` sends a wrong CRC in the next n readings.
"""

ADDR = 0x40
T_MEAS_US = 85000
RH_MEAS_US = 29000


def crc8(data):
    c = 0
    for b in data:
        c ^= b
        for _ in range(8):
            c = ((c << 1) ^ 0x31) & 0xff if c & 0x80 else (c << 1) & 0xff
    return c


def raw_temp(t):
    """The sensor word for t degrees C (datasheet: T = -46.85 + 175.72 * S / 2^16); status bits 00."""
    s = int(round((t + 46.85) / 175.72 * 65536))
    return max(0, min(0xfffc, s)) & 0xfffc


def raw_rh(rh):
    """The sensor word for rh percent (RH = -6 + 125 * S / 2^16); status bit 1 set (humidity)."""
    s = int(round((rh + 6.0) / 125.0 * 65536))
    return (max(0, min(0xfffc, s)) & 0xfffc) | 2


class Sht21:
    def __init__(self, sim, temp=23.45, rh=41.27):
        self.sim = sim
        self.temp, self.rh = temp, rh
        self.present = True
        self.bad_crc = 0
        self.scl = self.sda = 1              # the levels on the bus
        self.sda_low = False                 # the sensor pulls SDA low
        self.state = "idle"
        self.bits = self.byte = 0
        self.rw = 0
        self.tx = []                         # bytes still to send
        self.meas = None                     # (kind, ready at mtime)
        self.result = None                   # (msb, lsb, crc) of the finished measurement
        self.log = []                        # what happened, for the test's report
        self.readings = 0                    # results sent completely
        self.nacked_reads = 0                # read addresses refused because the measurement was running
        # timing (in clock cycles of the simulator)
        self.last_scl_edge = None
        self.min_high = self.min_low = 1 << 60
        self.last_sda_change = 0
        self.min_setup = 1 << 60
        self.last_scl_fall = None
        self.min_hold = 1 << 60              # SCL falling edge -> the next change of SDA by the master
        self.errors = []

    # ---- the bus seen from the master's side
    def level(self, master_scl, master_sda):
        """(scl, sda) on the bus when the master drives these (1 = released)."""
        return master_scl, (master_sda and not self.sda_low)

    def update(self, master_scl, master_sda):
        """The master has written its port: follow the edges."""
        scl, sda = self.level(master_scl, master_sda)
        cyc = self.sim.cycle
        if sda != self.sda:
            if scl and self.scl:                 # SDA changes while SCL is high: START or STOP
                self.sda = sda
                if not sda:
                    self.start()
                else:
                    self.stop()
            else:
                self.sda = sda
                self.last_sda_change = cyc
                if self.last_scl_fall is not None and not scl:
                    self.min_hold = min(self.min_hold, cyc - self.last_scl_fall)
                    self.last_scl_fall = None
        if scl != self.scl:
            if self.last_scl_edge is not None:
                if scl:
                    self.min_low = min(self.min_low, cyc - self.last_scl_edge)
                else:
                    self.min_high = min(self.min_high, cyc - self.last_scl_edge)
            self.last_scl_edge = cyc
            self.scl = scl
            if scl:
                self.min_setup = min(self.min_setup, cyc - self.last_sda_change)
                self.rising()
            else:
                self.last_scl_fall = cyc
                self.falling()
            # the sensor changes SDA right after a falling edge of SCL
            self.sda = master_sda and not self.sda_low

    def start(self):
        self.state, self.bits, self.byte = "addr", 0, 0
        self.sda_low = False

    def stop(self):
        self.state = "idle"
        self.sda_low = False

    def rising(self):
        if self.state in ("addr", "cmd"):
            self.byte = (self.byte << 1) | (1 if self.sda else 0)
            self.bits += 1
        elif self.state == "tx_ack":                 # the master's acknowledge of a byte we sent
            self.master_ack = not self.sda

    def falling(self):
        if self.state in ("addr", "cmd") and self.bits == 8:
            self.got_byte()
        elif self.state == "ack":                    # our acknowledge clock is over
            self.sda_low = False
            if self.rw:
                self.state = "tx"
                self.bits = 0
                self.send_bit()
            else:
                self.state, self.bits, self.byte = "cmd", 0, 0
        elif self.state == "tx":
            self.bits += 1
            if self.bits == 8:
                self.sda_low = False
                self.state = "tx_ack"
                self.master_ack = False
            else:
                self.send_bit()
        elif self.state == "tx_ack":
            self.tx.pop(0)
            if not self.tx:
                self.readings += 1
                self.log.append(("sent", self.result))
                self.result = None
            if self.master_ack and self.tx:
                self.state, self.bits = "tx", 0
                self.send_bit()
            else:
                self.state = "done"
                self.sda_low = False

    def send_bit(self):
        self.sda_low = not (self.tx[0] & (0x80 >> self.bits))

    def got_byte(self):
        b = self.byte
        if self.state == "addr":
            if not self.present or (b >> 1) != ADDR:
                self.state = "done"
                return
            self.rw = b & 1
            if self.rw:
                now = self.sim.mtime
                if self.meas is None and self.result is None:
                    self.state = "done"                      # nothing to read
                    self.log.append(("read without measurement",))
                    return
                if self.meas is not None and now < self.meas[1]:
                    self.state = "done"                      # still measuring: no acknowledge
                    self.nacked_reads += 1
                    return
                if self.meas is not None:
                    self.finish()
                self.tx = list(self.result)
            self.ack()
        else:                                                # command
            if b in (0xf3, 0xf5):
                self.meas = ("t" if b == 0xf3 else "rh", self.sim.mtime + (T_MEAS_US if b == 0xf3 else RH_MEAS_US))
                self.result = None
                self.log.append(("measure", self.meas[0], self.sim.mtime))
                self.ack()
            elif b == 0xfe:
                self.log.append(("soft reset", self.sim.mtime))
                self.meas = self.result = None
                self.ack()
            else:
                self.log.append(("unsupported command", b))
                self.state = "done"

    def finish(self):
        kind = self.meas[0]
        w = raw_temp(self.temp) if kind == "t" else raw_rh(self.rh)
        msb, lsb = w >> 8, w & 0xff
        c = crc8([msb, lsb])
        if self.bad_crc:
            self.bad_crc -= 1
            c ^= 0x5a
        self.result = (msb, lsb, c)
        self.meas = None

    def ack(self):
        self.state = "ack"
        self.sda_low = True

    def timing_report(self, cycles_per_us):
        """The bus timing seen, in microseconds of the board."""
        return {"scl_high_us": self.min_high / cycles_per_us, "scl_low_us": self.min_low / cycles_per_us,
                "setup_us": self.min_setup / cycles_per_us, "hold_us": self.min_hold / cycles_per_us}
