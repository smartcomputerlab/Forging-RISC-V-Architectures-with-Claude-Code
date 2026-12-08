# lab: examples for the RV32IMF core at the MicroPython prompt. lab.demo() lists them; each one prints what it
# does. The sources are short: read them in micropython/lab.py (or the README), then try your own variants.
import rv
import board
import asm
import array

FLAGS = ((16, "NV"), (8, "DZ"), (4, "OF"), (2, "UF"), (1, "NX"))
RMS = ("RNE", "RTZ", "RDN", "RUP", "RMM")


def demo():
    print("""lab.isa()       what the core says about itself (misa, counters), Python's numbers on it
lab.m_ext()     the M instructions: corner cases (division by zero, overflow, high words) vs Python
lab.f_ext()     the F instructions: rounding modes, exception flags, classes, fused multiply-add, NaN
lab.hello()     machine code that prints (ECALL services) and shows its registers (EBREAK)
lab.traps()     what the core does with illegal instructions, misaligned loads, endless loops
lab.latency()   cycles per instruction, measured: the 5-stage pipeline, divider and FPU at work
lab.speed()     the same loop in Python and in assembly: cycles per iteration
lab.primes()    sieve of Eratosthenes: Python against assembly
lab.mandel()    the Mandelbrot set on the LCD: Python floats against F assembly (fmadd)
lab.zoom(-0.745, 0.11, 0.03, 96)  explore the set on the whole LCD, in F assembly only
lab.pi(100)     digits of pi with big integers (Machin's formula)
lab.inside()    MicroPython's own machine code: rv.fsqrt disassembled
lab.exact(0.1)  the exact decimal value of a float (big integers)""")


def exact(x):
    """the exact decimal value of a float: every binary32 number is m * 2**e, a finite decimal (big integers)"""
    b = rv.bits(x)
    sgn = "-" if b >> 31 else ""
    e, m = (b >> 23) & 255, b & 0x7FFFFF
    if e == 255:
        return sgn + ("nan" if m else "inf")
    if e:
        m |= 0x800000
    else:
        e = 1
    e -= 150                                           # the value is m * 2**e
    if e >= 0:
        return sgn + str(m << e)
    d = str(m * 5 ** -e)                               # the value is d / 10**-e
    if len(d) <= -e:
        d = "0" * (1 - e - len(d)) + d
    ip, fp = d[:len(d) + e], d[len(d) + e:]
    while fp.endswith("0"):
        fp = fp[:-1]
    return sgn + ip + ("." + fp if fp else "")


def flags(v=None):
    """the names of the FP exception flags in v (default: those of the last rv.f... function)"""
    if v is None:
        v = rv.flags()
    return " ".join(n for b, n in FLAGS if v & b) or "-"


def isa():
    misa = asm.run("csrr a0, misa; ret", ret="u")
    letters = "".join(c for c in "IEMAFDQC" if misa >> (ord(c) - 65) & 1)
    print("misa      0x%08x: RV%d%s  (I base integer, M multiply/divide, F single-precision float)"
          % (misa, 32 if misa >> 30 == 1 else 64, letters))
    print("mhartid   %d, mvendorid %d, marchid %d (an open design: no vendor number)"
          % (asm.run("csrr a0, mhartid; ret"), asm.run("csrr a0, mvendorid; ret"), asm.run("csrr a0, marchid; ret")))
    ms = asm.run("csrr a0, mstatus; ret", ret="u")
    print("mstatus   0x%08x: machine mode only; FS = %d (the FPU is on)" % (ms, ms >> 13 & 3))
    c0, i0 = rv.cycles(), rv.instret()
    c1, i1 = rv.cycles(), rv.instret()
    print("mcycle    %d cycles since reset (%.1f s at 25 MHz), minstret %d instructions" % (c1, c1 / 25e6, i1))
    print("          one rv.cycles() call: %d cycles, %d instructions" % (c1 - c0, i1 - i0))
    print("integers  any size: 2**100 =", 2 ** 100)
    print("          30! =", fact(30), "(below 2**30: in the pointer itself; above: 16-bit digits, mul/mulhu)")
    e = 1.0
    while 1.0 + e / 2 != 1.0:
        e /= 2
    print("floats    single precision (the F unit): epsilon %g = 2**-23, largest %g" % (e, rv.float(0x7F7FFFFF)))
    print("          1/3 is exactly %s (lab.exact)" % exact(1 / 3))


def fact(n):
    r = 1
    for k in range(2, n + 1):
        r *= k
    return r


def m_ext():
    M = 0x80000000
    cases = [("mul", 7, -3), ("mul", 0x10000, 0x10000), ("mulh", 0x10000, 0x10000), ("mulh", -1, -1),
             ("mulhu", 0xFFFFFFFF, 0xFFFFFFFF), ("mulhsu", -1, 0xFFFFFFFF), ("div", 7, 2), ("div", -7, 2),
             ("rem", -7, 2), ("divu", -7, 2), ("div", 5, 0), ("divu", 5, 0), ("rem", 5, 0), ("remu", 5, 0),
             ("div", -M, -1), ("rem", -M, -1)]
    print("instruction            core result      Python")
    for name, a, b in cases:
        r = getattr(rv, name)(a, b)
        if name in ("divu", "remu"):
            a &= 0xFFFFFFFF
        if name in ("div", "divu"):
            py = "%d // %d = %s" % (a, b, a // b if b else "ZeroDivisionError")
        elif name in ("rem", "remu"):
            py = "%d %% %d = %s" % (a, b, a % b if b else "ZeroDivisionError")
        elif name == "mul":
            py = "%d * %d = %d" % (a, b, a * b)
        else:
            py = "high word of %d * %d" % (a, b)
        print("%-6s %11d, %-10d %-11s  %s" % (name, a, b, r if r < 2 ** 31 else hex(r), py))
    print("""Division rounds to zero (-7 / 2 = -3, remainder -1); Python rounds down (-4, remainder 1).
Divide by zero does not trap: the quotient is all ones, the remainder the dividend.
-2^31 / -1 overflows: the quotient is -2^31, the remainder 0. mul gives the low word only.""")


def f_ext():
    print("1/3 in the five rounding modes (rv.fdiv(1.0, 3.0, rm)):")
    for rm in range(5):
        r = rv.fdiv(1.0, 3.0, rm)
        print("  %s  0x%08x = %s  %s" % (RMS[rm], rv.bits(r), exact(r), flags()))
    print("float -> int (rv.fcvt_w_s(x, rm)):")
    print("        " + "".join("%6s" % x for x in ("2.5", "-2.5", "3.5", "-0.7")))
    for rm in range(5):
        print("  %s  " % RMS[rm] + "".join("%6d" % rv.fcvt_w_s(x, rm) for x in (2.5, -2.5, 3.5, -0.7)))
    print("exception flags:")
    tests = [("1.5 + 2.5", rv.fadd, (1.5, 2.5)), ("1 / 3", rv.fdiv, (1.0, 3.0)), ("1 / 0", rv.fdiv, (1.0, 0.0)),
             ("0 / 0", rv.fdiv, (0.0, 0.0)), ("3e38 * 10", rv.fmul, (3e38, 10.0)), ("1e-30 * 1e-10", rv.fmul, (1e-30, 1e-10)),
             ("sqrt(-1)", rv.fsqrt, (-1.0,)), ("int(1e10)", rv.fcvt_w_s, (1e10,)), ("int(-1)  unsigned", rv.fcvt_wu_s, (-1.0,))]
    for text, f, args in tests:
        r = f(*args)
        print("  %-18s = %-14s %s" % (text, r, flags()))
    print("classes (rv.fclass: one bit of ten):")
    names = ("-inf", "-normal", "-subnormal", "-0", "+0", "+subnormal", "+normal", "+inf", "signalling NaN", "quiet NaN")
    for x in (float("-inf"), -1.0, -1e-40, -0.0, 0.0, 1.4e-45, 1.0, float("inf"), rv.float(0x7F800001), float("nan")):
        c = rv.fclass(x)
        k = 0
        while c >> k != 1:
            k += 1
        print("  %-12s bits 0x%08x  class %4d = bit %d: %s" % (x, rv.bits(x), c, k, names[k]))
    a = 1 + 2 ** -12
    c = 1 + 2 ** -11
    print("fused multiply-add: a = 1 + 2^-12, c = 1 + 2^-11, a*a - c = 2^-24 exactly")
    print("  fmul then fsub  :", rv.fsub(rv.fmul(a, a), c), " (a*a rounded first: the 2^-24 is lost)")
    print("  fmsub (one step):", rv.fmsub(a, a, c), " (one rounding, at the end)")
    nan = float("nan")
    print("min / max with NaN: rv.fmin(nan, 1.0) =", rv.fmin(nan, 1.0), " Python min(nan, 1.0) =", min(nan, 1.0))
    print("signed zeros: rv.fmin(0.0, -0.0) =", rv.fmin(0.0, -0.0), " rv.fmax(-0.0, 0.0) =", rv.fmax(-0.0, 0.0))
    print("sign injection: fsgnj(3, -1) =", rv.fsgnj(3.0, -1.0), " fsgnjn(3, 3) =", rv.fsgnjn(3.0, 3.0),
          " fsgnjx(-3, -1) =", rv.fsgnjx(-3.0, -1.0), " (copysign, neg, abs)")


HELLO = """
    la    a0, text        # a7 = 4: print the string at a0
    li    a7, 4
    ecall
    li    s0, 1           # 1! .. 12!
    li    s1, 1
1:  mul   s0, s0, s1
    mv    a0, s1
    li    a7, 1           # a7 = 1: print a0
    ecall
    li    a0, '!'
    li    a7, 11          # a7 = 11: print the character a0
    ecall
    li    a0, ' '
    ecall
    addi  s1, s1, 1
    li    t0, 13
    blt   s1, t0, 1b
    mv    a0, s0
    ebreak                # print the registers, then go on
    fcvt.s.w fa0, s0
    li    a7, 2           # a7 = 2: print fa0
    ecall
    li    a0, 10
    li    a7, 11
    ecall
    mv    a0, s0
    ret
text:
    .string "Hello from RV32IMF machine code, made at the MicroPython prompt!\\n"
"""


def hello():
    print("the source:" + HELLO)
    code = asm.asm(HELLO, rv.code_addr())
    print("%d bytes of machine code; the first instructions:" % len(code))
    asm.dis(code[:24], rv.code_addr())
    print("running it:")
    r = rv.exec(code)
    print("returned", r, "=", fact(12), "= 12!;  cycles and instructions:", rv.stats())


def traps():
    tests = [
        ("fence.i (no Zifencei in this core)", "fence.i; ret"),
        ("an A-extension instruction: amoadd.w", ".word 0x00b5202f; ret"),
        ("a load from an odd address", "li a0, 0x80000001; lw a0, 0(a0); ret"),
        ("a store to an address 2 mod 4", "li a0, 0x80000002; sw zero, 0(a0); ret"),
        ("a jump to an address 2 mod 4", "auipc a0, 0; addi a0, a0, 10; jr a0"),
        ("a write to a read-only CSR (cycle)", "csrw cycle, zero; ret"),
        ("ecall with an unknown service", "li a7, 99; ecall; ret"),
        ("an endless loop (time-out 300 ms)", "1: j 1b"),
    ]
    for text, src in tests:
        try:
            asm.run(src, timeout=300)
            print("%-40s -> no trap" % text)
        except RuntimeError as e:
            print("%-40s -> %s" % (text, e))
    print("rv.exec catches them all (its own trap handler); Ctrl-C also stops machine code.")


# ---------------------------------------------------------------------------------------------------- timing

def _cycles_of(body, n, setup=""):
    """cycles of n passes through body (asm), measured on the second run of the loop (the code in the cache)"""
    src = setup + """
    li    s1, 2
2:  li    t6, %d
    rdcycle t5
1:  %s
    addi  t6, t6, -1
    bnez  t6, 1b
    rdcycle t4
    addi  s1, s1, -1
    bnez  s1, 2b
    sub   a0, t4, t5
    ret
self: .word self
""" % (n, body)
    return asm.run(src)


def latency(reps=8, n=40):
    """cycles per instruction: a chain of reps dependent instructions in a loop of n passes, minus the loop"""
    empty = _cycles_of("", n)
    tests = [
        ("add a0, a0, a1", "add  (forwarding: no wait)", ""),
        ("mul a0, a0, a1", "mul  (one-cycle multiplier)", "li a1, 3"),
        ("div a0, a0, a1", "div  (sequential divider)", "li a0, 1000000; li a1, 3"),
        ("div a0, a0, zero", "div by zero (early end)", ""),
        ("lw a0, 0(a0)", "lw, used at once (load-use)", "la a0, self"),
        ("lw a2, 0(a0)", "lw, not used", "la a0, self"),
        ("beq zero, zero, 3f\n3:", "branch taken (2 flushed)", ""),
        ("bne zero, zero, 3f\n3:", "branch not taken", ""),
        ("csrr a0, cycle", "csrr cycle", ""),
        ("fadd.s fa0, fa0, fa1", "fadd.s (sequential FPU)", "li t0, 0x3f800000; fmv.w.x fa1, t0; fmv.w.x fa2, t0; fmv.w.x fa0, t0"),
        ("fmul.s fa0, fa0, fa1", "fmul.s (24 multiply steps)", "li t0, 0x3f800000; fmv.w.x fa1, t0; fmv.w.x fa2, t0; li t0, 0x3fc00000; fmv.w.x fa0, t0"),
        ("fmul.s fa0, fa0, fa1", "fmul.s by 0 (early end)", "li t0, 0x3fc00000; fmv.w.x fa0, t0"),
        ("fmadd.s fa0, fa0, fa1, fa2", "fmadd.s (multiply, add)", "li t0, 0x3f800000; fmv.w.x fa1, t0; fmv.w.x fa2, t0; fmv.w.x fa0, t0"),
        ("fdiv.s fa0, fa0, fa1", "fdiv.s (27 divide steps)", "li t0, 0x3f800000; fmv.w.x fa1, t0; fmv.w.x fa2, t0; li t0, 0x40400000; fmv.w.x fa0, t0"),
        ("fsqrt.s fa0, fa0", "fsqrt.s (27 root steps)", "li t0, 0x40400000; fmv.w.x fa0, t0"),
        ("fmin.s fa0, fa0, fa1", "fmin.s (one-cycle unit)", "li t0, 0x3f800000; fmv.w.x fa1, t0; fmv.w.x fa2, t0; fmv.w.x fa0, t0"),
        ("fcvt.w.s a0, fa0", "fcvt.w.s", "li t0, 0x40200000; fmv.w.x fa0, t0"),
        ("flw fa0, 0(a0)\nfadd.s fa0, fa0, fa0", "flw + fadd.s (load-use)", "la a0, self"),
    ]
    print("instruction                    cycles   (each: %d x %d, the loop's %d cycles taken off)" % (reps, n, empty))
    for body, name, setup in tests:
        c = _cycles_of("\n".join([body] * reps), n, setup)
        print("%-30s %6.1f" % (name, (c - empty) / (reps * n)))


def speed(n=2000):
    """sum of i*i for i < n: Python, then assembly"""
    def py(n):
        s = 0
        for i in range(n):
            s += i * i
        return s
    r1, c1, i1 = rv.bench(py, n)
    src = """
    li    a1, 0            # i
    li    a2, 0            # the sum, 64 bits: a3:a2
    li    a3, 0
1:  mul   t0, a1, a1       # i*i: low word
    mulhu t1, a1, a1       #      high word
    add   a2, a2, t0
    sltu  t2, a2, t0       # carry
    add   a3, a3, t1
    add   a3, a3, t2
    addi  a1, a1, 1
    blt   a1, a0, 1b
    mv    a0, a2
    mv    a1, a3
    ret
"""
    r2 = asm.run(src, n, ret="l")
    c2, i2 = rv.stats()
    print("sum of i*i for i < %d = %d" % (n, r1))
    print("Python   : %8d cycles, %8d instructions: %6.1f cycles per pass" % (c1, i1, c1 / n))
    print("assembly : %8d cycles, %8d instructions: %6.1f cycles per pass (same sum: %s)" % (c2, i2, c2 / n, r1 == r2))
    print("the assembly is %d times faster; Python runs %.0f machine instructions per pass" % (c1 // c2, i1 / n))


def primes(n=10000):
    """number of primes below n: sieve in Python, then the same sieve in assembly on a bytearray"""
    def py(n):
        s = bytearray(n)
        count = 0
        for i in range(2, n):
            if not s[i]:
                count += 1
                for j in range(i * i, n, i):
                    s[j] = 1
        return count
    r1, c1, _ = rv.bench(py, n)
    src = """
    # a0: the bytearray (zeros), a1: n.  Returns the number of primes below n.
    li    t0, 2            # i
    li    a2, 0            # count
1:  bge   t0, a1, 4f
    add   t1, a0, t0
    lbu   t2, 0(t1)
    bnez  t2, 3f
    addi  a2, a2, 1
    mul   t3, t0, t0       # j = i*i
2:  bge   t3, a1, 3f
    add   t1, a0, t3
    li    t2, 1
    sb    t2, 0(t1)
    add   t3, t3, t0
    j     2b
3:  addi  t0, t0, 1
    j     1b
4:  mv    a0, a2
    ret
"""
    r2 = asm.run(src, bytearray(n), n)
    c2, _ = rv.stats()
    print("primes below %d: Python %d in %d cycles (%.1f ms), assembly %d in %d cycles (%.2f ms): %d times faster"
          % (n, r1, c1, c1 / 25000, r2, c2, c2 / 25000, c1 // c2))


# ---------------------------------------------------------------------------------------------------- Mandelbrot


def _palette(maxit):
    p = array.array("H", [0] * (maxit + 1))
    for k in range(maxit):
        t = k / maxit
        r, g, b = int(9 * (1 - t) * t ** 3 * 31), int(15 * (1 - t) ** 2 * t ** 2 * 63), int(8.5 * (1 - t) ** 3 * t * 31)
        p[k] = (min(r, 31) << 11) | (min(g, 63) << 5) | min(b, 31)
    return p


MANDEL = """
    # a0: the iteration counts (bytes, w*h), a1: w, a2: h, a3: maxit
    # fa0: x0, fa1: y0, fa2: the step.  For each pixel: z = z*z + c until |z|^2 > 4 or maxit.
    li    t0, 0x40800000
    fmv.w.x ft11, t0       # 4.0
    fmv.s ft1, fa1         # ci
    li    t1, 0            # row
1:  fmv.s ft0, fa0         # cr
    li    t2, 0            # column
2:  fmv.w.x ft2, zero      # zr
    fmv.w.x ft3, zero      # zi
    li    t3, 0            # n
3:  fmul.s ft4, ft2, ft2   # zr^2
    fmul.s ft5, ft3, ft3   # zi^2
    fadd.s ft6, ft4, ft5
    flt.s t4, ft11, ft6    # |z|^2 > 4 ?
    bnez  t4, 4f
    fadd.s ft7, ft2, ft2   # 2*zr
%s
    fsub.s ft4, ft4, ft5
    fadd.s ft2, ft4, ft0   # zr = zr^2 - zi^2 + cr
    addi  t3, t3, 1
    blt   t3, a3, 3b
4:  sb    t3, 0(a0)
    addi  a0, a0, 1
    fadd.s ft0, ft0, fa2
    addi  t2, t2, 1
    blt   t2, a1, 2b
    fadd.s ft1, ft1, fa2
    addi  t1, t1, 1
    blt   t1, a2, 1b
    ret
"""
ZI_PLAIN = """    fmul.s ft7, ft7, ft3   # 2*zr*zi
    fadd.s ft3, ft7, ft1   # zi = 2*zr*zi + ci (two roundings, as Python)"""
ZI_FUSED = """    fmadd.s ft3, ft7, ft3, ft1   # zi = 2*zr*zi + ci in one step (one rounding)"""


def mandel(w=160, h=80, maxit=48, show=True):
    """the Mandelbrot set, w x h pixels: Python floats, then the same in F assembly (and with fmadd); the LCD"""
    step = 2.2 / h
    x0 = -0.65 - step * w / 2
    y0 = -step * h / 2

    def py(out):
        k = 0
        ci = y0
        for row in range(h):
            cr = x0
            for col in range(w):
                zr = zi = 0.0
                n = 0
                while n < maxit:
                    zr2, zi2 = zr * zr, zi * zi
                    if zr2 + zi2 > 4.0:
                        break
                    zi = 2.0 * zr * zi + ci
                    zr = zr2 - zi2 + cr
                    n += 1
                out[k] = n
                k += 1
                cr += step
            ci += step
        return out
    a = bytearray(w * h)
    _, c1, _ = rv.bench(py, a)
    b = bytearray(w * h)
    asm.run(MANDEL % ZI_PLAIN, b, w, h, maxit, x0, y0, step)
    c2, _ = rv.stats()
    f = bytearray(w * h)
    asm.run(MANDEL % ZI_FUSED, f, w, h, maxit, x0, y0, step)
    c3, _ = rv.stats()
    print("%d x %d pixels, up to %d iterations each" % (w, h, maxit))
    print("  Python            %7.3f s" % (c1 / 25e6))
    print("  F assembly        %7.3f s  %4d times faster, %d of %d pixels as in Python"
          % (c2 / 25e6, c1 // c2, sum(1 for i in range(w * h) if a[i] == b[i]), w * h))
    print("  with fmadd.s      %7.3f s  %4d pixels differ from Python: one rounding instead of two"
          % (c3 / 25e6, sum(1 for i in range(w * h) if a[i] != f[i])))
    if show:
        draw(b, w, h, maxit)
        print("  on the LCD (board.lcd_blit)")


def draw(counts, w, h, maxit):
    """iteration counts -> colours -> the LCD"""
    pal = _palette(maxit)
    pix = array.array("H", [0] * (w * h))
    for i in range(w * h):
        pix[i] = pal[counts[i]]
    board.lcd_init()
    board.lcd_blit(0, 0, w, h, pix)


def zoom(cx=-0.65, cy=0.0, size=2.2, maxit=48):
    """the Mandelbrot set on the whole LCD (160 x 80), F assembly only: centre cx + i cy, height size"""
    w, h = 160, 80
    step = size / h
    b = bytearray(w * h)
    asm.run(MANDEL % ZI_FUSED, b, w, h, maxit, cx - step * w / 2, cy - step * h / 2, step)
    c, n = rv.stats()
    draw(b, w, h, maxit)
    print("centre %g%+gi, height %g, %d iterations: %.3f s, %d instructions (%d in the set)"
          % (cx, cy, size, maxit, c / 25e6, n, sum(1 for v in b if v == maxit)))


def pi(n=100):
    """n decimal digits of pi with Machin's formula, pi = 16 atan(1/5) - 4 atan(1/239), in big integers"""
    unity = 10 ** (n + 10)

    def atan_inv(x):                                   # atan(1/x) * unity
        s = t = unity // x
        x2, k, sign = x * x, 1, -1
        while t:
            t //= x2
            k += 2
            s += sign * (t // k)
            sign = -sign
        return s
    c0 = rv.cycles()
    p = (16 * atan_inv(5) - 4 * atan_inv(239)) // 10 ** 10
    c1 = rv.cycles()
    s = str(p)
    print(s[0] + "." + s[1:])
    print("(%d digits in %.2f s: big integers, 16-bit digits divided with the M extension)" % (n, (c1 - c0) / 25e6))
    return s


def inside(f=None, n=20):
    """the machine code of a built-in (C) function, from the SDRAM: rv.fsqrt by default"""
    f = f or rv.fsqrt
    a = rv.fun_addr(f)
    print("the built-in function is C code at 0x%08x; its first %d instructions:" % (a, n))
    asm.dis_at(a, n)
