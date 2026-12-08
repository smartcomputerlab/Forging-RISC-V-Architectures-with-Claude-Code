"""A model of the TFT LCD controller (ILI9341, 4-wire SPI, write only) for the simulators, written from the
controller's command set, independently of the firmware:

  0x01 software reset, 0x11 sleep out, 0x13 normal mode, 0x29 display on, 0x36 memory access control (MADCTL),
  0x3a pixel format (must be 0x55: 16 bits per pixel), 0x2a column address set, 0x2b page address set,
  0x2c memory write (then pixels, two bytes each, RGB565, high byte first). Other commands take their parameters
  and are otherwise ignored (power, gamma ...).

The frame is kept in logical coordinates (x = column address, y = page address, 320 x 240 with MADCTL MV = 1), as
the firmware means it. Bytes are fed with `byte(value, rs)` while the module's CS is active.

Also: `read_text` recognises characters drawn with the 8 x 16 font (firmware/font8x16.h) at any integer scale, and
`save_png` writes the frame as an image.
"""
import os
import re
import zlib
import struct

W, H = 320, 240
HERE = os.path.dirname(os.path.abspath(__file__))


class Ili9341:
    def __init__(self):
        self.frame = [[0] * W for _ in range(H)]
        self.cmd = None
        self.params = []
        self.x0, self.x1, self.y0, self.y1 = 0, W - 1, 0, H - 1
        self.x = self.y = 0
        self.hi = None                 # first byte of a pixel
        self.madctl = None
        self.colmod = None
        self.awake = self.on = False
        self.resets = 0
        self.pixels = 0                # pixels written
        self.errors = []
        self.log = []                  # commands seen, in order

    def byte(self, v, rs):
        if not rs:                     # a command
            self.cmd, self.params, self.hi = v, [], None
            self.log.append(v)
            if v == 0x01:
                self.resets += 1
                self.awake = self.on = False
            elif v == 0x11:
                self.awake = True
            elif v == 0x29:
                self.on = True
            elif v == 0x2c:
                self.x, self.y = self.x0, self.y0
            return
        if self.cmd == 0x2c:           # pixel data
            if self.hi is None:
                self.hi = v
                return
            c = (self.hi << 8) | v
            self.hi = None
            if not (0 <= self.x < W and 0 <= self.y < H):
                self.errors.append("pixel outside the panel at (%d, %d)" % (self.x, self.y))
            else:
                self.frame[self.y][self.x] = c
            self.pixels += 1
            self.x += 1
            if self.x > self.x1:
                self.x = self.x0
                self.y += 1
                if self.y > self.y1:
                    self.y = self.y0
            return
        self.params.append(v)
        p = self.params
        if self.cmd == 0x2a and len(p) == 4:
            self.x0, self.x1 = (p[0] << 8) | p[1], (p[2] << 8) | p[3]
            if not (self.x0 <= self.x1 < W):
                self.errors.append("bad column range %d..%d" % (self.x0, self.x1))
        elif self.cmd == 0x2b and len(p) == 4:
            self.y0, self.y1 = (p[0] << 8) | p[1], (p[2] << 8) | p[3]
            if not (self.y0 <= self.y1 < H):
                self.errors.append("bad page range %d..%d" % (self.y0, self.y1))
        elif self.cmd == 0x36 and len(p) == 1:
            self.madctl = v
        elif self.cmd == 0x3a and len(p) == 1:
            self.colmod = v

    def ready(self):
        """Everything needed to show pixels has been done: reset, sleep out, 16-bit pixels, display on."""
        return self.resets >= 1 and self.awake and self.on and self.colmod == 0x55 and self.madctl is not None


# ------------------------------------------------------------------------------------------------ text recognition

def load_font():
    """{character: 16 row bytes} from firmware/font8x16.h."""
    src = open(os.path.join(HERE, "..", "firmware", "font8x16.h")).read()
    rows = re.findall(r"\{ ((?:0x[0-9a-f]{2}, ){15}0x[0-9a-f]{2}) \}", src)
    assert len(rows) == 95, "font8x16.h: expected 95 characters"
    return {chr(32 + k): [int(b, 16) for b in r.split(", ")] for k, r in enumerate(rows)}


FONT = None


def read_char(frame, x, y, s):
    """The character drawn at (x, y) with scale s, or None. Pixels equal to the cell's top-left colour count as
    background (every glyph's first row is empty); every other pixel as ink."""
    global FONT
    if FONT is None:
        FONT = load_font()
    if x + 8 * s > W or y + 16 * s > H:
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
                return None                    # not a scaled glyph cell
        bits.append(b)
    for ch, g in FONT.items():
        if g == bits:
            return ch
    return None


def read_text(frame, x, y, s, n):
    """Up to n characters from (x, y) at scale s; stops at the first cell that is not a character. Trailing blank
    cells (they read as spaces) are dropped."""
    out = []
    for k in range(n):
        ch = read_char(frame, x + 8 * s * k, y, s)
        if ch is None:
            break
        out.append(ch)
    return "".join(out).rstrip(" ")


def colour_at(frame, x, y):
    return frame[y][x]


# ---------------------------------------------------------------------------------------------------------- PNG

def save_png(frame, path, zoom=2):
    """Writes the frame as an RGB PNG (no Pillow needed), each pixel zoom x zoom."""
    raw = bytearray()
    for row in frame:
        line = bytearray(b"\x00")
        for c in row:
            r = (c >> 11) & 31
            g = (c >> 5) & 63
            b = c & 31
            px = bytes(((r * 255 + 15) // 31, (g * 255 + 31) // 63, (b * 255 + 15) // 31))
            line += px * zoom
        raw += bytes(line) * zoom
    w, h = W * zoom, H * zoom

    def chunk(t, d):
        c = struct.pack(">I", len(d)) + t + d
        return c + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)

    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)
