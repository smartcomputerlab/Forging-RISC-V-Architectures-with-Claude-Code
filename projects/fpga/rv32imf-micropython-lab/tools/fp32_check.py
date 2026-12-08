#!/usr/bin/env python3
"""Checks tools/fp32.py (the simulator's exact binary32 arithmetic) against the host's FPU (x86 SSE through C with
<fenv.h>): add, sub, mul, div, sqrt, fused multiply-add, int -> float, in the four rounding modes the host has
(RNE RTZ RDN RUP; RMM is checked against fp32's own definition only), results and the five flags, for random and
special operands (zeros, subnormals, the largest numbers, infinities, NaNs). A NaN result only has to be a NaN
(RISC-V gives the canonical NaN, x86 the operand's).

    python3 tools/fp32_check.py
"""
import os
import random
import struct
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fp32  # noqa: E402

C = r"""
#include <fenv.h>
#include <math.h>
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#pragma STDC FENV_ACCESS ON
static float f(uint32_t u) { float x; memcpy(&x, &u, 4); return x; }
static uint32_t u(float x) { uint32_t v; memcpy(&v, &x, 4); return v; }
int main(void) {
    char op[8]; int rm; unsigned a, b, c;
    int modes[4] = { FE_TONEAREST, FE_TOWARDZERO, FE_DOWNWARD, FE_UPWARD };
    while (scanf("%7s %d %x %x %x", op, &rm, &a, &b, &c) == 5) {
        fesetround(modes[rm]); feclearexcept(FE_ALL_EXCEPT);
        volatile float x = f(a), y = f(b), z = f(c), r = 0;
        if (!strcmp(op, "add")) r = x + y; else if (!strcmp(op, "sub")) r = x - y;
        else if (!strcmp(op, "mul")) r = x * y; else if (!strcmp(op, "div")) r = x / y;
        else if (!strcmp(op, "sqrt")) r = sqrtf(x); else if (!strcmp(op, "fma")) r = fmaf(x, y, z);
        else if (!strcmp(op, "cvt")) { volatile int32_t n = (int32_t)a; r = (float)n; }
        int e = fetestexcept(FE_ALL_EXCEPT);
        int fl = (e & FE_INVALID ? 16 : 0) | (e & FE_DIVBYZERO ? 8 : 0) | (e & FE_OVERFLOW ? 4 : 0) |
                 (e & FE_UNDERFLOW ? 2 : 0) | (e & FE_INEXACT ? 1 : 0);
        fesetround(FE_TONEAREST);
        printf("%08x %d\n", u(r), fl);
    }
    return 0;
}
"""


def main():
    rnd = random.Random(5)
    special = [0, 0x80000000, 1, 0x80000001, 0x7FFFFF, 0x800000, 0x00800001, 0x7F7FFFFF, 0xFF7FFFFF, 0x7F800000,
               0xFF800000, 0x7FC00000, 0x7F800001, 0x3F800000, 0xBF800000, 0x3F800001, 0x40000000, 0x34000000,
               0x33800000, 0x0C800000, 0x3FFFFFFF]

    def operand():
        k = rnd.random()
        if k < 0.25:
            return rnd.choice(special)
        if k < 0.45:                                    # small exponents: subnormal results
            return (rnd.getrandbits(1) << 31) | (rnd.randrange(0, 40) << 23) | rnd.getrandbits(23)
        if k < 0.6:                                     # big ones: overflow
            return (rnd.getrandbits(1) << 31) | (rnd.randrange(215, 255) << 23) | rnd.getrandbits(23)
        if k < 0.7:                                     # few significant bits: exact results
            return (rnd.getrandbits(1) << 31) | (rnd.randrange(100, 160) << 23) | (rnd.getrandbits(4) << 19)
        return rnd.getrandbits(32)
    cases = []
    for _ in range(30000):
        op = rnd.choice(["add", "sub", "mul", "div", "sqrt", "fma", "cvt"])
        rm = rnd.randrange(4)
        a, b, c = operand(), operand(), operand()
        if op == "fma" and rnd.random() < 0.5:          # near cancellation
            c = fp32.mul(a, b, 0)[0] ^ 0x80000000
        if op == "cvt":
            a = rnd.choice([rnd.getrandbits(32), rnd.randrange(-(1 << 24), 1 << 24) & 0xFFFFFFFF, 0x80000000, 0x7FFFFFFF])
        cases.append((op, rm, a, b, c))
    d = tempfile.mkdtemp()
    src, exe = os.path.join(d, "t.c"), os.path.join(d, "t")
    open(src, "w").write(C)
    subprocess.check_call(["cc", "-O0", "-frounding-math", "-ffp-contract=off", "-o", exe, src, "-lm"])
    out = subprocess.run([exe], input="".join("%s %d %x %x %x\n" % c for c in cases), capture_output=True,
                         text=True, check=True).stdout.split("\n")
    bad = 0
    for (op, rm, a, b, c), line in zip(cases, out):
        hr, hf = line.split()
        hr, hf = int(hr, 16), int(hf)
        if op == "add":
            r, fl = fp32.add(a, b, rm)
        elif op == "sub":
            r, fl = fp32.add(a, b, rm, sub=True)
        elif op == "mul":
            r, fl = fp32.mul(a, b, rm)
        elif op == "div":
            r, fl = fp32.div(a, b, rm)
        elif op == "sqrt":
            r, fl = fp32.sqrt(a, rm)
        elif op == "fma":
            r, fl = fp32.fma(a, b, c, rm)
        else:
            r, fl = fp32.from_int(a - (1 << 32) if a >> 31 else a, rm)
        same = (r == hr) or (fp32.is_nan(r) and fp32.is_nan(hr))
        if not same or fl != hf:
            bad += 1
            if bad <= 10:
                print("FAIL %s rm %d %08x %08x %08x: fp32 %08x flags %d, host %08x flags %d" % (op, rm, a, b, c, r, fl, hr, hf))
    # RMM: ties away from zero, for a few exact ties
    tie_ok = fp32.round_q(fp32.Fraction(3, 2) * fp32.Fraction(2) ** -23 + 1, 4)[0] == 0x3F800002 and \
        fp32.round_q(-(fp32.Fraction(1, 2) * fp32.Fraction(2) ** -23 + 1), 4)[0] == 0xBF800001
    if not tie_ok:
        bad += 1
        print("FAIL RMM ties")
    print("%d operations (add sub mul div sqrt fma int->float, 4 rounding modes) against the host FPU: %d differ"
          % (len(cases), bad))
    print("PASS" if not bad else "FAIL")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
