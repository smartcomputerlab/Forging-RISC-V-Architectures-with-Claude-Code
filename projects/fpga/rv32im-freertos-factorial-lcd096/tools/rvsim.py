#!/usr/bin/env python3
"""Instruction-level simulator of the FreeRTOS system: RV32IM + Zicsr, machine mode, the machine timer interrupt,
the CLINT (mtime / mtimecmp), the RGB LED register, the UART (transmitter and receiver, one-byte receive register as
in the hardware) and the SPI port of the TFT LCD, with the same memory map as the FPGA system (IceSugarPro.scala).
Written independently of the Chisel code. The LCD is the ST7735S model of tools/lcdmodel.py, plugged into one of
the four placements on P3 (--place, see firmware/placements.h): it receives only the bytes sent while that
placement's CS is active; its RESET pin follows LCD_CTRL bit 1 while its placement is selected, and gets a reset
whenever bytes are sent to the other orientation of the same spot (whose SCK pin is this placement's RESET).

Time: one instruction = one clock cycle, except DIV, DIVU, REM and REMU, which take 33 more (as the core's divider),
and the LCD port: a byte takes 32 clock cycles on the SPI line and the port holds one more, so a write that would
have to wait for it moves the clock on instead (as the firmware's polling loop would spend those cycles). Load-use and
branch bubbles of the pipeline are not counted, so times come out a little short. mcycle reads this clock; mtime
grows by MTIME_INC every MTIME_DIV clock cycles.

    python3 tools/rvsim.py firmware/freertos.hex [--place 1..4] [--png DIR] [--div D]

types the test session of tools/fact_check.py (one character every 20 ms, each line after the prompt), and checks
the terminal output (n! exactly, from Python's math.factorial) and, after each line, what the LCD shows (read back
from its pixels). --png DIR saves the LCD frame after each line as DIR/lcd_NN.png.
"""
import argparse
import sys

import fact_check
import lcdmodel

RAM_BASE, RAM_SIZE = 0x80000000, 32 * 1024
IO_BASE = 0x10000000
MTIMECMP, MTIME = 0x02004000, 0x0200BFF8
M32 = 0xFFFFFFFF


def sext(v, bits):
    v &= (1 << bits) - 1
    return v - (1 << bits) if v >> (bits - 1) else v


class Sim:
    def __init__(self, words, mtime_div, mtime_inc, place=3):
        self.mem = bytearray(RAM_SIZE)
        for k, w in enumerate(words):
            self.mem[4 * k:4 * k + 4] = w.to_bytes(4, "little")
        self.x = [0] * 32
        self.pc = RAM_BASE
        self.mstatus_mie = self.mstatus_mpie = 0
        self.mie = self.mtvec = self.mscratch = self.mepc = self.mcause = self.mtval = 0
        self.cycle = self.instret = 0
        self.mtime, self.mtimecmp = 0, (1 << 64) - 1
        self.div, self.inc, self.sub = mtime_div, mtime_inc, 0
        self.led = 0
        self.uart = []
        self.rx_full, self.rx_data, self.rx_at = 0, 0, 0
        self.overruns, self.rx_bytes, self.rx_wait_max = 0, 0, 0
        self.led_log = []          # (cycle, mtime, new value)
        self.interrupts = 0
        self.lcd = lcdmodel.St7735s()
        self.place = place         # where the module really is: 1 to 4
        self.lcd_ctrl = 0
        self.lcd_bytes = [0] * 32       # bytes sent per placement
        self.lcd_free = 0               # clock cycle at which the SPI line has sent everything

    # ---- memory and I/O
    def load32(self, a):
        if RAM_BASE <= a < RAM_BASE + RAM_SIZE:
            o = a - RAM_BASE
            return int.from_bytes(self.mem[o & ~3:(o & ~3) + 4], "little")
        if a & ~31 == IO_BASE:
            r = a & 31
            if r == 0: return self.led
            if r == 8: return 1 | (self.rx_full << 1)   # transmitter always ready
            if r == 0x14: return self.lcd_ctrl
            if r == 0x18: return 3                        # LCD port: can take a byte, idle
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
        return {0x300: (3 << 11) | (self.mstatus_mpie << 7) | (self.mstatus_mie << 3), 0x301: 0x40001100,
                0x304: self.mie, 0x305: self.mtvec, 0x340: self.mscratch, 0x341: self.mepc, 0x342: self.mcause,
                0x343: self.mtval, 0x344: 0x80 if self.mtime >= self.mtimecmp else 0,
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

    def trap(self, cause, tval, intr=False):
        self.mepc = self.pc
        self.mcause = (0x80000000 | cause) if intr else cause
        self.mtval = tval
        self.mstatus_mpie, self.mstatus_mie = self.mstatus_mie, 0
        self.pc = self.mtvec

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
        if wb is not None and rd != 0:
            x[rd] = wb & M32
        self.instret += 1
        self.pc = nxt


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("hex")
    ap.add_argument("--place", type=int, choices=range(1, 5), default=fact_check.DEFAULT_PLACE,
                    help="where the LCD module is (1 to 4; the firmware starts at %d)" % fact_check.DEFAULT_PLACE)
    ap.add_argument("--png", help="directory for the LCD frames (PNG)")
    ap.add_argument("--div", type=int, default=5, help="instructions per mtime step (25 on the board at 25 MHz)")
    ap.add_argument("--inc", type=int, default=1, help="mtime increment per step (1 on the board)")
    ap.add_argument("--limit", type=float, default=2000.0, help="give up after this much mtime, in board seconds")
    args = ap.parse_args()
    words = [int(l, 16) for l in open(args.hex) if l.strip()]
    s = Sim(words, args.div, args.inc, args.place)
    session = fact_check.session_for(args.place)
    t_limit = int(args.limit * 1e6)
    out = lambda: "".join(s.uart)
    problems = []

    def run_until(cond):
        while not cond():
            if s.mtime >= t_limit:
                raise SystemExit("FAIL: time limit reached; UART so far:\n" + out())
            for _ in range(1000):
                s.step()

    def prompts():
        return fact_check.count_prompts(out())

    def look(k, want, label):
        bad = s.lcd.errors[:] + ([] if want is None else fact_check.check_lcd(s.lcd.frame, want))
        s.lcd.errors.clear()
        sent = sum(s.lcd_bytes)
        print("  LCD after %-12s %s  (%d bytes sent over SPI)"
              % (label, "not checked" if want is None else ("ok" if not bad else "WRONG"), sent))
        for b in bad:
            problems.append("LCD after %s: %s" % (label, b))
        s.lcd_bytes[:] = [0] * 32
        if args.png:
            lcdmodel.save_png(s.lcd.frame, "%s/lcd_%02d.png" % (args.png, k))

    run_until(lambda: prompts() >= 1)                                  # banner, display started, first prompt
    if args.place == fact_check.DEFAULT_PLACE:
        if not s.lcd.ready():
            problems.append("LCD not set up at start-up")
        look(99, ("welcome", str(args.place), False), "start-up")
    gap = 20000                                                        # 20 ms between two characters
    typed = 0
    for k, (line, _, want) in enumerate(session):
        if line == "WAIT":                                             # the search reaches the real placement
            run_until(lambda: s.lcd.ready() and not fact_check.check_lcd(s.lcd.frame, want))
            t = s.mtime + 500000                                       # the user reads it (0.5 s)
            run_until(lambda: s.mtime >= t)
            look(k, want, "search")
            continue
        for ch in line:
            t = s.mtime + gap
            run_until(lambda: s.mtime >= t)
            s.receive(ord(ch))
        typed += 1
        run_until(lambda: prompts() >= typed + 1)
        if line.strip() == "pos %d" % args.place and not s.lcd.ready():
            problems.append("LCD not set up after %r: hardware resets %d, awake %s, on %s, inverted %s, pixel format %s, "
                            "MADCTL %s" % (line.strip(), s.lcd.hard_resets, s.lcd.awake, s.lcd.on, s.lcd.inverted,
                                           s.lcd.colmod, s.lcd.madctl))
        look(k, want, repr(line.strip()))
        if s.led == 7:
            problems.append("fault: all LED colours on")
            break
    for _ in range(200000):                                            # anything more must not come
        s.step()

    uart = out()
    shown = uart if len(uart) < 6000 else uart[:6000] + "..."
    print("UART:\n" + shown.replace("\r\n", "\n").replace("\r", "\\r").replace("\b", "<BS>"))
    print("%d instructions, %d timer interrupts, %d received bytes, %d overruns, MADCTL 0x%02x"
          % (s.cycle, s.interrupts, s.rx_bytes, s.overruns, s.lcd.madctl or 0))
    ok, report = fact_check.check_terminal(uart, args.place)
    if s.overruns:
        ok = False
        report.append("FAIL: %d received bytes were overwritten before the firmware read them" % s.overruns)
    if s.lcd.madctl not in (0x78, 0xa8):
        ok = False
        report.append("FAIL: MADCTL 0x%02x at the end, expected a landscape setting" % (s.lcd.madctl or 0))
    for p in problems:
        ok = False
        report.append("FAIL: " + p)
    print("\n".join(report))
    print("PASS" if ok else "FAIL")
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
