#!/usr/bin/env python3
"""Build the receiver's flash file from the sender's: the same bitstream and MicroPython firmware, with the
embedded help text, lora.py and app.py replaced (each a NUL-terminated string in a fixed slot; the firmware
takes their length with strlen), then the MPY1 header's checksum recomputed.
    patch.py sender.bin help.txt lora.py app.py receiver.bin"""
import struct, sys

SLOTS = (("help", 0x2C830, 981), ("lora.py", 0x2CC14, 4044), ("app.py", 0x2DBE1, 9020))   # image offsets, bytes


def checksum(img):
    h = 0
    for (w,) in struct.iter_unpack("<I", img):
        h = ((h << 1) | (h >> 31)) & 0xFFFFFFFF ^ w
    return h


def main(src, helpf, lorapy, apppy, out):
    flash = bytearray(open(src, "rb").read())
    magic, n, s, la = struct.unpack_from("<4sIII", flash, 0x100000)
    assert magic == b"MPY1" and checksum(flash[0x100010:0x100010 + n]) == s, "not the sender's flash file"
    img = flash[0x100010:0x100010 + n]
    for (name, off, size), f in zip(SLOTS, (helpf, lorapy, apppy)):
        assert img[off + size] == 0 and img[off - 1] in (0, 0x80) and b"\0" not in img[off:off + size], name
        text = open(f, "rb").read()
        assert b"\0" not in text and len(text) <= size, "%s: %d bytes, the slot has %d" % (f, len(text), size)
        img[off:off + size] = text + bytes(size - len(text))
        print("%-8s %5d of %5d bytes" % (name, len(text), size))
    flash[0x100010:0x100010 + n] = img
    struct.pack_into("<4sIII", flash, 0x100000, magic, n, checksum(img), la)
    open(out, "wb").write(flash)
    print("%s: %d bytes, image %d bytes, checksum %08x (was %08x)" % (out, len(flash), n, checksum(img), s))


if __name__ == "__main__":
    main(*sys.argv[1:6])
