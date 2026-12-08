"""A model of the LCD controller of the PMOD-LCD 0.96 inch (ST7735S, 4-wire SPI, write only, with a RESET pin) for
the simulators, written from the controller's command set, independently of the firmware:

  hardware reset (`hard_reset()`), 0x01 software reset, 0x11 sleep out, 0x21 display inversion on, 0x29 display on,
  0x36 memory access control (MADCTL), 0x3a pixel format (must be 0x05: 16 bits per pixel), 0x2a column address
  set, 0x2b row address set, 0x2c memory write (then pixels, two bytes each, RGB565, high byte first). Other commands
  take their parameters and are otherwise ignored (frame rate, power, gamma ...).

The panel shows 160 x 80 pixels of the controller's memory, from column 1 and row 26 in landscape (MADCTL 0x78 or
0xa8): the frame is kept in those panel coordinates, as the firmware means them; an address outside the panel is an
error. Bytes are fed with `byte(value, dc)` while the module's CS is active.

Also: `read_text` recognises characters drawn with the 8 x 16 font (firmware/font8x16.h) at any integer scale, and
`save_png` writes the frame as an image.
"""
import os
import re
import zlib
import struct

W, H = 160, 80
X_OFF, Y_OFF = 1, 26
HERE = os.path.dirname(os.path.abspath(__file__))


class St7735s:
    def __init__(self):
        self.frame = [[0] * W for _ in range(H)]
        self.hard_resets = 0
        self.inverted = False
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

    def hard_reset(self):
        """The RESET pin went low: everything back to the power-on state (the picture is gone)."""
        self.hard_resets += 1
        self.awake = self.on = self.inverted = False
        self.colmod = self.madctl = None
        self.cmd, self.params, self.hi = None, [], None
        self.frame = [[0] * W for _ in range(H)]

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
            elif v == 0x21:
                self.inverted = True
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
            self.x0, self.x1 = ((p[0] << 8) | p[1]) - X_OFF, ((p[2] << 8) | p[3]) - X_OFF
            if not (0 <= self.x0 <= self.x1 < W):
                self.errors.append("column range %d..%d outside the panel" % (self.x0 + X_OFF, self.x1 + X_OFF))
        elif self.cmd == 0x2b and len(p) == 4:
            self.y0, self.y1 = ((p[0] << 8) | p[1]) - Y_OFF, ((p[2] << 8) | p[3]) - Y_OFF
            if not (0 <= self.y0 <= self.y1 < H):
                self.errors.append("row range %d..%d outside the panel" % (self.y0 + Y_OFF, self.y1 + Y_OFF))
        elif self.cmd == 0x36 and len(p) == 1:
            self.madctl = v
        elif self.cmd == 0x3a and len(p) == 1:
            self.colmod = v

    def ready(self):
        """Everything needed to show pixels has been done since the last hardware reset: sleep out, 16-bit pixels,
        landscape orientation, inversion on (IPS panel), display on."""
        return (self.hard_resets >= 1 and self.awake and self.on and self.inverted and self.colmod == 0x05
                and self.madctl in (0x78, 0xa8))


# ------------------------------------------------------------------------------------------------ text recognition

def load_font():
    """{character: 16 row bytes} from firmware/font8x16.h."""
    src = open(os.path.join(HERE, "..", "micropython", "font8x16.h")).read()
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

def save_png(frame, path, zoom=4):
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
