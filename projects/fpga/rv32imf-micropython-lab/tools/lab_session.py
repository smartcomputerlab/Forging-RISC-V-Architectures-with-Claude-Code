#!/usr/bin/env python3
"""Runs the REPL lab without hardware: the boot ROM (boot/boot.hex) and the flash file (bitstream + MicroPython
image) in the instruction-level simulator (tools/mpysim.py: the core's instructions, traps and timer interrupt,
the exact binary32 arithmetic of tools/fp32.py with rounding modes and flags, the UART, the LCD model). Lines are
typed at the >>> prompt; each answer is checked for the expected text. Also Ctrl-C in a Python loop and in machine
code. The transcript goes to the terminal (and to --log FILE).

    python3 tools/lab_session.py boot/boot.hex fpga/icesugar_pro_micropython.bin [--log FILE] [--png FILE]
"""
import os
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import mpysim     # noqa: E402
import lcdmodel   # noqa: E402

# (line typed, texts the answer must contain)
SESSION = [
    ("1 + 1", ["2"]),
    ("2**100, -2**63", ["(1267650600228229401496703205376, -9223372036854775808)"]),
    ("12345678901 * 3, 10**18 // 7, -7 // 2, -7 % 2", ["(37037036703, 142857142857142857, -4, 1)"]),
    ("hex(0xDEADBEEF), 0xFFFF_FFFF_FFFF + 1", ["('0xdeadbeef', 281474976710656)"]),
    ("int(3.7e9), float(2**40), int(-2.5e18)", ["(3700000000, 1.099512e+12, -2499999995126611968)"]),
    ("rv.mulhu(0xFFFFFFFF, 0xFFFFFFFF), rv.mulh(-1, -1), rv.mulhsu(-1, 0xFFFFFFFF)", ["(4294967294, 0, -1)"]),
    ("rv.div(5, 0), rv.divu(5, 0), rv.rem(5, 0), rv.div(-2**31, -1), rv.rem(-2**31, -1)",
     ["(-1, 4294967295, 5, -2147483648, 0)"]),
    ("rv.div(-7, 2), rv.rem(-7, 2), rv.divu(-7, 2)", ["(-3, -1, 2147483644)"]),
    ("[hex(rv.bits(rv.fdiv(1.0, 3.0, m))) for m in range(5)]",
     ["['0x3eaaaaab', '0x3eaaaaaa', '0x3eaaaaaa', '0x3eaaaaab', '0x3eaaaaab']"]),
    ("rv.fdiv(1.0, 0.0), rv.flags()", ["(inf, 8)"]),
    ("rv.fdiv(0.0, 0.0), rv.flags()", ["(nan, 16)"]),
    ("rv.fmul(3e38, 10.0), rv.flags()", ["(inf, 5)"]),
    ("rv.fmul(1e-30, 1e-10), rv.flags()", ["(1e-40, 3)"]),
    ("rv.fadd(1.5, 2.5), rv.flags()", ["(4.0, 0)"]),
    ("rv.fsqrt(2.0), rv.flags(), rv.fsqrt(-1.0), rv.flags()", ["(1.414214, 1, nan, 16)"]),
    ("[rv.fcvt_w_s(x, m) for m in range(5) for x in (2.5, -2.5)]", ["[2, -2, 2, -2, 2, -3, 3, -2, 3, -3]"]),
    ("rv.fcvt_w_s(1e10), rv.flags(), rv.fcvt_wu_s(-1.0), rv.flags()", ["(2147483647, 16, 0, 16)"]),
    ("[rv.fclass(x) for x in (float('-inf'), -1.0, -1e-40, -0.0, 0.0, 1e-40, 1.0, float('inf'), rv.float(0x7f800001), float('nan'))]",
     ["[1, 2, 4, 8, 16, 32, 64, 128, 256, 512]"]),
    ("a = 1 + 2**-12; c = 1 + 2**-11; rv.fsub(rv.fmul(a, a), c), rv.fmsub(a, a, c)", ["(0.0, 5.960464e-08)"]),
    ("rv.fmin(float('nan'), 1.0), rv.fmin(0.0, -0.0), rv.fsgnjx(-3.0, -1.0)", ["(1.0, -0.0, 3.0)"]),
    ("o = rv.frm(2); x = 1/3; o = rv.frm(0); hex(rv.bits(x)), hex(rv.bits(1/3))", ["('0x3eaaaaaa', '0x3eaaaaab')"]),
    ("import asm", []),
    ("asm.run('li a0, 42; ret')", ["42"]),
    ("asm.run('add a0, a0, a1; ret', 40, 2), asm.run('fmul.s fa0, fa0, fa1; ret', 1.5, 4.0, ret='f')", ["(42, 6.0)"]),
    ("asm.run('mul a2, a0, a1; mulhu a1, a0, a1; mv a0, a2; ret', 0xFFFFFFFF, 0xFFFFFFFF, ret='L') == 0xFFFFFFFF**2",
     ["True"]),
    ("hex(asm.word('fmadd.s fa0, fa1, fa2, fa3, rtz')), asm.text(0x00b50533)", ["('0x68c59543', 'add a0, a0, a1')"]),
    ("asm.dis(asm.asm('1: addi a0, a0, -1\\nbnez a0, 1b\\nret'))",
     ["0:  fff50513  addi a0, a0, -1", "4:  fe051ee3  bnez a0, 0x0", "8:  00008067  ret"]),
    ("asm.run('li a7, 1; li a0, -12345; ecall; li a7, 11; li a0, 10; ecall; li a7, 34; li a0, 0xCAFE; ecall; li a0, 7; ret')",
     ["-12345\n0x0000cafe7"]),
    ("asm.run('li a0, 3; li s0, 77; ebreak; ret')", ["ebreak at code+0x8:", "s0=77(0x4d)", "a0=3", "3"]),
    ("asm.run('fence.i; ret')", ["RuntimeError: illegal instruction at code+0x0 (mcause 2, mtval 0x0000100f)"]),
    ("asm.run('li a0, 0x80000001; lw a0, 0(a0); ret')",
     ["RuntimeError: load address misaligned at code+0x8 (mcause 4, mtval 0x80000001)"]),
    ("asm.run('auipc a0, 0; addi a0, a0, 10; jr a0')", ["instruction address misaligned at code+0x8 (mcause 0"]),
    ("asm.run('csrw cycle, zero; ret')", ["illegal instruction at code+0x0 (mcause 2, mtval 0xc0001073)"]),
    ("asm.run('1: j 1b', timeout=50)", ["RuntimeError: time-out after 50 ms, at code+0x0"]),
    ("asm.run('csrr a0, misa; ret', ret='u') == 0x40001120", ["True"]),
    ("buf = bytearray(b'hello'); asm.run('lbu a0, 1(a0); ret', buf)", ["101"]),
    ("asm.run('li t0, 0x41; sb t0, 0(a0); ret', buf); buf", ["bytearray(b'Aello')"]),
    ("import array; v = array.array('f', [1.0, 2.0, 3.0]); asm.run(DOT, v, v, 3, ret='f')", ["14.0"]),
    ("x = rv.cycles(); y = rv.cycles(); 0 < y - x < 5000", ["True"]),
    ("r = rv.bench(sum, range(1000)); r[0], r[1] >= r[2] > 1000", ["(499500, True)"]),
    ("rv.peek(0x10000008) & 1, rv.peek(rv.addr(buf), 1)", ["(1, 65)"]),
    ("rv.peek(0x10000001)", ["ValueError"]),
    ("hex(rv.fun_addr(rv.fsqrt))[:4]", ["'0x80'"]),
    ("import lab", []),
    ("lab.pi(50)", ["3.14159265358979323846264338327950288419716939937510"]),
    ("lab.m_ext()", ["mulhu", "0xfffffffe", "-2147483648", "4294967289 // 2 = 2147483644", "Division rounds to zero"]),
    ("lab.f_ext()", ["RNE  0x3eaaaaab = 0.3333333432674407958984375  NX", "RDN  0x3eaaaaaa = 0.333333313465118408203125  NX", "1 / 0              = inf            DZ",
                     "0 / 0              = nan            NV", "3e38 * 10          = inf            OF NX",
                     "1e-30 * 1e-10      = 1e-40          UF NX", "signalling NaN", "fmsub (one step): 5.960464e-08",
                     "rv.fmin(nan, 1.0) = 1.0"]),
    ("lab.isa()", ["RV32IMF", "FS = 3", "1/3 is exactly 0.3333333432674407958984375", "2**100 = 1267650600228229401496703205376", "30! = 265252859812191058636308480000000", "epsilon 1.19209e-07"]),
    ("lab.hello()", ["Hello from RV32IMF machine code", "1! 2! 3! 4! 5! 6! 7! 8! 9! 10! 11! 12! ", "ebreak at code+",
                     "a0=479001600(0x1c8cfc00)", "4.790016e+08", "returned 479001600"]),
    ("lab.traps()", ["fence.i (no Zifencei in this core)       -> illegal instruction", "amoadd.w",
                     "load address misaligned", "store address misaligned", "instruction address misaligned",
                     "a write to a read-only CSR (cycle)       -> illegal instruction",
                     "-> ecall with an unknown service (a7) at code+0x4",
                     "time-out after 300 ms"]),
    ("lab.speed(300)", ["sum of i*i for i < 300 = 8955050", "same sum: True"]),
    ("lab.primes(2000)", ["primes below 2000: Python 303 in", "assembly 303 in"]),
    ("lab.mandel(40, 20, 24)", ["40 x 20 pixels", "800 of 800 pixels as in Python", "on the LCD"]),
    ("lab.inside(rv.fsqrt, 40)", ["csrw fflags, zero", "fsqrt.s fa0, fs0", "csrr a1, fflags"]),
    ("lab.exact(rv.float(0x3dcccccd)), lab.exact(rv.float(0x80000002)), lab.exact(rv.float(0x7f7fffff))", ["('0.100000001490116119384765625', '-0.0000000000000000000000000000000000000000000028025969286496341418474591665798322625605238837530315435141365677795821653717212029732763767242431640625', '340282346638528859811704183484516925440')"]),
    ("lab.latency(4, 10)", ["div  (sequential divider)", "fsqrt.s"]),
]

DOT = """
    fmv.w.x fa0, zero
1:  flw   ft0, 0(a0)
    flw   ft1, 0(a1)
    fmadd.s fa0, ft0, ft1, fa0
    addi  a0, a0, 4
    addi  a1, a1, 4
    addi  a2, a2, -1
    bnez  a2, 1b
    ret"""


def main():
    args = sys.argv[1:]
    log = png = None
    if "--log" in args:
        log = args[args.index("--log") + 1]
    if "--png" in args:
        png = args[args.index("--png") + 1]
    sim = mpysim.load(args[0], args[1])
    out = lambda: "".join(sim.uart)
    P = []

    def run_until(cond, limit_steps=400_000_000, what="?"):
        n = 0
        while not cond():
            for _ in range(20000):
                sim.step()
            n += 20000
            if n > limit_steps:
                raise SystemExit("FAIL: waiting for %s; terminal:\n%s" % (what, out()[-2000:]))

    t0 = time.time()
    run_until(lambda: ">>> " in out(), what="the prompt")
    print(out().replace("\r\n", "\n"), end="")
    print("[booted in %.0f s of simulation, %d instructions]" % (time.time() - t0, sim.instret))

    def type_line(line):
        for ch in line + "\r":
            sim.receive(ord(ch))
            for _ in range(300):
                sim.step()

    def repl(line, expect):
        n = out().count(">>> ")
        start = len(out())
        type_line(line)
        run_until(lambda: out().count(">>> ") > n, what="the answer to %r" % line)
        ans = out()[start:]
        shown = ans.replace("\r\n", "\n")
        print(shown, end="")
        for e in expect:
            if e not in ans:
                P.append("%r: no %r in the answer" % (line, e))

    repl("DOT = %r" % DOT, [])
    for line, expect in SESSION:
        repl(line, expect)

    # Ctrl-C in a Python loop
    n = out().count(">>> ")
    type_line("while True: pass")
    type_line("")
    for _ in range(300):
        sim.step()
    run_until(lambda: sim.instret > 0 and out().endswith("... ") is False, 2_000_000, "the loop")
    for _ in range(200000):
        sim.step()
    sim.receive(3)
    run_until(lambda: out().count(">>> ") > n, 50_000_000, "KeyboardInterrupt (Python loop)")
    if "KeyboardInterrupt" not in out()[-200:]:
        P.append("Ctrl-C in a Python loop: %r" % out()[-200:])
    print(out()[-120:].replace("\r\n", "\n"), end="")
    # Ctrl-C in machine code (no time-out)
    n = out().count(">>> ")
    type_line("asm.run('1: j 1b', timeout=0)")
    for _ in range(3000000):
        sim.step()
    sim.receive(3)
    run_until(lambda: out().count(">>> ") > n, 50_000_000, "KeyboardInterrupt (machine code)")
    if "KeyboardInterrupt" not in out()[-200:]:
        P.append("Ctrl-C in machine code: %r" % out()[-200:])
    print(out()[-120:].replace("\r\n", "\n"), end="")
    repl("asm.run('li a0, 5; ret')", ["5"])                  # and everything still works
    if log:
        open(log, "w").write(out().replace("\r\n", "\n"))
    if png:
        lcdmodel.save_png(sim.lcd.frame, png) if hasattr(lcdmodel, "save_png") else None
    print("\n[%d lines typed, %.0f s, %d instructions simulated]" % (len(SESSION) + 4, time.time() - t0, sim.instret))
    for p in P:
        print("FAIL: " + p)
    print("PASS" if not P else "FAIL")
    sys.exit(1 if P else 0)


if __name__ == "__main__":
    main()
