#!/usr/bin/env python3
"""Decrypts and unpacks the station's LoRa packets on a PC: 32 bytes, AES-128 ECB with the project's key
(micropython/app.py), struct "<i16s3f" (packet number, name, light, temperature, humidity).

    python3 tools/lora_decode.py 8bd7dd00d1f2f407d56846052162a9eacfcbe0454e507b147df42ad56240458e [more hex ...]
    python3 tools/lora_decode.py < log.txt          (every 64-hex-digit word in the text)

Needs Python's `cryptography` package (pip install cryptography).
"""
import os
import re
import struct
import sys

from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes

HERE = os.path.dirname(os.path.abspath(__file__))


def project_key():
    src = open(os.path.join(HERE, "..", "micropython", "app.py")).read()
    m = re.search(r'^KEY = b"((?:\\x[0-9a-f]{2}){16})"', src, re.M)
    return bytes(int(h, 16) for h in re.findall(r"\\x([0-9a-f]{2})", m.group(1)))


def decode(pkt, key):
    n, name, lux, t, rh = struct.unpack("<i16s3f", Cipher(algorithms.AES(key), modes.ECB()).decryptor().update(pkt))
    return n, name.rstrip(b"\x00"), lux, t, rh


def main():
    key = project_key()
    words = sys.argv[1:] or re.findall(r"\b[0-9a-fA-F]{64}\b", sys.stdin.read())
    for w in words:
        n, name, lux, t, rh = decode(bytes.fromhex(w), key)
        f = lambda v, u: "--" if v != v else "%.2f %s" % (v, u)
        print("%s  ->  #%d %s: light %s, T %s, RH %s" % (w, n, name.decode("latin-1"), f(lux, "lx"), f(t, "C"), f(rh, "%")))


if __name__ == "__main__":
    main()
