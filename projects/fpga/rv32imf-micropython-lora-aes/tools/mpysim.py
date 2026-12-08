#!/usr/bin/env python3
"""Instruction-level simulator of the MicroPython system (src/main/scala/rv32i/MpySoc.scala): the boot ROM at 0
(boot/boot.hex), 32 MiB of SDRAM at 0x80000000, the SPI flash (a model of the W25Q256JV's commands 0xAB and 0x03,
holding the combined file: bitstream, then the MicroPython image at 1 MiB), the UART with its receive FIFO, the
LCD (tools/lcdmodel.py), the SHT40 (tools/sht40model.py) and the SX1278 LoRa modem on its SPI port at 0x2C-0x34
(tools/sx1278model.py), on top of tools/rvsim.py (RV32IMF, CLINT, I/O).

It starts at the boot ROM, like the board: the ROM tests the SDRAM, copies MicroPython from the flash and jumps to
it. Used by tools/mpy_check.py; on its own:

    python3 tools/mpysim.py boot/boot.hex flash.bin          (then type on stdin: lines for the REPL)
"""
import collections
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import rvsim          # noqa: E402
import sht40model     # noqa: E402
import max44009model  # noqa: E402
import sx1278model    # noqa: E402

SDRAM_BASE, SDRAM_SIZE = 0x80000000, 32 << 20
ROM_SIZE = 4096


class Flash:
    """The SPI flash, at the level of the bytes on the SPI port (the FPGA's FLASH_* registers)."""

    def __init__(self, data):
        self.data = data
        self.selected = False
        self.cmd = None
        self.addr = 0
        self.n = 0
        self.reads = 0
        self.awake = False
        self.log = []

    def select(self, on):
        if on and not self.selected:
            self.cmd, self.n, self.addr = None, 0, 0
        self.selected = on

    def reset(self, on):
        pass

    def dio0(self):
        return 0

    def xfer(self, b):
        if not self.selected:
            return 0xFF
        if self.cmd is None:
            self.cmd = b
            self.log.append(b)
            if b == 0xAB:
                self.awake = True
            return 0xFF
        if self.cmd == 0x03:
            if self.n < 3:
                self.addr = (self.addr << 8) | b
                self.n += 1
                return 0xFF
            v = self.data[self.addr] if self.addr < len(self.data) else 0xFF
            self.addr += 1
            self.reads += 1
            return v
        return 0xFF


class MpySim(rvsim.Sim):
    def __init__(self, rom_words, flash_bytes, mtime_div=5):
        super().__init__([], mtime_div, 1, 4)
        self.mem = bytearray(SDRAM_SIZE)
        self.rom = bytearray(ROM_SIZE)
        for k, w in enumerate(rom_words):
            self.rom[4 * k:4 * k + 4] = w.to_bytes(4, "little")
        self.pc = 0
        self.flash = Flash(flash_bytes)
        self.lora_dev = self.flash              # the registers at 0x20-0x28 (FLASH_DATA, _STATUS, _CTRL)
        self.sht = sht40model.Sht40(self)
        self.light = max44009model.Max44009(self)
        self.i2c_dev = max44009model.I2cBus([self.sht, self.light])   # both on the same bus (the SHT40 first)
        self.radio = sx1278model.Sx1278(self)   # the SX1278 at LORA_DATA / _STATUS / _CTRL (0x2C, 0x30, 0x34)
        self.radio_rx = 0xFF
        self.radio_ctrl = 0
        self.rxq = collections.deque()          # the UART's receive FIFO (256 bytes in the hardware)
        self.rx_dropped = 0

    def receive(self, byte):
        if len(self.rxq) >= 256:
            self.rx_dropped += 1
        else:
            self.rxq.append(byte)
        self.rx_bytes += 1

    def load32(self, a):
        if a < ROM_SIZE:
            return int.from_bytes(self.rom[a & ~3:(a & ~3) + 4], "little")
        if SDRAM_BASE <= a < SDRAM_BASE + SDRAM_SIZE:
            o = a - SDRAM_BASE
            return int.from_bytes(self.mem[o & ~3:(o & ~3) + 4], "little")
        if a == rvsim.IO_BASE + 8:
            return 1 | (2 if self.rxq else 0)
        if a == rvsim.IO_BASE + 12:
            return self.rxq.popleft() if self.rxq else 0
        if a == rvsim.IO_BASE + 0x2C:
            return self.radio_rx
        if a == rvsim.IO_BASE + 0x30:                   # SPI byte done at once here; bit 1: DIO0
            return 1 | (self.radio.dio0() << 1)
        if a == rvsim.IO_BASE + 0x34:
            return self.radio_ctrl
        if rvsim.RAM_BASE <= a < rvsim.RAM_BASE + rvsim.RAM_SIZE:
            return 0
        return super().load32(a)

    def store(self, a, v, size):
        if a < ROM_SIZE:
            return                              # read-only
        if SDRAM_BASE <= a < SDRAM_BASE + SDRAM_SIZE:
            o = a - SDRAM_BASE
            self.mem[o:o + size] = (v & ((1 << (8 * size)) - 1)).to_bytes(size, "little")
            return
        if a == rvsim.IO_BASE + 0x2C:                   # one byte both ways (MISO pulled up: 0xFF)
            self.radio_rx = self.radio.xfer(v & 0xFF)
            return
        if a == rvsim.IO_BASE + 0x34:                   # bit 0 NSS active, bit 1 RESET active
            self.radio_ctrl = v & 3
            self.radio.reset(bool(v & 2))
            self.radio.select(bool(v & 1))
            return
        super().store(a, v, size)


def load(rom_hex, flash_file):
    words = [int(l, 16) for l in open(rom_hex) if l.strip()]
    return MpySim(words, open(flash_file, "rb").read())


if __name__ == "__main__":
    import threading
    s = load(sys.argv[1], sys.argv[2])
    lock = threading.Lock()

    def typing():
        for line in sys.stdin:
            for ch in line.rstrip("\n") + "\r":
                with lock:
                    s.receive(ord(ch))
    threading.Thread(target=typing, daemon=True).start()
    shown = 0
    while True:
        with lock:
            for _ in range(20000):
                s.step()
        out = "".join(s.uart)
        if len(out) > shown:
            sys.stdout.write(out[shown:])
            sys.stdout.flush()
            shown = len(out)
