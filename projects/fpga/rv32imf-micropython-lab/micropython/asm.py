# asm: an RV32IMF assembler and disassembler, small enough for the MicroPython of the board.
#
#   asm.asm(src)                  machine code (bytes) of the source: instructions, labels, pseudo-instructions
#   asm.run(src, *args, ret='i')  assembles and runs it (rv.exec): integers / buffers -> a0..a7, floats -> fa0..fa7
#                                 (assembled for the address of rv.exec's code buffer: ".word label" is absolute)
#   asm.dis(code, addr=0)         prints the instructions of machine code (bytes, or a list of 32-bit words)
#   asm.dis_at(addr, n)           prints n instructions from memory (e.g. MicroPython's own code in the SDRAM)
#   asm.word(text)                the 32-bit encoding of one instruction; asm.text(word): one instruction as text
#
# Source: one statement per line (or several, separated by ';'), '#' starts a comment. Registers: x0..x31 or ABI
# names (zero ra sp gp tp t0-t6 s0-s11 fp a0-a7), f0..f31 or ft0-ft11 fs0-fs11 fa0-fa7. Labels: "name:", and the
# local numeric labels "1:" used as "1b" (backwards) or "1f" (forwards). Numbers: 42, -7, 0x2a, 0b101, 'A'.
# All of RV32I, M, F and Zicsr; ECALL, EBREAK, FENCE, FENCE.I (the core has no FENCE.I: an illegal instruction),
# MRET, WFI. Rounding modes as last operand (rne rtz rdn rup rmm dyn). Pseudo-instructions: nop li la mv not neg
# seqz snez sltz sgtz beqz bnez blez bgez bltz bgtz bgt ble bgtu bleu j jr ret call tail csrr csrw csrs csrc csrwi
# csrsi csrci rdcycle rdcycleh rdinstret rdinstreth frcsr fscsr frrm fsrm frflags fsflags fsrmi fsflagsi fmv.s
# fabs.s fneg.s. Directives: .word .float .string/.asciz .space .align .equ name, value.
#
# This file also runs on a PC (Python 3): asm.asm and asm.dis need no board.
import struct

try:
    import rv
except ImportError:
    rv = None

_X = "zero ra sp gp tp t0 t1 t2 s0 s1 a0 a1 a2 a3 a4 a5 a6 a7 s2 s3 s4 s5 s6 s7 s8 s9 s10 s11 t3 t4 t5 t6".split()
_F = ("ft0 ft1 ft2 ft3 ft4 ft5 ft6 ft7 fs0 fs1 fa0 fa1 fa2 fa3 fa4 fa5 fa6 fa7 fs2 fs3 fs4 fs5 fs6 fs7 fs8 fs9 "
      "fs10 fs11 ft8 ft9 ft10 ft11").split()
_XREG = {}
_FREG = {}
for _i in range(32):
    _XREG["x%d" % _i] = _i
    _XREG[_X[_i]] = _i
    _FREG["f%d" % _i] = _i
    _FREG[_F[_i]] = _i
_XREG["fp"] = 8

CSR = {"fflags": 1, "frm": 2, "fcsr": 3, "mstatus": 0x300, "misa": 0x301, "mie": 0x304, "mtvec": 0x305,
       "mstatush": 0x310, "mscratch": 0x340, "mepc": 0x341, "mcause": 0x342, "mtval": 0x343, "mip": 0x344,
       "mcycle": 0xB00, "minstret": 0xB02, "mcycleh": 0xB80, "minstreth": 0xB82, "cycle": 0xC00, "time": 0xC01,
       "instret": 0xC02, "cycleh": 0xC80, "timeh": 0xC81, "instreth": 0xC82, "mvendorid": 0xF11, "marchid": 0xF12,
       "mimpid": 0xF13, "mhartid": 0xF14}
_CSRNAME = {}
for _k in CSR:
    _CSRNAME[CSR[_k]] = _k
RM = {"rne": 0, "rtz": 1, "rdn": 2, "rup": 3, "rmm": 4, "dyn": 7}
_RMNAME = ["rne", "rtz", "rdn", "rup", "rmm", "rm5", "rm6", "dyn"]

# name: (format, opcode, funct3, funct7 or rs2, operands)   operands: x / f registers, i immediate, m offset(base),
# l label, c csr, u 5-bit immediate, r an optional rounding mode
_OPS = {
    "lui": ("U", 0x37, 0, 0, "xi"), "auipc": ("U", 0x17, 0, 0, "xi"), "jal": ("J", 0x6F, 0, 0, "xl"),
    "jalr": ("I", 0x67, 0, 0, "xm"),
    "beq": ("B", 0x63, 0, 0, "xxl"), "bne": ("B", 0x63, 1, 0, "xxl"), "blt": ("B", 0x63, 4, 0, "xxl"),
    "bge": ("B", 0x63, 5, 0, "xxl"), "bltu": ("B", 0x63, 6, 0, "xxl"), "bgeu": ("B", 0x63, 7, 0, "xxl"),
    "lb": ("I", 0x03, 0, 0, "xm"), "lh": ("I", 0x03, 1, 0, "xm"), "lw": ("I", 0x03, 2, 0, "xm"),
    "lbu": ("I", 0x03, 4, 0, "xm"), "lhu": ("I", 0x03, 5, 0, "xm"),
    "sb": ("S", 0x23, 0, 0, "xm"), "sh": ("S", 0x23, 1, 0, "xm"), "sw": ("S", 0x23, 2, 0, "xm"),
    "addi": ("I", 0x13, 0, 0, "xxi"), "slti": ("I", 0x13, 2, 0, "xxi"), "sltiu": ("I", 0x13, 3, 0, "xxi"),
    "xori": ("I", 0x13, 4, 0, "xxi"), "ori": ("I", 0x13, 6, 0, "xxi"), "andi": ("I", 0x13, 7, 0, "xxi"),
    "slli": ("SH", 0x13, 1, 0x00, "xxi"), "srli": ("SH", 0x13, 5, 0x00, "xxi"), "srai": ("SH", 0x13, 5, 0x20, "xxi"),
    "add": ("R", 0x33, 0, 0x00, "xxx"), "sub": ("R", 0x33, 0, 0x20, "xxx"), "sll": ("R", 0x33, 1, 0, "xxx"),
    "slt": ("R", 0x33, 2, 0, "xxx"), "sltu": ("R", 0x33, 3, 0, "xxx"), "xor": ("R", 0x33, 4, 0, "xxx"),
    "srl": ("R", 0x33, 5, 0x00, "xxx"), "sra": ("R", 0x33, 5, 0x20, "xxx"), "or": ("R", 0x33, 6, 0, "xxx"),
    "and": ("R", 0x33, 7, 0, "xxx"),
    "mul": ("R", 0x33, 0, 1, "xxx"), "mulh": ("R", 0x33, 1, 1, "xxx"), "mulhsu": ("R", 0x33, 2, 1, "xxx"),
    "mulhu": ("R", 0x33, 3, 1, "xxx"), "div": ("R", 0x33, 4, 1, "xxx"), "divu": ("R", 0x33, 5, 1, "xxx"),
    "rem": ("R", 0x33, 6, 1, "xxx"), "remu": ("R", 0x33, 7, 1, "xxx"),
    "csrrw": ("C", 0x73, 1, 0, "xcx"), "csrrs": ("C", 0x73, 2, 0, "xcx"), "csrrc": ("C", 0x73, 3, 0, "xcx"),
    "csrrwi": ("C", 0x73, 5, 0, "xcu"), "csrrsi": ("C", 0x73, 6, 0, "xcu"), "csrrci": ("C", 0x73, 7, 0, "xcu"),
    "flw": ("I", 0x07, 2, 0, "fm"), "fsw": ("S", 0x27, 2, 0, "fm"),
    "fmadd.s": ("R4", 0x43, 0, 0, "ffffr"), "fmsub.s": ("R4", 0x47, 0, 0, "ffffr"),
    "fnmsub.s": ("R4", 0x4B, 0, 0, "ffffr"), "fnmadd.s": ("R4", 0x4F, 0, 0, "ffffr"),
    "fadd.s": ("R", 0x53, 0, 0x00, "fffr"), "fsub.s": ("R", 0x53, 0, 0x04, "fffr"),
    "fmul.s": ("R", 0x53, 0, 0x08, "fffr"), "fdiv.s": ("R", 0x53, 0, 0x0C, "fffr"),
    "fsqrt.s": ("R2", 0x53, 0, 0x2C, "ffr", 0),
    "fsgnj.s": ("R", 0x53, 0, 0x10, "fff"), "fsgnjn.s": ("R", 0x53, 1, 0x10, "fff"),
    "fsgnjx.s": ("R", 0x53, 2, 0x10, "fff"), "fmin.s": ("R", 0x53, 0, 0x14, "fff"),
    "fmax.s": ("R", 0x53, 1, 0x14, "fff"),
    "fcvt.w.s": ("R2", 0x53, 0, 0x60, "xfr", 0), "fcvt.wu.s": ("R2", 0x53, 0, 0x60, "xfr", 1),
    "fmv.x.w": ("R2", 0x53, 0, 0x70, "xf", 0), "fclass.s": ("R2", 0x53, 1, 0x70, "xf", 0),
    "feq.s": ("R", 0x53, 2, 0x50, "xff"), "flt.s": ("R", 0x53, 1, 0x50, "xff"), "fle.s": ("R", 0x53, 0, 0x50, "xff"),
    "fcvt.s.w": ("R2", 0x53, 0, 0x68, "fxr", 0), "fcvt.s.wu": ("R2", 0x53, 0, 0x68, "fxr", 1),
    "fmv.w.x": ("R2", 0x53, 0, 0x78, "fx", 0),
}
_FIXED = {"ecall": 0x00000073, "ebreak": 0x00100073, "fence": 0x0FF0000F, "fence.i": 0x0000100F,
          "mret": 0x30200073, "wfi": 0x10500073, "nop": 0x00000013, "ret": 0x00008067}


class AsmError(Exception):
    pass


def _num(s, consts):
    s = s.strip()
    if s in consts:
        return consts[s]
    if len(s) == 3 and s[0] == "'" and s[2] == "'":
        return ord(s[1])
    neg = s.startswith("-")
    if neg or s.startswith("+"):
        s = s[1:].strip()
    if s in consts:
        v = consts[s]
    else:
        try:
            v = int(s, 0)
        except ValueError:
            raise AsmError("not a number: %s" % s)
    return -v if neg else v


def _split_ops(s):
    """operands separated by commas (not inside quotes)"""
    out, cur, q = [], "", False
    for ch in s:
        if ch == '"':
            q = not q
        if ch == "," and not q:
            out.append(cur.strip())
            cur = ""
        else:
            cur += ch
    if cur.strip():
        out.append(cur.strip())
    return out


def _string(s):
    s = s.strip()
    if len(s) < 2 or s[0] != '"' or s[-1] != '"':
        raise AsmError("a string in quotes: %s" % s)
    s = s[1:-1]
    out, i = bytearray(), 0
    esc = {"n": 10, "t": 9, "r": 13, "0": 0, "\\": 92, '"': 34}
    while i < len(s):
        if s[i] == "\\" and i + 1 < len(s):
            out.append(esc.get(s[i + 1], ord(s[i + 1])))
            i += 2
        else:
            out.extend(s[i].encode())
            i += 1
    return bytes(out)


def _pseudo(m, ops, consts):
    """expands a pseudo-instruction: a list of (mnemonic, operands), or None if m is not one"""
    def n(k):
        return len(ops) == k
    if m == "li" and n(2):
        v = _num(ops[1], consts)
        if not -0x80000000 <= v <= 0xFFFFFFFF:
            raise AsmError("li: the value does not fit 32 bits")
        v &= 0xFFFFFFFF
        if v >= 0x80000000:
            v -= 0x100000000
        if -2048 <= v < 2048:
            return [("addi", [ops[0], "zero", str(v)])]
        hi, lo = ((v + 0x800) >> 12) & 0xFFFFF, ((v & 0xFFF) ^ 0x800) - 0x800
        out = [("lui", [ops[0], str(hi)])]
        if lo:
            out.append(("addi", [ops[0], ops[0], str(lo)]))
        return out
    if m == "la" and n(2):
        return [("auipc", [ops[0], "%pcrel_hi " + ops[1]]), ("addi", [ops[0], ops[0], "%pcrel_lo " + ops[1]])]
    table = {
        "mv": (2, lambda o: [("addi", [o[0], o[1], "0"])]),
        "not": (2, lambda o: [("xori", [o[0], o[1], "-1"])]),
        "neg": (2, lambda o: [("sub", [o[0], "zero", o[1]])]),
        "seqz": (2, lambda o: [("sltiu", [o[0], o[1], "1"])]),
        "snez": (2, lambda o: [("sltu", [o[0], "zero", o[1]])]),
        "sltz": (2, lambda o: [("slt", [o[0], o[1], "zero"])]),
        "sgtz": (2, lambda o: [("slt", [o[0], "zero", o[1]])]),
        "beqz": (2, lambda o: [("beq", [o[0], "zero", o[1]])]),
        "bnez": (2, lambda o: [("bne", [o[0], "zero", o[1]])]),
        "blez": (2, lambda o: [("bge", ["zero", o[0], o[1]])]),
        "bgez": (2, lambda o: [("bge", [o[0], "zero", o[1]])]),
        "bltz": (2, lambda o: [("blt", [o[0], "zero", o[1]])]),
        "bgtz": (2, lambda o: [("blt", ["zero", o[0], o[1]])]),
        "bgt": (3, lambda o: [("blt", [o[1], o[0], o[2]])]),
        "ble": (3, lambda o: [("bge", [o[1], o[0], o[2]])]),
        "bgtu": (3, lambda o: [("bltu", [o[1], o[0], o[2]])]),
        "bleu": (3, lambda o: [("bgeu", [o[1], o[0], o[2]])]),
        "j": (1, lambda o: [("jal", ["zero", o[0]])]),
        "jr": (1, lambda o: [("jalr", ["zero", "0(%s)" % o[0]])]),
        "call": (1, lambda o: [("jal", ["ra", o[0]])]),
        "tail": (1, lambda o: [("jal", ["zero", o[0]])]),
        "csrr": (2, lambda o: [("csrrs", [o[0], o[1], "zero"])]),
        "csrw": (2, lambda o: [("csrrw", ["zero", o[0], o[1]])]),
        "csrs": (2, lambda o: [("csrrs", ["zero", o[0], o[1]])]),
        "csrc": (2, lambda o: [("csrrc", ["zero", o[0], o[1]])]),
        "csrwi": (2, lambda o: [("csrrwi", ["zero", o[0], o[1]])]),
        "csrsi": (2, lambda o: [("csrrsi", ["zero", o[0], o[1]])]),
        "csrci": (2, lambda o: [("csrrci", ["zero", o[0], o[1]])]),
        "rdcycle": (1, lambda o: [("csrrs", [o[0], "cycle", "zero"])]),
        "rdcycleh": (1, lambda o: [("csrrs", [o[0], "cycleh", "zero"])]),
        "rdinstret": (1, lambda o: [("csrrs", [o[0], "instret", "zero"])]),
        "rdinstreth": (1, lambda o: [("csrrs", [o[0], "instreth", "zero"])]),
        "frcsr": (1, lambda o: [("csrrs", [o[0], "fcsr", "zero"])]),
        "frrm": (1, lambda o: [("csrrs", [o[0], "frm", "zero"])]),
        "frflags": (1, lambda o: [("csrrs", [o[0], "fflags", "zero"])]),
        "fscsr": (1, lambda o: [("csrrw", ["zero", "fcsr", o[0]])]),
        "fsrm": (1, lambda o: [("csrrw", ["zero", "frm", o[0]])]),
        "fsflags": (1, lambda o: [("csrrw", ["zero", "fflags", o[0]])]),
        "fsrmi": (1, lambda o: [("csrrwi", ["zero", "frm", o[0]])]),
        "fsflagsi": (1, lambda o: [("csrrwi", ["zero", "fflags", o[0]])]),
        "fmv.s": (2, lambda o: [("fsgnj.s", [o[0], o[1], o[1]])]),
        "fabs.s": (2, lambda o: [("fsgnjx.s", [o[0], o[1], o[1]])]),
        "fneg.s": (2, lambda o: [("fsgnjn.s", [o[0], o[1], o[1]])]),
    }
    if m == "jal" and n(1):
        return [("jal", ["ra", ops[0]])]
    if m == "jalr" and n(1):
        return [("jalr", ["ra", "0(%s)" % ops[0]])]
    if m == "jalr" and n(3):
        return [("jalr", [ops[0], "%s(%s)" % (ops[2], ops[1])])]
    if m in ("fscsr", "fsrm", "fsflags") and n(2):
        return [("csrrw", [ops[0], {"fscsr": "fcsr", "fsrm": "frm", "fsflags": "fflags"}[m], ops[1]])]
    if m in ("fsrmi", "fsflagsi") and n(2):
        return [("csrrwi", [ops[0], {"fsrmi": "frm", "fsflagsi": "fflags"}[m], ops[1]])]
    if m in table and n(table[m][0]):
        return table[m][1](ops)
    return None


def _parse(src):
    """the statements: a list of (line number, label or None, mnemonic or None, operands)"""
    out = []
    lineno = 0
    for line in src.split("\n"):
        lineno += 1
        h = line.find("#")
        if h >= 0 and line[:h].count('"') % 2 == 0:
            line = line[:h]
        for st in line.split(";"):
            st = st.strip()
            while st:
                c = st.find(":")
                if c > 0 and " " not in st[:c].strip() and '"' not in st[:c] and "(" not in st[:c]:
                    out.append((lineno, st[:c].strip(), None, []))
                    st = st[c + 1:].strip()
                    continue
                sp = st.find(" ")
                tab = st.find("\t")
                if sp < 0 or (0 <= tab < sp):
                    sp = tab
                if sp < 0:
                    m, rest = st, ""
                else:
                    m, rest = st[:sp], st[sp + 1:]
                out.append((lineno, None, m.lower(), _split_ops(rest)))
                break
    return out


def _xr(s):
    r = _XREG.get(s.strip().lower())
    if r is None:
        raise AsmError("not an integer register: %s" % s)
    return r


def _fr(s):
    r = _FREG.get(s.strip().lower())
    if r is None:
        raise AsmError("not a float register: %s" % s)
    return r


def _mem(s, consts):
    s = s.strip()
    a, b = s.find("("), s.rfind(")")
    if a < 0 or b < a:
        raise AsmError("offset(register) expected: %s" % s)
    off = _num(s[:a], consts) if s[:a].strip() else 0
    return off, _xr(s[a + 1:b])


def _check(v, bits, what):
    if not -(1 << (bits - 1)) <= v < (1 << (bits - 1)):
        raise AsmError("%s out of range: %d" % (what, v))
    return v & ((1 << bits) - 1)


def _encode(m, ops, pc, labels, consts, local):
    """one instruction (no pseudo) -> 32-bit word"""
    if m in _FIXED and not ops:
        return _FIXED[m]
    d = _OPS.get(m)
    if d is None:
        raise AsmError("unknown instruction: %s" % m)
    fmt, opc, f3, f7, kinds = d[0], d[1], d[2], d[3], d[4]
    need = kinds.replace("r", "")
    has_rm = "r" in kinds
    if not (len(ops) == len(need) or (has_rm and len(ops) == len(need) + 1)):
        raise AsmError("%s: %d operands expected" % (m, len(need)))
    rm = 7
    if has_rm and len(ops) == len(need) + 1:
        rm = RM.get(ops[-1].strip().lower())
        if rm is None:
            raise AsmError("rounding mode: rne rtz rdn rup rmm dyn")
    if has_rm:
        f3 = rm

    def reg(k, s):
        return _fr(s) if kinds[k] == "f" else _xr(s)

    def target(s):                                       # a label, or an address (as the disassembler writes it)
        return ((_label(s, pc, labels, local, consts) - pc + 0x80000000) & 0xFFFFFFFF) - 0x80000000

    if fmt == "R":
        return (f7 << 25) | (reg(2, ops[2]) << 20) | (reg(1, ops[1]) << 15) | (f3 << 12) | (reg(0, ops[0]) << 7) | opc
    if fmt == "R2":
        return (f7 << 25) | (d[5] << 20) | (reg(1, ops[1]) << 15) | (f3 << 12) | (reg(0, ops[0]) << 7) | opc
    if fmt == "R4":
        return ((_fr(ops[3]) << 27) | (_fr(ops[2]) << 20) | (_fr(ops[1]) << 15) | (f3 << 12) |
                (_fr(ops[0]) << 7) | opc)
    if fmt == "SH":
        sh = _num(ops[2], consts)
        if not 0 <= sh < 32:
            raise AsmError("shift amount 0..31")
        return (f7 << 25) | (sh << 20) | (_xr(ops[1]) << 15) | (f3 << 12) | (_xr(ops[0]) << 7) | opc
    if fmt == "I":
        if kinds[1] == "m":
            off, rs1 = _mem(ops[1], consts)
        else:
            rs1 = _xr(ops[1])
            off = _imm(ops[2], pc, labels, consts, local)
        return (_check(off, 12, "immediate") << 20) | (rs1 << 15) | (f3 << 12) | (reg(0, ops[0]) << 7) | opc
    if fmt == "S":
        off, rs1 = _mem(ops[1], consts)
        v = _check(off, 12, "offset")
        return ((v >> 5) << 25) | (reg(0, ops[0]) << 20) | (rs1 << 15) | (f3 << 12) | ((v & 31) << 7) | opc
    if fmt == "B":
        off = target(ops[2])
        if off & 1:
            raise AsmError("odd branch offset")
        v = _check(off, 13, "branch offset")
        return (((v >> 12) & 1) << 31 | ((v >> 5) & 0x3F) << 25 | _xr(ops[1]) << 20 | _xr(ops[0]) << 15 |
                f3 << 12 | ((v >> 1) & 0xF) << 8 | ((v >> 11) & 1) << 7 | opc)
    if fmt == "U":
        v = _imm(ops[1], pc, labels, consts, local)
        if not -0x80000 <= v < 0x100000:
            raise AsmError("20-bit immediate out of range: %d" % v)
        return ((v & 0xFFFFF) << 12) | (_xr(ops[0]) << 7) | opc
    if fmt == "J":
        off = target(ops[1])
        v = _check(off, 21, "jump offset")
        return (((v >> 20) & 1) << 31 | ((v >> 1) & 0x3FF) << 21 | ((v >> 11) & 1) << 20 | ((v >> 12) & 0xFF) << 12 |
                _xr(ops[0]) << 7 | opc)
    if fmt == "C":
        c = ops[1].strip().lower()
        csr = CSR[c] if c in CSR else _num(c, consts)
        if not 0 <= csr < 4096:
            raise AsmError("CSR number 0..4095")
        if kinds[2] == "u":
            src = _num(ops[2], consts)
            if not 0 <= src < 32:
                raise AsmError("CSR immediate 0..31")
        else:
            src = _xr(ops[2])
        return (csr << 20) | (src << 15) | (f3 << 12) | (_xr(ops[0]) << 7) | opc
    raise AsmError("format %s" % fmt)


def _label(s, pc, labels, local, consts=None):
    s = s.strip()
    if s and (s[0] in "0123456789-+") and not (len(s) >= 2 and s[-1] in "fb" and s[:-1].isdigit()):
        return _num(s, consts or {}) & 0xFFFFFFFF
    if len(s) >= 2 and s[-1] in "fb" and s[:-1].isdigit():
        addrs = local.get(s[:-1], [])
        if s[-1] == "f":
            for a in addrs:
                if a > pc:
                    return a
        else:
            for k in range(len(addrs) - 1, -1, -1):
                if addrs[k] <= pc:
                    return addrs[k]
        raise AsmError("no local label %s" % s)
    if s in labels:
        return labels[s]
    raise AsmError("unknown label: %s" % s)


def _imm(s, pc, labels, consts, local):
    s = s.strip()
    if s.startswith("%pcrel_hi "):
        off = _label(s[10:], pc, labels, local) - pc
        return (off + 0x800) >> 12
    if s.startswith("%pcrel_lo "):
        off = _label(s[10:], pc - 4, labels, local) - (pc - 4)      # (the auipc is the instruction before)
        return ((off & 0xFFF) ^ 0x800) - 0x800
    return _num(s, consts)


def _size(m, ops, consts):
    """bytes of a statement (pass 1)"""
    if m == ".word":
        return 4 * len(ops)
    if m == ".float":
        return 4 * len(ops)
    if m in (".string", ".asciz"):
        return len(_string(ops[0])) + 1
    if m == ".space":
        return _num(ops[0], consts)
    p = _pseudo(m, ops, consts)
    return 4 * (len(p) if p else 1)


def asm(src, base=0):
    """the machine code of src, as bytes (base: the address of its first byte, for labels; branches are relative)"""
    stmts = _parse(src)
    labels, local, consts = {}, {}, {}
    pc = base
    for st in stmts:                                   # pass 1: addresses of the labels
        lineno, label, m, ops = st
        try:
            if label is not None:
                if label.isdigit():
                    local.setdefault(label, []).append(pc)
                elif label in labels:
                    raise AsmError("label %s twice" % label)
                else:
                    labels[label] = pc
            elif m == ".equ":
                consts[ops[0].strip()] = _num(ops[1], consts)
            elif m == ".align":
                a = 1 << _num(ops[0], consts)
                pc += (-pc) % a
            else:
                pc += _size(m, ops, consts)
        except AsmError as e:
            raise AsmError("line %d: %s" % (lineno, e))
    out = bytearray()
    pc = base
    for st in stmts:                                   # pass 2: the bytes
        lineno, label, m, ops = st
        if label is not None or m == ".equ":
            continue
        try:
            if m == ".word":
                for o in ops:
                    v = _num(o, consts) if o.strip() not in labels else labels[o.strip()]
                    out += struct.pack("<I", v & 0xFFFFFFFF)
            elif m == ".float":
                for o in ops:
                    out += struct.pack("<f", float(o))
            elif m in (".string", ".asciz"):
                out += _string(ops[0]) + b"\0"
            elif m == ".space":
                out += bytes(_num(ops[0], consts))
            elif m == ".align":                         # zeros to a multiple of 4, then NOPs (as LLVM does)
                a = 1 << _num(ops[0], consts)
                while (base + len(out)) % a:
                    out += b"\x13\0\0\0" if (base + len(out)) % 4 == 0 and a >= 4 else b"\0"
            else:
                p = _pseudo(m, ops, consts) or [(m, ops)]
                for mm, oo in p:
                    if (base + len(out)) & 3:
                        raise AsmError("instruction not at a multiple of 4 (put .align 2 after data)")
                    out += struct.pack("<I", _encode(mm, oo, base + len(out), labels, consts, local))
        except AsmError as e:
            raise AsmError("line %d: %s" % (lineno, e))
        pc = base + len(out)
    return bytes(out)


def word(text):
    """the encoding of one instruction"""
    return struct.unpack("<I", asm(text)[:4])[0]


def run(src, *args, ret="i", timeout=10000):
    """assembles src and runs it on the core (rv.exec); the code must end with ret (or ecall with a7 = 10)"""
    return rv.exec(asm(src, rv.code_addr()), *args, ret=ret, timeout=timeout)


# ---------------------------------------------------------------------------------------------------- disassembler

def _sx(v, bits):
    return v - (1 << bits) if v & (1 << (bits - 1)) else v


_BR = {0: "beq", 1: "bne", 4: "blt", 5: "bge", 6: "bltu", 7: "bgeu"}
_LD = {0: "lb", 1: "lh", 2: "lw", 4: "lbu", 5: "lhu"}
_ST = {0: "sb", 1: "sh", 2: "sw"}
_OPI = {0: "addi", 2: "slti", 3: "sltiu", 4: "xori", 6: "ori", 7: "andi"}
_OP = {(0, 0): "add", (0, 0x20): "sub", (1, 0): "sll", (2, 0): "slt", (3, 0): "sltu", (4, 0): "xor", (5, 0): "srl",
       (5, 0x20): "sra", (6, 0): "or", (7, 0): "and", (0, 1): "mul", (1, 1): "mulh", (2, 1): "mulhsu", (3, 1): "mulhu",
       (4, 1): "div", (5, 1): "divu", (6, 1): "rem", (7, 1): "remu"}
_CSRI = {1: "csrrw", 2: "csrrs", 3: "csrrc", 5: "csrrwi", 6: "csrrsi", 7: "csrrci"}
_FR4 = {0x43: "fmadd.s", 0x47: "fmsub.s", 0x4B: "fnmsub.s", 0x4F: "fnmadd.s"}


def text(w, pc=0):
    """one instruction as text (a branch or jump target as an address)"""
    w &= 0xFFFFFFFF
    op, rd, f3, rs1, rs2, f7 = w & 0x7F, (w >> 7) & 31, (w >> 12) & 7, (w >> 15) & 31, (w >> 20) & 31, w >> 25
    X, F = _X, _F
    immi = _sx(w >> 20, 12)

    def rm_suffix(rm):
        return "" if rm == 7 else ", " + _RMNAME[rm]
    for k in _FIXED:
        if _FIXED[k] == w and k != "ret":
            return k
    if op == 0x37:
        return "lui %s, 0x%x" % (X[rd], w >> 12)
    if op == 0x17:
        return "auipc %s, 0x%x" % (X[rd], w >> 12)
    if op == 0x6F:
        off = _sx(((w >> 31) << 20) | (((w >> 12) & 0xFF) << 12) | (((w >> 20) & 1) << 11) | (((w >> 21) & 0x3FF) << 1), 21)
        t = (pc + off) & 0xFFFFFFFF
        if rd == 0:
            return "j 0x%x" % t
        return "jal 0x%x" % t if rd == 1 else "jal %s, 0x%x" % (X[rd], t)
    if op == 0x67 and f3 == 0:
        if rd == 0 and rs1 == 1 and immi == 0:
            return "ret"
        if rd == 0 and immi == 0:
            return "jr %s" % X[rs1]
        return "jalr %s, %d(%s)" % (X[rd], immi, X[rs1])
    if op == 0x63 and f3 in _BR:
        off = _sx(((w >> 31) << 12) | (((w >> 7) & 1) << 11) | (((w >> 25) & 0x3F) << 5) | (((w >> 8) & 0xF) << 1), 13)
        t = (pc + off) & 0xFFFFFFFF
        if rs2 == 0 and f3 in (0, 1):
            return "%s %s, 0x%x" % ("beqz" if f3 == 0 else "bnez", X[rs1], t)
        return "%s %s, %s, 0x%x" % (_BR[f3], X[rs1], X[rs2], t)
    if op == 0x03 and f3 in _LD:
        return "%s %s, %d(%s)" % (_LD[f3], X[rd], immi, X[rs1])
    if op == 0x23 and f3 in _ST:
        return "%s %s, %d(%s)" % (_ST[f3], X[rs2], _sx(((w >> 25) << 5) | rd, 12), X[rs1])
    if op == 0x13:
        if f3 == 0 and rs1 == 0:
            return "li %s, %d" % (X[rd], immi)
        if f3 == 0 and immi == 0:
            return "mv %s, %s" % (X[rd], X[rs1])
        if f3 in _OPI:
            return "%s %s, %s, %d" % (_OPI[f3], X[rd], X[rs1], immi)
        if f3 == 1 and f7 == 0:
            return "slli %s, %s, %d" % (X[rd], X[rs1], rs2)
        if f3 == 5 and f7 in (0, 0x20):
            return "%s %s, %s, %d" % ("srli" if f7 == 0 else "srai", X[rd], X[rs1], rs2)
    if op == 0x33 and (f3, f7) in _OP:
        if f7 == 0x20 and f3 == 0 and rs1 == 0:
            return "neg %s, %s" % (X[rd], X[rs2])
        return "%s %s, %s, %s" % (_OP[(f3, f7)], X[rd], X[rs1], X[rs2])
    if op == 0x73 and f3 in _CSRI:
        csr = w >> 20
        name = _CSRNAME.get(csr, "0x%x" % csr)
        if f3 < 4:
            if f3 == 2 and rs1 == 0:
                return "csrr %s, %s" % (X[rd], name)
            if rd == 0:
                return "%s %s, %s" % ({1: "csrw", 2: "csrs", 3: "csrc"}[f3], name, X[rs1])
            return "%s %s, %s, %s" % (_CSRI[f3], X[rd], name, X[rs1])
        if rd == 0:
            return "%s %s, %d" % ({5: "csrwi", 6: "csrsi", 7: "csrci"}[f3], name, rs1)
        return "%s %s, %s, %d" % (_CSRI[f3], X[rd], name, rs1)
    if op == 0x07 and f3 == 2:
        return "flw %s, %d(%s)" % (F[rd], immi, X[rs1])
    if op == 0x27 and f3 == 2:
        return "fsw %s, %d(%s)" % (F[rs2], _sx(((w >> 25) << 5) | rd, 12), X[rs1])
    if op in _FR4 and (f7 & 3) == 0 and f3 != 5 and f3 != 6:
        return "%s %s, %s, %s, %s%s" % (_FR4[op], F[rd], F[rs1], F[rs2], F[w >> 27], rm_suffix(f3))
    if op == 0x53:
        ar = {0x00: "fadd.s", 0x04: "fsub.s", 0x08: "fmul.s", 0x0C: "fdiv.s"}
        if f7 in ar and f3 not in (5, 6):
            return "%s %s, %s, %s%s" % (ar[f7], F[rd], F[rs1], F[rs2], rm_suffix(f3))
        if f7 == 0x2C and rs2 == 0 and f3 not in (5, 6):
            return "fsqrt.s %s, %s%s" % (F[rd], F[rs1], rm_suffix(f3))
        if f7 == 0x10 and f3 < 3:
            if rs1 == rs2:
                return "%s %s, %s" % (["fmv.s", "fneg.s", "fabs.s"][f3], F[rd], F[rs1])
            return "%s %s, %s, %s" % (["fsgnj.s", "fsgnjn.s", "fsgnjx.s"][f3], F[rd], F[rs1], F[rs2])
        if f7 == 0x14 and f3 < 2:
            return "%s %s, %s, %s" % (["fmin.s", "fmax.s"][f3], F[rd], F[rs1], F[rs2])
        if f7 == 0x60 and rs2 < 2 and f3 not in (5, 6):
            return "%s %s, %s%s" % (["fcvt.w.s", "fcvt.wu.s"][rs2], X[rd], F[rs1], rm_suffix(f3))
        if f7 == 0x68 and rs2 < 2 and f3 not in (5, 6):
            return "%s %s, %s%s" % (["fcvt.s.w", "fcvt.s.wu"][rs2], F[rd], X[rs1], rm_suffix(f3))
        if f7 == 0x70 and rs2 == 0 and f3 == 0:
            return "fmv.x.w %s, %s" % (X[rd], F[rs1])
        if f7 == 0x70 and rs2 == 0 and f3 == 1:
            return "fclass.s %s, %s" % (X[rd], F[rs1])
        if f7 == 0x78 and rs2 == 0 and f3 == 0:
            return "fmv.w.x %s, %s" % (F[rd], X[rs1])
        if f7 == 0x50 and f3 < 3:
            return "%s %s, %s, %s" % (["fle.s", "flt.s", "feq.s"][f3], X[rd], F[rs1], F[rs2])
    return ".word 0x%08x" % w


def dis(code, addr=0):
    """prints the instructions: code is bytes / bytearray (little endian) or a list of 32-bit words"""
    if isinstance(code, (bytes, bytearray)):
        words = [struct.unpack("<I", code[i:i + 4])[0] for i in range(0, len(code) - 3, 4)]
    else:
        words = list(code)
    for k, w in enumerate(words):
        pc = addr + 4 * k
        print("%8x:  %08x  %s" % (pc, w, text(w, pc)))


def dis_at(addr, n=16):
    """prints n instructions from memory, from addr (a multiple of 4)"""
    dis([rv.peek(addr + 4 * k) for k in range(n)], addr)
