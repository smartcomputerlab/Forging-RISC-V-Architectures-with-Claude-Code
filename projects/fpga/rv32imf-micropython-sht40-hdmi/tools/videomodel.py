"""Model of the HDMI video (src/main/scala/rv32i/Hdmi.scala, the registers at 0x20000000) for the simulator: the
framebuffer (320 x 180 pixels of 4 bits, 8 a word, write-only), the 16-colour palette, VID_CTRL, VID_FRAMES (one
frame per 1/60 s of the simulated time), VID_INFO, VID_MODE. Reads the text back from the pixels (the 8 x 16 font,
any scale) and writes the screen as a PNG, as the monitor shows it (1280 x 720: each pixel 4 x 4)."""
import struct
import zlib

import lcdmodel

BASE = 0x20000000
FB_W, FB_H = 320, 180
WORDS = FB_W * FB_H // 8
SCREEN = (1280, 720)
DEFAULT = [0x000000, 0x0000aa, 0x00aa00, 0x00aaaa, 0xaa0000, 0xaa00aa, 0xaa5500, 0xaaaaaa,
           0x555555, 0x5555ff, 0x55ff55, 0x55ffff, 0xff5555, 0xff55ff, 0xffff55, 0xffffff]


class Video:
    def __init__(self, mtime):
        self.words = [0] * WORDS
        self.palette = list(DEFAULT)
        self.on = False
        self.mtime = mtime              # function: the simulated time in microseconds
        self.writes = 0

    def frames(self):
        return self.mtime() * 60 // 1000000

    def load32(self, off):
        if 0x8000 <= off < 0x8040:
            return self.palette[(off - 0x8000) // 4]
        if off == 0x8040:
            in_blank = (self.mtime() * 60 % 1000000) >= 1000000 * 720 // 750
            return int(self.on) | (2 if in_blank else 0)
        if off == 0x8044:
            return self.frames() & 0xFFFFFFFF
        if off == 0x8048:
            return FB_W | (FB_H << 16)
        if off == 0x804C:
            return SCREEN[0] | (SCREEN[1] << 16)
        return 0                         # the framebuffer cannot be read

    def store(self, off, v, size):
        if off < 0x8000:
            assert size == 4 and off % 4 == 0, "framebuffer: whole words only (offset 0x%x, %d bytes)" % (off, size)
            if off // 4 < WORDS:
                self.words[off // 4] = v & 0xFFFFFFFF
                self.writes += 1
        elif 0x8000 <= off < 0x8040:
            self.palette[(off - 0x8000) // 4] = v & 0xFFFFFF
        elif off == 0x8040:
            self.on = bool(v & 1)

    def frame(self):
        """the colour numbers, 180 rows of 320"""
        return [[(self.words[y * 40 + x // 8] >> (4 * (x % 8))) & 15 for x in range(FB_W)] for y in range(FB_H)]

    def rgb(self):
        """what the screen shows (black when off), 180 rows of 320 RGB values"""
        if not self.on:
            return [[0] * FB_W for _ in range(FB_H)]
        return [[self.palette[c] for c in row] for row in self.frame()]


def read_char(frame, x, y, s):
    """the character at (x, y) drawn with scale s, or None (as lcdmodel.read_char, on any frame)"""
    if lcdmodel.FONT is None:
        lcdmodel.FONT = lcdmodel.load_font()
    if x < 0 or y < 0 or x + 8 * s > len(frame[0]) or y + 16 * s > len(frame):
        return None
    bg = frame[y][x]
    bits = []
    for r in range(16):
        b = 0
        for c in range(8):
            px = [frame[y + r * s + i][x + c * s + j] != bg for i in range(s) for j in range(s)]
            if all(px):
                b |= 0x80 >> c
            elif any(px):
                return None
        bits.append(b)
    for ch, g in lcdmodel.FONT.items():
        if g == bits:
            return ch
    return None


def read_text(frame, x, y, s, n):
    """n cells from (x, y) at scale s, stripped; stops at a cell that is not a character"""
    out = []
    for k in range(n):
        ch = read_char(frame, x + 8 * s * k, y, s)
        if ch is None:
            break
        out.append(ch)
    return "".join(out).strip(" ")


def save_png(rgb, path, zoom=4):
    """the frame (rows of 0xRRGGBB) as a PNG, each pixel zoom x zoom (4: the 1280 x 720 of the screen)"""
    raw = bytearray()
    for row in rgb:
        line = bytearray(b"\x00")
        for c in row:
            line += bytes(((c >> 16) & 255, (c >> 8) & 255, c & 255)) * zoom
        raw += bytes(line) * zoom
    w, h = len(rgb[0]) * zoom, len(rgb) * zoom

    def chunk(t, d):
        c = struct.pack(">I", len(d)) + t + d
        return c + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)

    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)
