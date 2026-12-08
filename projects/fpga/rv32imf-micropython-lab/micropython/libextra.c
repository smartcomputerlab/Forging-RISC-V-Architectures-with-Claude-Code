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

// strtoll, for the 64-bit integers (py/objint_longlong.c parses literals beyond 2^30 with it). Like the C library's,
// and it also skips the '_' that Python allows between digits. Saturates at the limits.
long long strtoll(const char *s, char **end, int base) {
    while (*s == ' ' || *s == '\t' || *s == '\n') s++;
    int neg = 0;
    if (*s == '-' || *s == '+') neg = *s++ == '-';
    if ((base == 0 || base == 16) && s[0] == '0' && (s[1] | 0x20) == 'x') { s += 2; base = 16; }
    else if ((base == 0 || base == 8) && s[0] == '0' && (s[1] | 0x20) == 'o') { s += 2; base = 8; }
    else if ((base == 0 || base == 2) && s[0] == '0' && (s[1] | 0x20) == 'b') { s += 2; base = 2; }
    else if (base == 0) base = 10;
    unsigned long long v = 0, lim = neg ? 0x8000000000000000ull : 0x7fffffffffffffffull;
    int over = 0;
    for (;; s++) {
        int c = *s, d;
        if (c == '_') continue;
        if (c >= '0' && c <= '9') d = c - '0';
        else if ((c | 0x20) >= 'a' && (c | 0x20) <= 'z') d = (c | 0x20) - 'a' + 10;
        else break;
        if (d >= base) break;
        if (v > (lim - d) / base) over = 1;
        else v = v * base + d;
    }
    if (end) *end = (char *)s;
    if (over) v = lim;
    return neg ? (long long)(0 - v) : (long long)v;
}

// ---- 64-bit integer helpers (compiler-rt), for the 64-bit Python integers: division, shift, float conversions.
// Division: with the 32-bit hardware divider when both fit in 32 bits, else shift-and-subtract (64 steps).
static uint64_t udivmod64(uint64_t n, uint64_t d, uint64_t *rem) {
    if ((n >> 32) == 0 && (d >> 32) == 0) {
        uint32_t a = (uint32_t)n, b = (uint32_t)d;          // (d == 0: the hardware's all-ones, as in C undefined)
        if (rem) *rem = b ? a % b : a;
        return b ? a / b : 0xffffffffffffffffull;
    }
    uint64_t q = 0, r = 0;
    for (int i = 63; i >= 0; i--) {
        r = (r << 1) | ((n >> i) & 1);
        if (r >= d) { r -= d; q |= 1ull << i; }
    }
    if (rem) *rem = r;
    return q;
}
uint64_t __udivdi3(uint64_t n, uint64_t d) { return udivmod64(n, d, 0); }
uint64_t __umoddi3(uint64_t n, uint64_t d) { uint64_t r; udivmod64(n, d, &r); return r; }
int64_t __divdi3(int64_t a, int64_t b) {
    uint64_t q = udivmod64(a < 0 ? 0 - (uint64_t)a : (uint64_t)a, b < 0 ? 0 - (uint64_t)b : (uint64_t)b, 0);
    return (a < 0) != (b < 0) ? (int64_t)(0 - q) : (int64_t)q;
}
int64_t __moddi3(int64_t a, int64_t b) {
    uint64_t r;
    udivmod64(a < 0 ? 0 - (uint64_t)a : (uint64_t)a, b < 0 ? 0 - (uint64_t)b : (uint64_t)b, &r);
    return a < 0 ? (int64_t)(0 - r) : (int64_t)r;
}
int64_t __ashrdi3(int64_t a, int b) {
    dw x = { (uint64_t)a }, r;
    if (b & 32) { r.s.hi = (uint32_t)((int32_t)x.s.hi >> 31); r.s.lo = (uint32_t)((int32_t)x.s.hi >> (b & 31)); }
    else if (b == 0) return a;
    else { r.s.hi = (uint32_t)((int32_t)x.s.hi >> b); r.s.lo = (x.s.hi << (32 - b)) | (x.s.lo >> b); }
    return (int64_t)r.all;
}

// int64 -> float, round to nearest even
float __floatdisf(int64_t i) {
    if (i >= -0x80000000ll && i <= 0x7fffffffll) return (float)(int32_t)i;
    uint32_t sign = i < 0;
    uint64_t m = sign ? 0 - (uint64_t)i : (uint64_t)i;
    int e = 63;
    while (!(m >> e)) e--;                                  // the leading one: bit e (e >= 31 here)
    int shift = e - 23;                                    // keep 24 bits
    uint64_t keep = m >> shift, rest = m & ((1ull << shift) - 1), half = 1ull << (shift - 1);
    if (rest > half || (rest == half && (keep & 1))) keep++;
    if (keep >> 24) { keep >>= 1; e++; }
    union { uint32_t u; float f; } o = { (sign << 31) | ((uint32_t)(e + 127) << 23) | ((uint32_t)keep & 0x7fffff) };
    return o.f;
}

// float -> int64, toward zero (out of range: the limit; NaN: the largest)
int64_t __fixsfdi(float f) {
    union { float f; uint32_t u; } in = { f };
    uint32_t u = in.u, exp = (u >> 23) & 0xff;
    int e = (int)exp - 127;
    if (e < 0) return 0;
    if (exp == 0xff && (u & 0x7fffff)) return 0x7fffffffffffffffll;
    if (e >= 63) return (u >> 31) ? (int64_t)0x8000000000000000ull : 0x7fffffffffffffffll;
    uint64_t m = (u & 0x7fffff) | 0x800000;
    m = e >= 23 ? m << (e - 23) : m >> (23 - e);
    return (u >> 31) ? (int64_t)(0 - m) : (int64_t)m;
}
