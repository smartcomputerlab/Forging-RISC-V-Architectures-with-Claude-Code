// Small runtime pieces missing without a C library / compiler-rt.
#include <stdint.h>

float fabsf(float x) { return __builtin_fabsf(x); }
float copysignf(float x, float y) { return __builtin_copysignf(x, y); }
float nanf(const char *s) { (void)s; return __builtin_nanf(""); }

// double -> float, round to nearest even (the compiler calls it for the few double constants in the code)
float __truncdfsf2(double d) {
    union { double d; uint64_t u; } in = { d };
    uint64_t u = in.u;
    uint32_t sign = (uint32_t)(u >> 32) & 0x80000000u;
    int exp = (int)((u >> 52) & 0x7ff);
    uint64_t man = u & 0xfffffffffffffull;
    uint32_t out;
    if (exp == 0x7ff) {                                    // inf, nan
        out = sign | 0x7f800000u | (man ? 0x400000u : 0);
    } else {
        int e = exp - 1023 + 127;
        if (exp == 0 && man == 0) {
            out = sign;
        } else if (e >= 0xff) {
            out = sign | 0x7f800000u;                      // overflow: inf
        } else {
            uint64_t m = man | (exp ? (1ull << 52) : 0);   // 53 bits
            int shift = 29;                                // 52 - 23
            if (e <= 0) {                                  // subnormal result
                shift += 1 - e;
                e = 0;
            }
            if (shift > 63) {
                out = sign;
            } else {
                uint64_t r = m >> shift;
                uint64_t rem = m & ((1ull << shift) - 1), half = 1ull << (shift - 1);
                if (rem > half || (rem == half && (r & 1))) r++;
                // r holds the 24-bit significand (with the hidden bit) or, subnormal, up to 23 bits
                if (e == 0) {
                    out = sign | (uint32_t)r;              // may round up into the smallest normal: still right
                } else {
                    if (r >> 24) { r >>= 1; e++; }
                    out = e >= 0xff ? (sign | 0x7f800000u) : (sign | ((uint32_t)e << 23) | ((uint32_t)r & 0x7fffff));
                }
            }
        }
    }
    union { uint32_t u; float f; } o = { out };
    return o.f;
}

// 64-bit shifts (compiler-rt), for -Oz
typedef union { uint64_t all; struct { uint32_t lo, hi; } s; } dw;
uint64_t __lshrdi3(uint64_t a, int b) {
    dw x = { a }, r;
    if (b & 32) { r.s.hi = 0; r.s.lo = x.s.hi >> (b & 31); }
    else if (b == 0) return a;
    else { r.s.hi = x.s.hi >> b; r.s.lo = (x.s.hi << (32 - b)) | (x.s.lo >> b); }
    return r.all;
}
uint64_t __ashldi3(uint64_t a, int b) {
    dw x = { a }, r;
    if (b & 32) { r.s.lo = 0; r.s.hi = x.s.lo << (b & 31); }
    else if (b == 0) return a;
    else { r.s.lo = x.s.lo << b; r.s.hi = (x.s.hi << b) | (x.s.lo >> (32 - b)); }
    return r.all;
}

// float -> double and int -> double: exact conversions (compiler-rt), for the 'd' typecode of py/binary.c
double __extendsfdf2(float f) {
    union { float f; uint32_t u; } in = { f };
    uint32_t u = in.u, sign = u >> 31, exp = (u >> 23) & 0xff, man = u & 0x7fffff;
    uint64_t out;
    if (exp == 0xff) {
        out = ((uint64_t)sign << 63) | (0x7ffull << 52) | ((uint64_t)man << 29);
    } else if (exp == 0) {
        if (man == 0) {
            out = (uint64_t)sign << 63;
        } else {                                       // subnormal float: normalise
            int e = -126;
            while ((man & 0x800000) == 0) { man <<= 1; e--; }
            man &= 0x7fffff;
            out = ((uint64_t)sign << 63) | ((uint64_t)(e + 1023) << 52) | ((uint64_t)man << 29);
        }
    } else {
        out = ((uint64_t)sign << 63) | ((uint64_t)(exp - 127 + 1023) << 52) | ((uint64_t)man << 29);
    }
    union { uint64_t u; double d; } o = { out };
    return o.d;
}

double __floatsidf(int i) {
    if (i == 0) return 0.0;
    uint32_t sign = i < 0, m = sign ? (uint32_t)(-(int64_t)i) : (uint32_t)i;
    int e = 31;
    while ((m & 0x80000000u) == 0) { m <<= 1; e--; }
    uint64_t out = ((uint64_t)sign << 63) | ((uint64_t)(e + 1023) << 52) | (((uint64_t)m << 21) & 0xfffffffffffffull);
    union { uint64_t u; double d; } o = { out };
    return o.d;
}
