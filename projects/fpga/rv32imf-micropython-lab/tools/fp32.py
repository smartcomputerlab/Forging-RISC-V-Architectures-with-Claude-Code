"""IEEE 754 binary32 arithmetic as the RISC-V F extension defines it, exactly (with Python's Fraction): every
rounding mode (RNE RTZ RDN RUP RMM), the five exception flags (NV DZ OF UF NX; tininess after rounding), the
canonical NaN. Used by the simulator (rvsim.py) so that rounding modes and flags can be checked; checked itself
against the host's FPU (tools/fp32_check.py)."""
import math
from fractions import Fraction

NV, DZ, OF, UF, NX = 16, 8, 4, 2, 1
CANON_NAN = 0x7FC00000
INF = 0x7F800000
MAXF = 0x7F7FFFFF


def is_nan(b):
    return (b & 0x7F800000) == 0x7F800000 and (b & 0x7FFFFF) != 0


def is_snan(b):
    return is_nan(b) and not (b & 0x400000)


def is_inf(b):
    return (b & 0x7FFFFFFF) == INF


def is_zero(b):
    return (b & 0x7FFFFFFF) == 0


def sign(b):
    return b >> 31


def value(b):
    """the exact value of a finite binary32"""
    e, m = (b >> 23) & 0xFF, b & 0x7FFFFF
    v = Fraction(m, 1 << 23) * Fraction(2) ** (-126) if e == 0 else Fraction(m | 0x800000, 1 << 23) * Fraction(2) ** (e - 127)
    return -v if b >> 31 else v


def round_q(q, rm, sticky=False, neg_zero=False):
    """the exact non-zero (or zero) rational q (plus a positive amount smaller than any rounding step if sticky)
    rounded to binary32 in mode rm: (bits, flags)"""
    if q == 0 and not sticky:
        return (0x80000000 if neg_zero else 0), 0
    s = 1 if q < 0 or (q == 0 and neg_zero) else 0
    a = -q if q < 0 else q
    # the exponent: 2^e <= a < 2^(e+1)
    if a == 0:
        e = -200
    else:
        e = a.numerator.bit_length() - a.denominator.bit_length()
        if Fraction(2) ** e > a:
            e -= 1
    ee = max(e, -126)
    scaled = a / Fraction(2) ** (ee - 23)               # the significand, units of the last place
    n = scaled.numerator // scaled.denominator
    rest = scaled - n
    exact = rest == 0 and not sticky
    half = Fraction(1, 2)
    up = False
    if not exact:
        if rm == 0:                                        # RNE
            up = rest > half or (rest == half and (sticky or n % 2 == 1))
        elif rm == 1:                                      # RTZ
            up = False
        elif rm == 2:                                      # RDN
            up = s == 1
        elif rm == 3:                                      # RUP
            up = s == 0
        elif rm == 4:                                      # RMM
            up = rest >= half
    if up:
        n += 1
    flags = 0 if exact else NX
    if n >= 1 << 24:
        n >>= 1
        ee += 1
    if ee > 127:                                           # overflow
        flags |= OF | NX
        to_inf = rm in (0, 4) or (rm == 2 and s) or (rm == 3 and not s)
        return (s << 31) | (INF if to_inf else MAXF), flags
    if n < 1 << 23:                                        # subnormal (or zero) after rounding
        if not exact:
            flags |= UF
        return (s << 31) | n, flags
    # tininess after rounding: the rounded result (with unbounded exponent) below 2^-126
    if not exact and ee == -126 and e < -126:
        # rounded up into the smallest normal: tiny only if rounding with unbounded exponent stays below 2^-126
        ub = a / Fraction(2) ** (e - 23)
        nb = ub.numerator // ub.denominator
        rb = ub - nb
        if rb == 0 and not sticky:
            upb = False
        elif rm == 0:
            upb = rb > half or (rb == half and (sticky or nb % 2 == 1))
        elif rm == 4:
            upb = rb >= half
        elif rm == 1:
            upb = False
        else:
            upb = (rm == 2) == (s == 1)
        if (nb + upb) < 1 << 24:
            flags |= UF
    return (s << 31) | ((ee + 127) << 23) | (n - (1 << 23)), flags


def nan_result(*ops):
    return CANON_NAN, (NV if any(is_snan(o) for o in ops) else 0)


def add(a, b, rm, sub=False):
    if sub:
        b ^= 0x80000000
    if is_nan(a) or is_nan(b):
        return nan_result(a, b ^ (0x80000000 if sub else 0))
    if is_inf(a) or is_inf(b):
        if is_inf(a) and is_inf(b) and sign(a) != sign(b):
            return CANON_NAN, NV
        return (a if is_inf(a) else b), 0
    q = value(a) + value(b)
    if q == 0:
        if is_zero(a) and is_zero(b) and sign(a) == sign(b):
            return a, 0
        return (0x80000000 if rm == 2 else 0), 0
    return round_q(q, rm)


def mul(a, b, rm):
    if is_nan(a) or is_nan(b):
        return nan_result(a, b)
    s = (a ^ b) & 0x80000000
    if is_inf(a) or is_inf(b):
        if is_zero(a) or is_zero(b):
            return CANON_NAN, NV
        return s | INF, 0
    q = value(a) * value(b)
    if q == 0:
        return s, 0
    return round_q(q, rm)


def div(a, b, rm):
    if is_nan(a) or is_nan(b):
        return nan_result(a, b)
    s = (a ^ b) & 0x80000000
    if is_inf(a):
        return (CANON_NAN, NV) if is_inf(b) else (s | INF, 0)
    if is_inf(b):
        return s, 0
    if is_zero(b):
        return (CANON_NAN, NV) if is_zero(a) else (s | INF, DZ)
    if is_zero(a):
        return s, 0
    return round_q(value(a) / value(b), rm)


def sqrt(a, rm):
    if is_nan(a):
        return nan_result(a)
    if is_zero(a):
        return a, 0
    if sign(a):
        return CANON_NAN, NV
    if is_inf(a):
        return a, 0
    v = value(a)
    P = 400                                               # bits: far more than needed for one rounding
    scaled = v * Fraction(2) ** (2 * P)
    n = scaled.numerator // scaled.denominator
    r = math.isqrt(n)
    exact = r * r == n and scaled.denominator == 1
    return round_q(Fraction(r, 1 << P), rm, sticky=not exact)


def fma(a, b, c, rm, negprod=False, negc=False):
    """(+/-)(a*b) (+/-) c with one rounding"""
    if negprod:
        a ^= 0x80000000
    if negc:
        c ^= 0x80000000
    inv = (is_inf(a) and is_zero(b)) or (is_zero(a) and is_inf(b))
    if is_nan(a) or is_nan(b) or is_nan(c):
        r, f = nan_result(a, b, c)
        return r, f | (NV if inv else 0)
    if inv:
        return CANON_NAN, NV
    ps = (a ^ b) & 0x80000000
    if is_inf(a) or is_inf(b):
        if is_inf(c) and (c & 0x80000000) != ps:
            return CANON_NAN, NV
        return ps | INF, 0
    if is_inf(c):
        return c, 0
    p = value(a) * value(b)
    q = p + value(c)
    if q == 0:
        if p == 0 and is_zero(c) and (ps == (c & 0x80000000)):
            return c, 0
        return (0x80000000 if rm == 2 else 0), 0
    return round_q(q, rm)


def to_int(a, rm, unsigned):
    """FCVT.W[U].S: (value, flags)"""
    lo, hi = (0, (1 << 32) - 1) if unsigned else (-(1 << 31), (1 << 31) - 1)
    if is_nan(a):
        return hi, NV
    if is_inf(a):
        return (lo if sign(a) else hi), NV
    q = value(a)
    fl = math.floor(q)
    rest = q - fl
    if rest == 0:
        n = fl
    elif rm == 0:
        n = fl + 1 if rest > Fraction(1, 2) or (rest == Fraction(1, 2) and fl % 2 == 1) else fl
    elif rm == 1:
        n = math.trunc(q)
    elif rm == 2:
        n = fl
    elif rm == 3:
        n = fl + 1
    else:
        n = fl + 1 if (rest > Fraction(1, 2) or (rest == Fraction(1, 2) and q > 0)) else fl
    if n < lo or n > hi:
        return (lo if n < lo else hi), NV
    return n, (0 if rest == 0 else NX)


def from_int(n, rm):
    return round_q(Fraction(n), rm)


def compare(a, b, kind):
    """kind 2 FEQ, 1 FLT, 0 FLE: (0/1, flags)"""
    if is_nan(a) or is_nan(b):
        quiet_ok = kind == 2
        return 0, (NV if (not quiet_ok or is_snan(a) or is_snan(b)) else 0)
    va, vb = value(a) if not is_inf(a) else (-1 if sign(a) else 1) * Fraction(2) ** 200, \
        value(b) if not is_inf(b) else (-1 if sign(b) else 1) * Fraction(2) ** 200
    return int([va <= vb, va < vb, va == vb][kind]), 0


def minmax(a, b, is_max):
    f = NV if (is_snan(a) or is_snan(b)) else 0
    if is_nan(a) and is_nan(b):
        return CANON_NAN, f
    if is_nan(a):
        return b, f
    if is_nan(b):
        return a, f
    va = value(a) if not is_inf(a) else (-1 if sign(a) else 1) * Fraction(2) ** 200
    vb = value(b) if not is_inf(b) else (-1 if sign(b) else 1) * Fraction(2) ** 200
    if va == vb:
        return ((a & b) if is_max else (a | b)), f            # -0 < +0
    return (a if (va > vb) == is_max else b), f
