#!/usr/bin/env python3
"""Checks micropython/asm.py (the board's assembler and disassembler) against LLVM (llvm-mc, llvm-objcopy).

  1. Assembler: a program with every RV32IMF / Zicsr instruction (random registers and immediates, all rounding
     modes), the pseudo-instructions, labels both ways, local labels, la, .word / .float / .string / .align,
     is assembled by asm.asm and by llvm-mc: the bytes must be the same.
  2. Disassembler: random words (and the words of 1.) are disassembled by asm.text; every text is assembled
     again (by llvm-mc): the same word, or ".word" exactly when LLVM does not know the instruction either.
  3. Errors: bad statements raise AsmError with the line number.

    python3 tools/asm_check.py
"""
import os
import random
import struct
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "micropython"))
import asm  # noqa: E402

TRIPLE = ["-triple=riscv32", "-mattr=+m,+f,+zicsr,+zifencei,-relax,-c"]
rnd = random.Random(1)
X = asm._X
F = asm._F


def llvm_bytes(src):
    d = tempfile.mkdtemp()
    s, o, b = (os.path.join(d, n) for n in ("t.s", "t.o", "t.bin"))
    open(s, "w").write(".option norvc\n.option norelax\n" + src + "\n")
    r = subprocess.run(["llvm-mc"] + TRIPLE + ["-filetype=obj", "-o", o, s], capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError(r.stderr)
    subprocess.check_call(["llvm-objcopy", "-O", "binary", "-j", ".text", o, b])
    return open(b, "rb").read()


def llvm_one(text):
    """encoding of one instruction by llvm-mc, or None if LLVM refuses it"""
    r = subprocess.run(["llvm-mc"] + TRIPLE + ["-show-encoding"], input=text + "\n", capture_output=True, text=True)
    if r.returncode or "encoding:" not in r.stdout:
        return None
    enc = r.stdout.split("encoding:")[1].split("[")[1].split("]")[0]
    bs = bytes(int(x, 16) for x in enc.split(","))
    return struct.unpack("<I", bs)[0] if len(bs) == 4 else None


def xr():
    return rnd.choice(X + ["x%d" % rnd.randrange(32)])


def fr():
    return rnd.choice(F + ["f%d" % rnd.randrange(32)])


def imm12():
    return rnd.choice([0, 1, -1, 2047, -2048, rnd.randrange(-2048, 2048)])


def program():
    lines = ["start:", "1:"]
    for m, d in sorted(asm._OPS.items()):
        fmt, kinds = d[0], d[4]
        for _ in range(6):
            ops = []
            for k in kinds:
                if k == "x":
                    ops.append(xr())
                elif k == "f":
                    ops.append(fr())
                elif k == "i":
                    if fmt == "SH":
                        ops.append(str(rnd.randrange(32)))
                    elif fmt == "U":
                        ops.append(str(rnd.choice([0, 1, 0xFFFFF, rnd.randrange(1 << 20)])))
                    else:
                        ops.append(str(imm12()))
                elif k == "m":
                    ops.append("%d(%s)" % (imm12(), xr()))
                elif k == "l":
                    ops.append(rnd.choice(["start", "end", "mid", "1b", "1f"]))
                elif k == "c":
                    ops.append(rnd.choice(list(asm.CSR) + [str(rnd.randrange(4096))]))
                elif k == "u":
                    ops.append(str(rnd.randrange(32)))
                elif k == "r":
                    if rnd.random() < 0.6:
                        ops.append(rnd.choice(list(asm.RM)))
            lines.append("    %s %s" % (m, ", ".join(ops)))
        if m == "csrrw":
            lines.append("1:")
        if m == "fsqrt.s":
            lines.append("mid:")
    for m in ("ecall", "ebreak", "fence", "fence.i", "mret", "wfi", "nop", "ret"):
        lines.append("    " + m)
    pseudo = [
        "li a0, 0", "li a0, -1", "li a1, 2047", "li a2, -2048", "li a2, -2049", "li a3, 0x12345678",
        "li a4, 0xFFFFF800", "li a5, 0x80000000", "li t0, 0x7FFFFFFF", "li t1, 0x1000", "li t2, 'A'",
        "mv a0, a1", "not a0, a1", "neg a0, a1", "seqz a0, a1", "snez a0, a1", "sltz a0, a1", "sgtz a0, a1",
        "beqz a0, start", "bnez a0, end", "blez a0, mid", "bgez a0, 1b", "bltz a0, 1f", "bgtz a0, start",
        "bgt a0, a1, end", "ble a0, a1, start", "bgtu a0, a1, mid", "bleu a0, a1, end",
        "j start", "j end", "jal start", "jal ra, end", "jr t0", "jalr t1", "jalr ra, 8(t1)",
        "csrr a0, cycle", "csrw mscratch, a1", "csrs mie, a2", "csrc mie, a2", "csrwi fflags, 3", "csrsi frm, 1",
        "csrci fflags, 31", "rdcycle a0", "rdcycleh a1", "rdinstret a2", "rdinstreth a3", "frcsr a0", "fscsr a1",
        "fscsr a0, a1", "frrm a0", "fsrm a1", "fsrm a0, a1", "frflags a0", "fsflags a1", "fsflags a0, a1",
        "fsrmi 2", "fsrmi a0, 3", "fsflagsi 0", "fsflagsi a0, 5", "fmv.s fa0, fa1", "fabs.s fa0, fa1",
        "fneg.s fa0, fa1", "la a0, start", "la a1, end", "la a2, data",
    ]
    lines += ["    " + p for p in pseudo]
    lines += ["1:", "end:", "    nop", "data:", "    .word 1, -1, 0x12345678, start", "    .float 1.5, -0.1, 3e38",
              "    .string \"hi\\n\"", "    .align 2", "    .space 8", "    .asciz \"x\"", "    .align 4", "    ret"]
    return "\n".join(lines)


def main():
    P = []
    src = program()
    mine = asm.asm(src)
    theirs = llvm_bytes(src)
    n = len(src.splitlines())
    if mine != theirs:
        for i in range(0, min(len(mine), len(theirs)), 4):
            if mine[i:i + 4] != theirs[i:i + 4]:
                a, b = struct.unpack("<I", mine[i:i + 4])[0], struct.unpack("<I", theirs[i:i + 4])[0]
                P.append("assembler: at +0x%x %08x (asm.py) vs %08x (llvm-mc): llvm text %s" % (i, a, b, asm.text(b)))
                if len(P) > 8:
                    break
        if len(mine) != len(theirs):
            P.append("assembler: %d bytes vs %d" % (len(mine), len(theirs)))
    print("1. assembler: %d lines, %d bytes, %s" % (n, len(mine), "same bytes as llvm-mc" if mine == theirs else "DIFFERENT"))

    # 2. disassembler: the instruction words of the program, and random words of every major opcode
    words = [struct.unpack("<I", mine[i:i + 4])[0] for i in range(0, len(mine) - 3, 4)]
    words = words[:words.index(1)] if 1 in words else words              # (up to the data)
    opcodes = [0x37, 0x17, 0x6F, 0x67, 0x63, 0x03, 0x23, 0x13, 0x33, 0x73, 0x07, 0x27, 0x43, 0x47, 0x4B, 0x4F,
               0x53, 0x0F]
    for _ in range(1500):
        w = rnd.getrandbits(32)
        w = (w & ~0x7F) | rnd.choice(opcodes)
        if (w & 0x7F) == 0x53:
            w = (w & 0x01FFFFFF) | (rnd.choice([0, 4, 8, 0xC, 0x2C, 0x10, 0x14, 0x50, 0x60, 0x68, 0x70, 0x78, 0x7F]) << 25)
            if rnd.random() < 0.7:
                w &= ~(0x1F << 20) if (w >> 25) in (0x2C, 0x70, 0x78) else ~0
        words.append(w)
    known_lines, unknown = [], 0
    for k, w in enumerate(words):
        pc = 4 * len(known_lines)
        t = asm.text(w, pc)
        if t.startswith(".word"):
            # LLVM must not know it either
            r = subprocess.run(["llvm-mc"] + TRIPLE + ["--disassemble"],
                               input="0x%02x 0x%02x 0x%02x 0x%02x\n" % tuple(struct.pack("<I", w)),
                               capture_output=True, text=True)
            ins = [l.strip() for l in r.stdout.splitlines() if l.strip() and not l.strip().startswith(".text")]
            if "invalid instruction" not in r.stderr and ins and not (ins[-1].split()[0] in ("slli", "srli", "srai")
                                                                     and int(ins[-1].split(",")[-1]) >= 32):
                P.append("dis: %08x is %r for LLVM, .word for asm.py" % (w, ins[-1]))
            unknown += 1
            continue
        # asm.py assembles its own text back to the same word (targets: absolute, with pc)
        try:
            back = struct.unpack("<I", asm.asm("\n".join(["nop"] * (pc // 4) + [t]))[pc:pc + 4])[0]
        except asm.AsmError as e:
            back = "error %s" % e
        if back != w:
            P.append("dis: %08x -> %r -> asm.py %s" % (w, t, back if isinstance(back, str) else "%08x" % back))
        tt = t
        if t.split()[0] in ("j", "jal", "beq", "bne", "blt", "bge", "bltu", "bgeu", "beqz", "bnez") and "0x" in t:
            head, tgt = t.rsplit(" ", 1)
            tt = "%s . + %d" % (head, ((int(tgt, 16) - pc + 2 ** 31) & 0xFFFFFFFF) - 2 ** 31)
        known_lines.append((w, t, tt))
    # every text, assembled by llvm-mc in one file, at the same addresses
    theirs = llvm_bytes("\n".join(tt for _, _, tt in known_lines))
    for k, (w, t, tt) in enumerate(known_lines):
        ref = struct.unpack("<I", theirs[4 * k:4 * k + 4])[0]
        if ref != w:
            P.append("dis: %08x -> %r -> llvm-mc %08x" % (w, t, ref))
    known = len(known_lines)
    print("2. disassembler: %d words decoded and re-assembled by llvm-mc and asm.py, %d left as .word (LLVM agrees)"
          % (known, unknown))

    # li: the value of the expansion (lui + addi) for many values
    for v in [0, 1, -1, 2047, 2048, -2048, -2049, 0x7FF, 0x800, 0xFFF, 0x1000, 0x7FFFF800, 0x7FFFFFFF, -2 ** 31,
              2 ** 32 - 1, 0x80000800] + [rnd.randrange(-2 ** 31, 2 ** 32) for _ in range(3000)]:
        code = asm.asm("li a0, %d" % v)
        r = 0
        for i in range(0, len(code), 4):
            w = struct.unpack("<I", code[i:i + 4])[0]
            if w & 0x7F == 0x37:
                r = w & 0xFFFFF000
            else:
                src = r if (w >> 15) & 31 else 0
                r = (src + asm._sx(w >> 20, 12)) & 0xFFFFFFFF
        if r != v & 0xFFFFFFFF or len(code) > 8:
            P.append("li a0, %d gives 0x%08x in %d instructions" % (v, r, len(code) // 4))
    print("   li: 3016 values, each in 1 or 2 instructions, the right value")

    # 3. errors
    for src, want in [("addi a0, a1", "line 1"), ("nop\nfoo a0", "line 2: unknown instruction"),
                      ("addi a0, a1, 5000", "out of range"), ("beq a0, a1, nowhere", "unknown label"),
                      ("fadd.s fa0, fa1, a2", "not a float register"), ("lw a0, a1", "offset(register)"),
                      ("x:\nx:", "twice"), ("fadd.s fa0, fa1, fa2, xyz", "rounding mode"), ("j 1f", "local label")]:
        try:
            asm.asm(src)
            P.append("no error for %r" % src)
        except asm.AsmError as e:
            if want not in str(e):
                P.append("error for %r: %s (expected %r)" % (src, e, want))
    print("3. errors: 9 bad sources give AsmError with the line")
    for p in P:
        print("FAIL: " + p)
    print("PASS" if not P else "FAIL")
    sys.exit(1 if P else 0)


if __name__ == "__main__":
    main()
