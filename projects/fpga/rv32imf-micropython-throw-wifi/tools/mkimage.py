#!/usr/bin/env python3
"""The MicroPython image and the combined flash file.

    mkimage.py firmware.bin mpy.img
        mpy.img = header (magic "MPY1", length, checksum, load / entry address 0x80000000) + firmware.bin padded to a
        multiple of 4; checksum: c = rotl(c, 1) ^ word over all the words (what the boot ROM checks)

    mkimage.py --combine bitstream.bit mpy.img out.bin
        out.bin = the bitstream, padded with 0xFF up to 1 MiB, then mpy.img: one file for the whole flash (the
        FPGA reads the bitstream at 0, the boot ROM reads MicroPython at 1 MiB)
"""
import struct
import sys

MAGIC, LOAD, FLASH_IMAGE = 0x3159504D, 0x80000000, 0x100000


def image(data):
    data += b"\0" * (-len(data) % 4)
    c = 0
    for (w,) in struct.iter_unpack("<I", data):
        c = (((c << 1) | (c >> 31)) & 0xFFFFFFFF) ^ w
    return struct.pack("<4I", MAGIC, len(data), c, LOAD) + data


if __name__ == "__main__":
    if sys.argv[1] == "--combine":
        bit, img, out = (open(sys.argv[2], "rb").read(), open(sys.argv[3], "rb").read(), sys.argv[4])
        if len(bit) > FLASH_IMAGE:
            sys.exit("the bitstream is longer than 1 MiB")
        open(out, "wb").write(bit + b"\xff" * (FLASH_IMAGE - len(bit)) + img)
        print("%s: bitstream %d bytes, MicroPython image %d bytes at 0x%x, %d bytes in all"
              % (out, len(bit), len(img), FLASH_IMAGE, FLASH_IMAGE + len(img)))
    else:
        img = image(open(sys.argv[1], "rb").read())
        open(sys.argv[2], "wb").write(img)
        print("%s: %d bytes (header 16 + %d)" % (sys.argv[2], len(img), len(img) - 16))
