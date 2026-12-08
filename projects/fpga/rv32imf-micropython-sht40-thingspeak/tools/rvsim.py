#!/usr/bin/env python3
"""Instruction-level simulator of the FreeRTOS system: RV32IMF + Zicsr, machine mode, the machine timer interrupt,
the CLINT (mtime / mtimecmp), the RGB LED register, the UART (transmitter and receiver, one-byte receive register as
in the hardware), the SPI port of the TFT LCD, the I2C port (register I2C at 0x1000001C) and the SPI port of the SX1278 LoRa modem (0x10000020-28), with the same memory map
as the FPGA system (IceSugarPro.scala). Written independently of the Chisel code. The LCD is the ST7735S model of
tools/lcdmodel.py, plugged into one of the four placements on P3 (see firmware/placements.h): it receives only the
bytes sent while that placement's CS is active. A device on the I2C bus (`i2c_dev`, e.g. tools/sht40model.py) sees
every write of the I2C register and can pull SDA low; without one, both lines read high (the pull-ups).

Time: one instruction = one clock cycle, except DIV, DIVU, REM and REMU, which take 33 more (as the core's divider),
and the LCD port: a byte takes 32 clock cycles on the SPI line and the port holds one more, so a write that would
have to wait for it moves the clock on instead. Load-use and branch bubbles of the pipeline are not counted, so
times come out a little short. mcycle reads this clock; mtime grows by MTIME_INC every MTIME_DIV clock cycles.

The test session and its checks are in tools/sht_check.py.
"""
import argparse
import math
import struct
import sys
from fractions import Fraction

import lcdmodel

RAM_BASE, RAM_SIZE = 0x80000000, 32 * 1024
IO_BASE = 0x10000000
MTIMECMP, MTIME = 0x02004000, 0x0200BFF8
M32 = 0xFFFFFFFF


def f2b(x):
    """A Python float (double), correctly rounded to binary32 (round to nearest, ties to even): its bit pattern.
    For one +, -, *, / or sqrt of two binary32 values, the double result rounded again to binary32 is the correctly
    rounded binary32 result (double has more than 2 * 24 + 2 bits)."""
    try:
        return struct.unpack("<I", struct.pack("<f", x))[0]
    except OverflowError:
        return 0xff800000 if x < 0 else 0x7f800000


def b2f(b):
    return struct.unpack("<f", struct.pack("<I", b & 0xffffffff))[0]


def frac_to_b(q):
    """An exact rational, rounded to the nearest binary32 (ties to even): its bit pattern."""
    if q == 0:
        return 0
    sign = 0x80000000 if q < 0 else 0
    q = abs(q)
    e = q.numerator.bit_length() - q.denominator.bit_length()
    if Fraction(2) ** e > q:
        e -= 1                                   # 2^e <= q < 2^(e+1)
    e = max(e, -126)
    if e > 127:
        return sign | 0x7f800000
    m = q / Fraction(2) ** (e - 23)              # significand scaled to 24 bits (fewer if subnormal)
    n = math.floor(m)
    rest = m - n
    if rest > Fraction(1, 2) or (rest == Fraction(1, 2) and n % 2 == 1):
        n += 1
    if n == 1 << 24:
        n >>= 1
        e += 1
        if e > 127:
            return sign | 0x7f800000
    if n < 1 << 23:                              # subnormal
        return sign | n
    return sign | ((e + 127) << 23) | (n - (1 << 23))


def is_nan(b):
    return (b & 0x7f800000) == 0x7f800000 and (b & 0x7fffff) != 0


CANON_NAN = 0x7fc00000


def sext(v, bits):
    v &= (1 << bits) - 1
    return v - (1 << bits) if v >> (bits - 1) else v


class Sim:
    def __init__(self, words, mtime_div, mtime_inc, place=3):
        self.mem = bytearray(RAM_SIZE)
        for k, w in enumerate(words):
            self.mem[4 * k:4 * k + 4] = w.to_bytes(4, "little")
        self.x = [0] * 32
        self.f = [0] * 32          # f0..f31 (binary32 bit patterns)
        self.fcsr = 0
        self.fp_wb = None          # an F instruction's result for x[rd]
        self.fp_count = 0          # F instructions executed
        self.pc = RAM_BASE
        self.mstatus_mie = self.mstatus_mpie = 0
        self.mie = self.mtvec = self.mscratch = self.mepc = self.mcause = self.mtval = 0
        self.cycle = self.instret = 0
        self.mtime, self.mtimecmp = 0, (1 << 64) - 1
        self.div, self.inc, self.sub = mtime_div, mtime_inc, 0
        self.led = 0
        self.uart = []
        self.lora_dev = None            # the SX1278 on the SPI (tools/sx1278model.py), or nothing
        self.lora_rx = 0xff
        self.lora_ctrl = 0
        self.rx_full, self.rx_data, self.rx_at = 0, 0, 0
        self.overruns, self.rx_bytes, self.rx_wait_max = 0, 0, 0
        self.led_log = []          # (cycle, mtime, new value)
        self.interrupts = 0
        self.lcd = lcdmodel.St7735s()
        self.place = place         # where the module really is: 1 to 4
        self.lcd_ctrl = 0
        self.lcd_bytes = [0] * 32       # bytes sent per placement
        self.lcd_free = 0               # clock cycle at which the SPI line has sent everything
        self.i2c_out = 3                # I2C register: SCL, SDA released
        self.i2c_dev = None             # a device on the I2C bus (tools/sht40model.py), or nothing (pull-ups only)

    # ---- memory and I/O
    def load32(self, a):
        if RAM_BASE <= a < RAM_BASE + RAM_SIZE:
            o = a - RAM_BASE
            return int.from_bytes(self.mem[o & ~3:(o & ~3) + 4], "little")
        if a & ~63 == IO_BASE:
            r = a & 63
            if r == 0: return self.led
            if r == 8: return 1 | (self.rx_full << 1)   # transmitter always ready
            if r == 0x14: return self.lcd_ctrl
            if r == 0x18: return 3                        # LCD port: can take a byte, idle
            if r == 0x20: return self.lora_rx                 # LoRa SPI: the byte received last
            if r == 0x24:                                     # LoRa: SPI transfer done (at once here), DIO0
                return 1 | ((self.lora_dev.dio0() if self.lora_dev else 0) << 1)
            if r == 0x28: return self.lora_ctrl
            if r == 0x1c:                                 # I2C: bits 1:0 as written, bits 3:2 the bus levels
                scl, sda = self.i2c_dev.level(self.i2c_out & 1, (self.i2c_out >> 1) & 1) if self.i2c_dev else \
                    (self.i2c_out & 1, (self.i2c_out >> 1) & 1)
                return self.i2c_out | (scl << 2) | (int(sda) << 3)
            if r == 12:
                if self.rx_full:
                    self.rx_wait_max = max(self.rx_wait_max, self.cycle - self.rx_at)
                self.rx_full = 0
                return self.rx_data
            return 0
        if a == MTIMECMP: return self.mtimecmp & M32
        if a == MTIMECMP + 4: return self.mtimecmp >> 32
        if a == MTIME: return self.mtime & M32
        if a == MTIME + 4: return (self.mtime >> 32) & M32
        return 0

    def store(self, a, v, size):
        if RAM_BASE <= a < RAM_BASE + RAM_SIZE:
            o = a - RAM_BASE
            self.mem[o:o + size] = (v & ((1 << (8 * size)) - 1)).to_bytes(size, "little")
            return
        assert size == 4, "only word stores to I/O"
        if a == IO_BASE:
            if (v & 7) != self.led:
                self.led_log.append((self.cycle, self.mtime, v & 7))
            self.led = v & 7
        elif a == IO_BASE + 4:
            self.uart.append(chr(v & 0xff))
        elif a == IO_BASE + 0x10:
            self.advance(self.lcd_free - 32 - self.cycle)     # the holding register is still full: wait
            self.lcd_free = max(self.cycle, self.lcd_free) + 32
            p = (self.lcd_ctrl >> 2) & 3
            self.lcd_bytes[p] += 1
            if (self.lcd_ctrl & 1) and p == self.place - 1:   # CS of the real placement active
                self.lcd.byte(v & 0xff, (v >> 8) & 1)
            elif p == (self.place - 1) ^ 1:                   # the twin placement: its SCK is our RESET
                self.lcd.hard_reset()
        elif a == IO_BASE + 0x14:
            self.advance(self.lcd_free - self.cycle)          # the firmware waits for idle before changing CS
            self.lcd_ctrl = v & 15
            if (v & 2) and ((v >> 2) & 3) == self.place - 1:  # RESET of the real placement active
                self.lcd.hard_reset()
        elif a == IO_BASE + 0x20:                         # LoRa SPI: one byte both ways (MISO pulled up: 0xFF)
            self.advance(8 * 2 * 4)                           # 8 bits at clock / 8
            self.lora_rx = self.lora_dev.xfer(v & 0xff) if self.lora_dev else 0xff
        elif a == IO_BASE + 0x28:                         # LoRa: bit 0 NSS active, bit 1 RESET active
            self.lora_ctrl = v & 3
            if self.lora_dev:
                self.lora_dev.reset(bool(v & 2))
                self.lora_dev.select(bool(v & 1))
        elif a == IO_BASE + 0x1c:
            self.i2c_out = v & 3
            if self.i2c_dev:
                self.i2c_dev.update(v & 1, (v >> 1) & 1)
        elif a == MTIMECMP: self.mtimecmp = (self.mtimecmp & ~M32) | v
        elif a == MTIMECMP + 4: self.mtimecmp = (self.mtimecmp & M32) | (v << 32)
        elif a == MTIME: self.mtime = (self.mtime & ~M32) | v
        elif a == MTIME + 4: self.mtime = (self.mtime & M32) | (v << 32)

    def advance(self, n):
        """n more clock cycles without an instruction (waiting for the divider or the LCD port)."""
        if n <= 0:
            return
        self.cycle += n
        self.sub += n
        self.mtime += self.inc * (self.sub // self.div)
        self.sub %= self.div

    def receive(self, byte):
        """A byte has arrived on the serial line (its stop bit is complete)."""
        if self.rx_full:
            self.overruns += 1
        self.rx_full, self.rx_data, self.rx_at = 1, byte, self.cycle
        self.rx_bytes += 1

    # ---- CSRs
    def csr_read(self, n):
        return {0x300: (1 << 31) | (3 << 13) | (3 << 11) | (self.mstatus_mpie << 7) | (self.mstatus_mie << 3),
                0x301: 0x40001120,
                0x304: self.mie, 0x305: self.mtvec, 0x340: self.mscratch, 0x341: self.mepc, 0x342: self.mcause,
                0x343: self.mtval, 0x344: 0x80 if self.mtime >= self.mtimecmp else 0,
                0x001: self.fcsr & 0x1f, 0x002: (self.fcsr >> 5) & 7, 0x003: self.fcsr & 0xff,
                0xb00: self.cycle & M32, 0xb80: self.cycle >> 32, 0xc00: self.cycle & M32, 0xc80: self.cycle >> 32,
                0xb02: self.instret & M32, 0xb82: self.instret >> 32, 0xc02: self.instret & M32,
                0xc82: self.instret >> 32, 0xf11: 0, 0xf12: 0, 0xf13: 0, 0xf14: 0, 0x310: 0}[n]

    def csr_write(self, n, v):
        if n == 0x300: self.mstatus_mie, self.mstatus_mpie = (v >> 3) & 1, (v >> 7) & 1
        elif n == 0x304: self.mie = v & 0x888
        elif n == 0x305: self.mtvec = v & ~3
        elif n == 0x340: self.mscratch = v
        elif n == 0x341: self.mepc = v & ~3
        elif n == 0x342: self.mcause = v
        elif n == 0x343: self.mtval = v
        elif n == 0x001: self.fcsr = (self.fcsr & ~0x1f) | (v & 0x1f)
        elif n == 0x002: self.fcsr = (self.fcsr & 0x1f) | ((v & 7) << 5)
        elif n == 0x003: self.fcsr = v & 0xff

    def trap(self, cause, tval, intr=False):
        self.mepc = self.pc
        self.mcause = (0x80000000 | cause) if intr else cause
        self.mtval = tval
        self.mstatus_mpie, self.mstatus_mie = self.mstatus_mie, 0
        self.pc = self.mtvec

    # ---- the OP-FP instructions (single precision). Only round to nearest is used by the firmware for arithmetic;
    # FCVT.W[U].S honours its rounding mode (the compiler uses RTZ for (int) casts). fflags are not computed.
    def fp_op(self, i, rd, f3, rs1, rs2, f7, a):
        self.fp_count += 1
        fa, fb = self.f[rs1], self.f[rs2]
        va, vb = b2f(fa), b2f(fb)
        rm = f3 if f3 != 7 else (self.fcsr >> 5) & 7

        def arith(r):
            return CANON_NAN if r != r else f2b(r)
        if f7 in (0x00, 0x04, 0x08, 0x0c):
            if f7 == 0x0c and vb == 0.0:
                r = float("nan") if va == 0.0 or va != va else math.copysign(math.inf, va) * math.copysign(1.0, vb)
            elif f7 == 0x08 and (math.isinf(va) or math.isinf(vb)) and (va == 0.0 or vb == 0.0):
                r = float("nan")
            else:
                r = {0x00: lambda: va + vb, 0x04: lambda: va - vb, 0x08: lambda: va * vb, 0x0c: lambda: va / vb}[f7]()
            self.f[rd] = arith(r)
        elif f7 == 0x2c:                                           # FSQRT
            self.f[rd] = arith(math.sqrt(va) if va >= 0 else float("nan"))
        elif f7 == 0x10:                                           # FSGNJ, FSGNJN, FSGNJX
            sb = fb & 0x80000000
            sign = sb if f3 == 0 else (sb ^ 0x80000000) if f3 == 1 else (fa ^ fb) & 0x80000000
            self.f[rd] = (fa & 0x7fffffff) | sign
        elif f7 == 0x14:                                           # FMIN, FMAX
            if is_nan(fa) and is_nan(fb): self.f[rd] = CANON_NAN
            elif is_nan(fa): self.f[rd] = fb
            elif is_nan(fb): self.f[rd] = fa
            elif va == vb: self.f[rd] = (fa | fb) if f3 == 0 else (fa & fb)   # -0 < +0
            else: self.f[rd] = fa if ((va < vb) == (f3 == 0)) else fb
        elif f7 == 0x50:                                           # FLE, FLT, FEQ
            self.fp_wb = 0 if (is_nan(fa) or is_nan(fb)) else int([va <= vb, va < vb, va == vb][f3])
        elif f7 == 0x60:                                           # FCVT.W.S, FCVT.WU.S
            unsigned = rs2 == 1
            if is_nan(fa): v = (1 << 32) - 1 if unsigned else (1 << 31) - 1
            elif math.isinf(va): v = ((1 << 32) - 1 if va > 0 else 0) if unsigned else ((1 << 31) - 1 if va > 0 else -(1 << 31))
            else:
                q = Fraction(va)
                fl = math.floor(q)
                if rm == 1: n = math.trunc(q)                           # RTZ
                elif rm == 2: n = fl                                    # RDN
                elif rm == 3: n = math.ceil(q)                          # RUP
                elif rm == 4: n = fl + 1 if q - fl >= Fraction(1, 2) else fl if q >= 0 else (math.ceil(q) - 1 if math.ceil(q) - q >= Fraction(1, 2) else math.ceil(q))
                else: n = fl + 1 if (q - fl > Fraction(1, 2) or (q - fl == Fraction(1, 2) and fl % 2 == 1)) else fl
                lo, hi = (0, (1 << 32) - 1) if unsigned else (-(1 << 31), (1 << 31) - 1)
                v = min(max(n, lo), hi)
            self.fp_wb = v & M32
        elif f7 == 0x68:                                           # FCVT.S.W, FCVT.S.WU
            n = a if rs2 == 1 else sext(a, 32)
            self.f[rd] = frac_to_b(Fraction(n))
        elif f7 == 0x70 and f3 == 0:                               # FMV.X.W
            self.fp_wb = fa
        elif f7 == 0x70 and f3 == 1:                               # FCLASS
            e, m, sgn = (fa >> 23) & 0xff, fa & 0x7fffff, fa >> 31
            if e == 0xff and m: c = 9 if m & 0x400000 else 8
            elif e == 0xff: c = 0 if sgn else 7
            elif e == 0 and m == 0: c = 3 if sgn else 4
            elif e == 0: c = 2 if sgn else 5
            else: c = 1 if sgn else 6
            self.fp_wb = 1 << c
        elif f7 == 0x78:                                           # FMV.W.X
            self.f[rd] = a & M32
        else:
            raise RuntimeError("unsupported OP-FP instruction %08x at %08x" % (i, self.pc))

    # ---- one instruction
    def step(self):
        self.cycle += 1
        self.sub += 1
        if self.sub == self.div:
            self.sub = 0
            self.mtime += self.inc
        if self.mstatus_mie and (self.mie & 0x80) and self.mtime >= self.mtimecmp:
            self.interrupts += 1
            self.trap(7, 0, intr=True)
            return
        x, pc = self.x, self.pc
        i = self.load32(pc)
        op, rd, f3 = i & 0x7f, (i >> 7) & 31, (i >> 12) & 7
        rs1, rs2, f7 = (i >> 15) & 31, (i >> 20) & 31, i >> 25
        a, b = x[rs1], x[rs2]
        nxt = (pc + 4) & M32
        wb = None
        if op == 0x37: wb = i & 0xFFFFF000
        elif op == 0x17: wb = (pc + (i & 0xFFFFF000)) & M32
        elif op == 0x6f:
            off = sext(((i >> 31) << 20) | (((i >> 12) & 0xff) << 12) | (((i >> 20) & 1) << 11) | (((i >> 21) & 0x3ff) << 1), 21)
            wb, nxt = nxt, (pc + off) & M32
        elif op == 0x67:
            wb, nxt = nxt, (a + sext(i >> 20, 12)) & M32 & ~1
        elif op == 0x63:
            off = sext(((i >> 31) << 12) | (((i >> 7) & 1) << 11) | (((i >> 25) & 0x3f) << 5) | (((i >> 8) & 0xf) << 1), 13)
            sa, sb = sext(a, 32), sext(b, 32)
            t = [a == b, a != b, None, None, sa < sb, sa >= sb, a < b, a >= b][f3]
            if t: nxt = (pc + off) & M32
        elif op == 0x03:
            ad = (a + sext(i >> 20, 12)) & M32
            w = self.load32(ad); sh = 8 * (ad & 3)
            wb = [sext(w >> sh, 8) & M32, sext(w >> sh, 16) & M32, w, None, (w >> sh) & 0xff, (w >> sh) & 0xffff][f3]
        elif op == 0x23:
            ad = (a + sext(((i >> 25) << 5) | ((i >> 7) & 31), 12)) & M32
            self.store(ad, b, [1, 2, 4][f3])
        elif op == 0x13:
            imm = sext(i >> 20, 12) & M32; sh = rs2
            wb = [(a + imm) & M32, (a << sh) & M32, int(sext(a, 32) < sext(imm, 32)), int(a < imm), a ^ imm,
                  (sext(a, 32) >> sh) & M32 if f7 == 0x20 else a >> sh, a | imm, a & imm][f3]
        elif op == 0x33 and f7 == 1:
            sa, sb = sext(a, 32), sext(b, 32)
            if f3 >= 4: self.advance(33)                     # the sequential divider
            if f3 == 0: wb = (sa * sb) & M32
            elif f3 == 1: wb = ((sa * sb) >> 32) & M32
            elif f3 == 2: wb = ((sa * b) >> 32) & M32
            elif f3 == 3: wb = ((a * b) >> 32) & M32
            elif f3 == 4: wb = M32 if b == 0 else (a if (sa == -2**31 and sb == -1) else int(sa / sb) & M32)
            elif f3 == 5: wb = M32 if b == 0 else a // b
            elif f3 == 6: wb = a if b == 0 else (0 if (sa == -2**31 and sb == -1) else (sa - sb * int(sa / sb)) & M32)
            else: wb = a if b == 0 else a % b
        elif op == 0x33:
            sh = b & 31
            wb = [((a - b) if f7 else (a + b)) & M32, (a << sh) & M32, int(sext(a, 32) < sext(b, 32)), int(a < b),
                  a ^ b, (sext(a, 32) >> sh) & M32 if f7 else a >> sh, a | b, a & b][f3]
        elif op == 0x07 and f3 == 2:                               # FLW
            ad = (a + sext(i >> 20, 12)) & M32
            self.f[rd] = self.load32(ad)
        elif op == 0x27 and f3 == 2:                               # FSW
            ad = (a + sext(((i >> 25) << 5) | ((i >> 7) & 31), 12)) & M32
            self.store(ad, self.f[rs2], 4)
        elif op in (0x43, 0x47, 0x4b, 0x4f):                       # FMADD, FMSUB, FNMSUB, FNMADD (exact, one rounding)
            fa, fb, fc = self.f[rs1], self.f[rs2], self.f[(i >> 27) & 31]
            if is_nan(fa) or is_nan(fb) or is_nan(fc) or any((v & 0x7fffffff) == 0x7f800000 for v in (fa, fb, fc)):
                va, vb, vc = b2f(fa), b2f(fb), b2f(fc)
                pr = va * vb
                r = {0x43: pr + vc, 0x47: pr - vc, 0x4b: -pr + vc, 0x4f: -pr - vc}[op]
                self.f[rd] = CANON_NAN if r != r else f2b(r)
            else:
                qa, qb, qc = Fraction(b2f(fa)), Fraction(b2f(fb)), Fraction(b2f(fc))
                pr = qa * qb
                q = {0x43: pr + qc, 0x47: pr - qc, 0x4b: -pr + qc, 0x4f: -pr - qc}[op]
                self.f[rd] = frac_to_b(q)
        elif op == 0x53:
            self.fp_op(i, rd, f3, rs1, rs2, f7, a)
        # no A extension: opcode 0x2f (LR/SC/AMO) falls through to "illegal instruction", as in the hardware
        elif op == 0x0f: pass
        elif op == 0x73:
            if f3 == 0:
                if i == 0x73: self.trap(11, 0); return
                if i == 0x30200073:
                    self.mstatus_mie, self.mstatus_mpie = self.mstatus_mpie, 1
                    nxt = self.mepc
                elif i != 0x10500073: raise RuntimeError("unsupported SYSTEM %08x at %08x" % (i, pc))
            else:
                n = i >> 20
                src = rs1 if f3 & 4 else a
                old = self.csr_read(n)
                if (f3 & 3) == 1 or rs1 != 0:
                    self.csr_write(n, [None, src, old | src, old & ~src & M32][f3 & 3])
                wb = old
        else:
            raise RuntimeError("illegal instruction %08x at %08x" % (i, pc))
        if self.fp_wb is not None:
            wb, self.fp_wb = self.fp_wb, None
        if wb is not None and rd != 0:
            x[rd] = wb & M32
        self.instret += 1
        self.pc = nxt


def main():
    print("tools/rvsim.py is the simulator; to run the SHT40 firmware on it with the sensor and LCD models and check "
          "it, use tools/sht_check.py")
    sys.exit(2)


if __name__ == "__main__":
    main()
