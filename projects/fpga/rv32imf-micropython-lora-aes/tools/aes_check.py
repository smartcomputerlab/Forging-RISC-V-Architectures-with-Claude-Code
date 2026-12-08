#!/usr/bin/env python3
"""Checks the AES-128 of micropython/modaes.c on the PC: its block functions (the key schedule, the cipher and the
inverse cipher, taken from the file as they are) are compiled with the host's C compiler and compared with
  - the FIPS-197 example (Appendix C.1) and the NIST SP 800-38A ECB-AES128 vectors (F.1.1, four blocks);
  - an independent AES (Python's `cryptography` package) on random keys and blocks, both directions.

    python3 tools/aes_check.py
"""
import os
import random
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = open(os.path.join(HERE, "..", "micropython", "modaes.c")).read()
core = SRC[SRC.index("static const uint8_t sbox[256]"):SRC.index("// ------------------------------------------------")]

HARNESS = r"""
#include <stdint.h>
#include <stdio.h>
#include <string.h>
%s
static int hex(const char *s, uint8_t *b) { for (int i = 0; i < 16; i++) { unsigned v; sscanf(s + 2 * i, "%%2x", &v); b[i] = v; } return 0; }
int main(void) {
    char line[200];
    while (fgets(line, sizeof line, stdin)) {          /* "e|d KEY BLOCK" in hex -> the result in hex */
        uint8_t key[16], blk[16], rk[176];
        hex(line + 2, key); hex(line + 35, blk);
        expand_key(key, rk);
        if (line[0] == 'e') encrypt_block(rk, blk); else decrypt_block(rk, blk);
        for (int i = 0; i < 16; i++) printf("%%02x", blk[i]);
        printf("\n");
    }
    return 0;
}
""" % core


def main():
    from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes
    d = tempfile.mkdtemp()
    c_file, exe = os.path.join(d, "aes_test.c"), os.path.join(d, "aes_test")
    open(c_file, "w").write(HARNESS)
    subprocess.check_call(["cc", "-O2", "-Wall", "-Wextra", "-o", exe, c_file])
    vectors = [  # (key, plaintext, ciphertext)
        ("000102030405060708090a0b0c0d0e0f", "00112233445566778899aabbccddeeff", "69c4e0d86a7b0430d8cdb78070b4c55a"),
        ("2b7e151628aed2a6abf7158809cf4f3c", "6bc1bee22e409f96e93d7e117393172a", "3ad77bb40d7a3660a89ecaf32466ef97"),
        ("2b7e151628aed2a6abf7158809cf4f3c", "ae2d8a571e03ac9c9eb76fac45af8e51", "f5d3d58503b9699de785895a96fdbaaf"),
        ("2b7e151628aed2a6abf7158809cf4f3c", "30c81c46a35ce411e5fbc1191a0a52ef", "43b1cd7f598ece23881b00e3ed030688"),
        ("2b7e151628aed2a6abf7158809cf4f3c", "f69f2445df4f9b17ad2b417be66c3710", "7b0c785e27e8ad3f8223207104725dd4"),
    ]
    rnd = random.Random(7)
    randoms = [(rnd.randbytes(16).hex(), rnd.randbytes(16).hex()) for _ in range(2000)]
    lines = []
    for k, p, c in vectors:
        lines += ["e %s %s" % (k, p), "d %s %s" % (k, c)]
    for k, p in randoms:
        lines += ["e %s %s" % (k, p), "d %s %s" % (k, p)]
    out = subprocess.run([exe], input="\n".join(lines) + "\n", capture_output=True, text=True, check=True).stdout.split()
    bad = 0
    for i, (k, p, c) in enumerate(vectors):
        if out[2 * i] != c or out[2 * i + 1] != p:
            bad += 1
            print("FAIL vector %d: encrypt %s (expected %s), decrypt %s (expected %s)" % (i, out[2 * i], c, out[2 * i + 1], p))
    base = 2 * len(vectors)
    for j, (k, p) in enumerate(randoms):
        cipher = Cipher(algorithms.AES(bytes.fromhex(k)), modes.ECB())
        enc = cipher.encryptor().update(bytes.fromhex(p)).hex()
        dec = cipher.decryptor().update(bytes.fromhex(p)).hex()
        if out[base + 2 * j] != enc or out[base + 2 * j + 1] != dec:
            bad += 1
            if bad < 5:
                print("FAIL random %d: key %s block %s" % (j, k, p))
    print("%d standard vectors (FIPS-197 C.1, SP 800-38A F.1.1), %d random keys and blocks against `cryptography`, "
          "both directions" % (len(vectors), len(randoms)))
    print("PASS" if not bad else "FAIL (%d)" % bad)
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
