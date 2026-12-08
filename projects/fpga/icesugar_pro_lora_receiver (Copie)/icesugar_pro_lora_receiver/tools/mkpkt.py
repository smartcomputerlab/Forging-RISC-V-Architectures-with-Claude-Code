import struct, sys
from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes
def pkt(n, lux, t, rh, key="a452ad0e65374823df28ad30e75d6f31", name=b"smartcomputerlab"):
    e = Cipher(algorithms.AES(bytes.fromhex(key)), modes.ECB()).encryptor()
    return (e.update(struct.pack("<i16s3f", n, name, lux, t, rh)) + e.finalize()).hex()
nan = float("nan")
print("WRONGKEY=" + pkt(2, 100, 20, 50, key="00112233445566778899aabbccddeeff"))
print("NAN10=" + pkt(10, 1234.5, nan, 61.25))
print("SHORT=" + "00" * 12)
