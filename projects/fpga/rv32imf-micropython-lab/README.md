# The RV32IMF REPL lab: MicroPython on our RV32IMF core on the iCESugar-Pro

The RV32IMF 5-stage pipelined core (Chisel, single-precision FPU) runs **MicroPython 1.24.1** from the board's 32 MB
SDRAM. This project turns the MicroPython prompt into a **laboratory for the core's instruction set**:

- **`rv`** (C module): every **M** and **F** instruction as a Python function (one instruction each, with the
  rounding mode as argument and the **exception flags** read back), the cycle and instruction counters, the CSRs,
  memory peek / poke, and **`rv.exec`**, which runs machine code made at the prompt with its own trap handler.
- **`asm`** (Python, built in as bytecode): an **RV32IMF + Zicsr assembler and disassembler** that runs on the board.
  `asm.run('li a0, 42; ret')` assembles, runs and returns `a0`.
- **`lab`** (Python, built in as bytecode): ready-made experiments: rounding modes, flags, fused multiply-add, traps,
  measured instruction latencies, Python against assembly, the Mandelbrot set in F assembly on the LCD, digits of
  pi with big integers, and MicroPython's own machine code disassembled.
- **`board`**: the LED, the LCD (now with `lcd_blit` for whole pictures), time.

![the Mandelbrot set computed with fmadd.s at the prompt, on the LCD](doc/zoom0.png)

*`lab.zoom()`: 160 × 80 pixels, 48 iterations, `fmadd.s` in machine code typed as text at the prompt. The picture is
the LCD model's pixels from the simulation, × 4.*

**The hardware is unchanged:** the bitstream is the one of the MicroPython throw / NTP-clock projects
(`fpga/build/MpyTop.bit`); only the MicroPython image in the flash is new.

---

## 1. Program the board, open the REPL

```bash
icesprog fpga/icesugar_pro_micropython.bin
```

The file is the bitstream followed by the MicroPython image at 1 MiB in the flash. Then open the iCELink's serial
port at **115200 baud** (Linux usually `/dev/ttyACM0`):

```bash
picocom -b 115200 /dev/ttyACM0
```

(or `tio /dev/ttyACM0`, `screen /dev/ttyACM0 115200`, PuTTY on Windows). Press the board's reset button, or Enter:

```
iCESugar-Pro RV32IMF boot ROM: SDRAM ok (32 MiB address lines, 64 KiB data); flash 245916 bytes, checksum ok; starting MicroPython

MicroPython 1.24.1 on the iCESugar-Pro (RV32IMF (Chisel, 5-stage pipeline, FPU)), heap 1024 KiB in the SDRAM
RV32IMF REPL lab: help() for the modules rv, asm, lab and board; import lab; lab.demo()
MicroPython v1.24.1 on 2026-12-06; iCESugar-Pro with RV32IMF (Chisel, 5-stage pipeline, FPU)
Type "help()" for more information.
>>>
```

The **PMOD-LCD 0.96"** on **P3** (right half, the module's signal row on row B, as in the earlier projects) is
optional: `lab.mandel()` and `lab.zoom()` draw on it. Everything else needs only the USB cable.

Keys: **Ctrl-C** stops any Python loop *and any machine code* started with `rv.exec` / `asm.run`; **Ctrl-D** soft
reset; **Ctrl-E** paste mode (for pasting several lines of Python); Tab completes names (`rv.f` Tab).

`rv` and `board` are already imported; `import asm` and `import lab` are instant (built-in bytecode).

---

## 2. A session at the prompt

All the outputs below are real: they come from the MicroPython image of this project, run in the simulators
(section 7). The RTL simulation of the whole board gives the same answers; only times differ.

### 2.1 Python's numbers on a 32-bit core: big integers on the M extension

```python
>>> 2**100, -2**63
(1267650600228229401496703205376, -9223372036854775808)
>>> 12345678901 * 3, 10**18 // 7, -7 // 2, -7 % 2
(37037036703, 142857142857142857, -4, 1)
>>> import lab
>>> lab.pi(50)
3.14159265358979323846264338327950288419716939937510
(50 digits in 0.01 s: big integers, 16-bit digits divided with the M extension)
'314159265358979323846264338327950288419716939937510'
```

Integers of any size: MicroPython's MPZ stores 16-bit digits and multiplies / divides them with `mul`, `mulhu`,
`divu`, `remu`. `lab.pi(1000)` gives a thousand digits (Machin's formula).

### 2.2 The M instructions one by one, against Python

```python
>>> rv.mulhu(0xFFFFFFFF, 0xFFFFFFFF), rv.mulh(-1, -1), rv.mulhsu(-1, 0xFFFFFFFF)
(4294967294, 0, -1)
>>> rv.div(5, 0), rv.divu(5, 0), rv.rem(5, 0), rv.div(-2**31, -1), rv.rem(-2**31, -1)
(-1, 4294967295, 5, -2147483648, 0)
>>> rv.div(-7, 2), rv.rem(-7, 2), rv.divu(-7, 2)
(-3, -1, 2147483644)
```

**Division by zero does not trap on RISC-V** (quotient all ones, remainder the dividend), `-2^31 / -1` overflows
quietly, and the core rounds the quotient toward zero where Python rounds down. `lab.m_ext()` prints the whole
table:

```
instruction            core result      Python
mul              7, -3         -21          7 * -3 = -21
mul          65536, 65536      0            65536 * 65536 = 4294967296
mulh         65536, 65536      1            high word of 65536 * 65536
mulhu   4294967295, 4294967295 0xfffffffe   high word of 4294967295 * 4294967295
mulhsu          -1, 4294967295 -1           high word of -1 * 4294967295
div              7, 2          3            7 // 2 = 3
div             -7, 2          -3           -7 // 2 = -4
rem             -7, 2          -1           -7 % 2 = 1
div              5, 0          -1           5 // 0 = ZeroDivisionError
divu             5, 0          0xffffffff   5 // 0 = ZeroDivisionError
div    -2147483648, -1         -2147483648  -2147483648 // -1 = 2147483648
rem    -2147483648, -1         0            -2147483648 % -1 = 0
...
```

### 2.3 The F extension: rounding modes and exception flags

Every F function of `rv` takes an optional rounding mode (0 RNE, 1 RTZ, 2 RDN, 3 RUP, 4 RMM; 7 = the `frm` CSR) and
leaves the **exception flags** it raised in `rv.flags()` (NV 16, DZ 8, OF 4, UF 2, NX 1):

```python
>>> [hex(rv.bits(rv.fdiv(1.0, 3.0, m))) for m in range(5)]          # 1/3 rounded five ways
['0x3eaaaaab', '0x3eaaaaaa', '0x3eaaaaaa', '0x3eaaaaab', '0x3eaaaaab']
>>> rv.fdiv(1.0, 0.0), rv.flags()                                    # DZ
(inf, 8)
>>> rv.fdiv(0.0, 0.0), rv.flags()                                    # NV
(nan, 16)
>>> rv.fmul(3e38, 10.0), rv.flags()                                  # OF + NX
(inf, 5)
>>> rv.fmul(1e-30, 1e-10), rv.flags()                                # UF + NX: a subnormal result
(1e-40, 3)
>>> rv.fsqrt(2.0), rv.flags(), rv.fsqrt(-1.0), rv.flags()
(1.414214, 1, nan, 16)
>>> [rv.fcvt_w_s(x, m) for m in range(5) for x in (2.5, -2.5)]       # float -> int, five ways
[2, -2, 2, -2, 2, -3, 3, -2, 3, -3]
>>> rv.fcvt_w_s(1e10), rv.flags(), rv.fcvt_wu_s(-1.0), rv.flags()    # saturation, NV
(2147483647, 16, 0, 16)
```

`fclass` (one bit of ten), the **fused multiply-add** with its single rounding, NaN in min/max, signed zeros and
sign injection:

```python
>>> [rv.fclass(x) for x in (float('-inf'), -1.0, -1e-40, -0.0, 0.0, 1e-40, 1.0, float('inf'), rv.float(0x7f800001), float('nan'))]
[1, 2, 4, 8, 16, 32, 64, 128, 256, 512]
>>> a = 1 + 2**-12; c = 1 + 2**-11; rv.fsub(rv.fmul(a, a), c), rv.fmsub(a, a, c)
(0.0, 5.960464e-08)
>>> rv.fmin(float('nan'), 1.0), rv.fmin(0.0, -0.0), rv.fsgnjx(-3.0, -1.0)
(1.0, -0.0, 3.0)
```

`a*a - c` is exactly 2^-24: `fmul` then `fsub` rounds `a*a` first and loses it; `fmsub` rounds once, at the end.

The **`frm` CSR changes how MicroPython itself computes**, since its floats run on this FPU:

```python
>>> o = rv.frm(2); x = 1/3; o = rv.frm(0); hex(rv.bits(x)), hex(rv.bits(1/3))
('0x3eaaaaaa', '0x3eaaaaab')
```

(Rounding down while `x = 1/3` was computed, then back to nearest. A soft reset, Ctrl-D, also restores RNE.)

`lab.f_ext()` prints all of this as tables, and `lab.exact(x)` the **exact decimal value** of a float (every
binary32 is a finite decimal; big integers compute it):

```python
>>> lab.exact(0.1), lab.exact(rv.float(0x7f7fffff))
('0.100000001490116119384765625', '340282346638528859811704183484516925440')
```

### 2.4 Assembly at the prompt: `asm.run`

```python
>>> import asm
>>> asm.run('li a0, 42; ret')
42
>>> asm.run('add a0, a0, a1; ret', 40, 2), asm.run('fmul.s fa0, fa0, fa1; ret', 1.5, 4.0, ret='f')
(42, 6.0)
>>> asm.run('mul a2, a0, a1; mulhu a1, a0, a1; mv a0, a2; ret', 0xFFFFFFFF, 0xFFFFFFFF, ret='L') == 0xFFFFFFFF**2
True
>>> asm.run('csrr a0, misa; ret', ret='u') == 0x40001120               # I, M, F; MXL = 32 bits
True
```

Arguments: integers and buffers (their address) go to `a0`..`a7`, floats to `fa0`..`fa7`; `ret=` picks the result:
`'i'` `a0` signed, `'u'` unsigned, `'l'`/`'L'` the 64-bit `a1:a0`, `'f'` `fa0`, `'n'` none.

Machine code works on **Python's own buffers**: a `bytearray`, or an `array.array('f')` of floats:

```python
>>> buf = bytearray(b'hello'); asm.run('lbu a0, 1(a0); ret', buf)
101
>>> asm.run('li t0, 0x41; sb t0, 0(a0); ret', buf); buf
-2146991120
bytearray(b'Aello')
>>> DOT = '''
...     fmv.w.x fa0, zero
... 1:  flw   ft0, 0(a0)
...     flw   ft1, 0(a1)
...     fmadd.s fa0, ft0, ft1, fa0
...     addi  a0, a0, 4
...     addi  a1, a1, 4
...     addi  a2, a2, -1
...     bnez  a2, 1b
...     ret'''
>>> import array; v = array.array('f', [1.0, 2.0, 3.0]); asm.run(DOT, v, v, 3, ret='f')
14.0
```

(The `-2146991120` is `a0` on return, the buffer's address 0x8007..., printed by the REPL because the line
ends in `buf`, a second statement.) Paste multi-line sources with Ctrl-E, or type them as `'...; ...'`.

The assembler and disassembler:

```python
>>> hex(asm.word('fmadd.s fa0, fa1, fa2, fa3, rtz')), asm.text(0x00b50533)
('0x68c59543', 'add a0, a0, a1')
>>> asm.dis(asm.asm('1: addi a0, a0, -1\nbnez a0, 1b\nret'))
       0:  fff50513  addi a0, a0, -1
       4:  fe051ee3  bnez a0, 0x0
       8:  00008067  ret
```

### 2.5 ECALL, EBREAK and traps

Machine code can print through **ECALL** services (`a7`: 1 integer, 2 float, 4 string, 11 character, 34 hex,
10 exit), and **EBREAK** prints the registers that are not zero, then goes on:

```python
>>> asm.run('li a7, 1; li a0, -12345; ecall; li a7, 11; li a0, 10; ecall; li a7, 34; li a0, 0xCAFE; ecall; li a0, 7; ret')
-12345
0x0000cafe7
>>> asm.run('li a0, 3; li s0, 77; ebreak; ret')
ebreak at code+0x8:
  t2=-2147237952(0x8003bfc0)  s0=77(0x4d)  a0=3
  fflags=0x00 frm=0
3
```

(`0x0000cafe` then the REPL's `7`, the result. `t2` holds the code's address: `rv.exec` jumps through it.)

A mistake in machine code **does not crash the board**: `rv.exec` installs its own trap handler and turns every
trap into a Python exception, with the cause, the place, and `mtval`:

```python
>>> asm.run('fence.i; ret')
RuntimeError: illegal instruction at code+0x0 (mcause 2, mtval 0x0000100f)
>>> asm.run('li a0, 0x80000001; lw a0, 0(a0); ret')
RuntimeError: load address misaligned at code+0x8 (mcause 4, mtval 0x80000001)
>>> asm.run('auipc a0, 0; addi a0, a0, 10; jr a0')
RuntimeError: instruction address misaligned at code+0x8 (mcause 0, mtval 0x8003bfca)
>>> asm.run('csrw cycle, zero; ret')
RuntimeError: illegal instruction at code+0x0 (mcause 2, mtval 0xc0001073)
>>> asm.run('1: j 1b', timeout=50)
RuntimeError: time-out after 50 ms, at code+0x0
```

`asm.run('1: j 1b', timeout=0)` has no time-out: Ctrl-C stops it (`KeyboardInterrupt`), and the prompt is back.
`lab.traps()` runs eight such cases in one go, including an `amoadd.w` (no A extension in this core).

`lab.hello()` shows a whole program: a string, a loop printing `1! 2! ... 12!` with `mul`, an EBREAK, a float
conversion, its disassembly at the address where it ran:

```
running it:
Hello from RV32IMF machine code, made at the MicroPython prompt!
1! 2! 3! 4! 5! 6! 7! 8! 9! 10! 11! 12! ebreak at code+0x4c:
  t0=13(0xd)  t2=-2147237952(0x8003bfc0)  s0=479001600(0x1c8cfc00)  s1=13(0xd)  a0=479001600(0x1c8cfc00)  a7=11(0xb)
  fflags=0x00 frm=0
4.790016e+08
returned 479001600 = 479001600 = 12!;  cycles and instructions: (33460, 30587)
```

### 2.6 Inside the machine: counters, CSRs, MicroPython's own code

```python
>>> lab.isa()
misa      0x40001120: RV32IMF  (I base integer, M multiply/divide, F single-precision float)
mhartid   0, mvendorid 0, marchid 0 (an open design: no vendor number)
mstatus   0x80007888: machine mode only; FS = 3 (the FPU is on)
mcycle    50448980 cycles since reset (2.0 s at 25 MHz), minstret 32463446 instructions
...
>>> r = rv.bench(sum, range(1000)); r[0], r[1] >= r[2] > 1000     # (result, cycles, instructions) of one call
(499500, True)
>>> lab.inside(rv.fsqrt, 24)                   # the C code of rv.fsqrt, read from the SDRAM and disassembled
the built-in function is C code at 0x800274d0; its first 24 instructions:
...
80027508:  00101073  csrw fflags, zero
8002750c:  58047553  fsqrt.s fa0, fs0
80027510:  001025f3  csrr a1, fflags
80027514:  00251073  csrw frm, a0
...
```

`asm.dis_at(addr, n)` disassembles any address; `rv.peek(addr)` / `rv.poke(addr, v)` read and write words (the
UART status at 0x10000008, the LED, the CLINT's `mtime` at 0x0200bff8 ...).

### 2.7 Speed: Python against assembly, and the pipeline measured

```python
>>> lab.speed(300)
sum of i*i for i < 300 = 8955050
Python   :   194379 cycles,   184512 instructions:  647.9 cycles per pass
assembly :     2575 cycles,     2580 instructions:    8.6 cycles per pass (same sum: True)
the assembly is 75 times faster; Python runs 615 machine instructions per pass
>>> lab.primes(2000)
primes below 2000: Python 303 in 2902149 cycles (116.1 ms), assembly 303 in 31095 cycles (1.24 ms): 93 times faster
>>> lab.mandel(40, 20, 24)
40 x 20 pixels, up to 24 iterations each
  Python              1.006 s
  F assembly          0.003 s   322 times faster, 800 of 800 pixels as in Python
  with fmadd.s        0.003 s     0 pixels differ from Python: one rounding instead of two
  on the LCD (board.lcd_blit)
>>> lab.zoom(-0.745, 0.11, 0.03, 96)          # explore the set on the whole LCD (F assembly only)
centre -0.745+0.11i, height 0.03, 96 iterations: 0.406 s, 10154775 instructions (7493 in the set)
```

(These cycle counts come from the instruction-level simulator, which counts one cycle per instruction plus the
divider; the board's own, measured on the RTL, follow.)

![lab.zoom(-0.745, 0.11, 0.03, 96)](doc/zoom1.png)

**`lab.latency()`** times a chain of dependent instructions in a loop with `mcycle` and prints the cost of each
instruction in the **5-stage pipeline**. Measured on the **RTL of the board** (section 7, item 4):

```
>>> lab.latency(4, 20)
instruction                    cycles   (each: 4 x 20, the loop's 79 cycles taken off)
add  (forwarding: no wait)        1.0
mul  (one-cycle multiplier)       1.0
div  (sequential divider)        34.0
div by zero (early end)           2.0
lw, used at once (load-use)       1.8
lw, not used                      1.0
branch taken (2 flushed)          3.0
branch not taken                  1.0
csrr cycle                        1.0
fadd.s (sequential FPU)           6.0
fmul.s (24 multiply steps)       30.0
fmul.s by 0 (early end)           3.0
fmadd.s (multiply, add)          30.0
fdiv.s (27 divide steps)         32.0
fsqrt.s (27 root steps)          32.0
fmin.s (one-cycle unit)           1.0
fcvt.w.s                          4.0
flw + fadd.s (load-use)           8.0
```

What it shows: forwarding hides the dependence of `add` and `mul` (one cycle each); a load used by the next
instruction costs about one bubble (1.8: the data cache sometimes adds a cycle); a taken branch flushes two
instructions (3 cycles); the divider takes 34 cycles but **stops early on a zero divisor** (2). The FPU is
**sequential and small** (it had to fit next to the SDRAM controller in the ECP5): an add 6 cycles (unpack, align
and add, normalize, round), a multiply or fused multiply-add 30 (24 shift-and-add steps), divide and square root 32
(27 steps), but **special operands finish right after unpacking** (`x * 0`: 3 cycles). `fmin`, `fsgnj`, `fclass`,
`feq` ... are a one-cycle unit. The numbers are the FPU's documented latencies (`FpuOp.latency` in `Fpu.scala`)
plus one cycle for the hand-over: the measurement agrees with the design.

The benchmarks on the RTL of the board (the instruction-level simulator above counts every instruction as one
cycle, so it flatters the F code):

```
>>> lab.speed(300)
Python   :   439062 cycles,   184488 instructions: 1463.5 cycles per pass
assembly :     4323 cycles,     2580 instructions:   14.4 cycles per pass (same sum: True)
the assembly is 101 times faster; Python runs 615 machine instructions per pass
>>> lab.primes(2000)
primes below 2000: Python 303 in 7928042 cycles (317.1 ms), assembly 303 in 65322 cycles (2.61 ms): 121 times faster
>>> lab.mandel(40, 20, 24)
  Python              3.071 s
  F assembly          0.028 s   108 times faster, 800 of 800 pixels as in Python
  with fmadd.s        0.028 s     0 pixels differ from Python: one rounding instead of two
>>> lab.pi(50)
(50 digits in 0.04 s: big integers, 16-bit digits divided with the M extension)
```

The F assembly is about 9 times slower on the board than the simulator says, so on the board `lab.zoom()` takes
about 0.6 s and the deep zoom of the picture above about 4 s: each pixel is up to 96 iterations of two 30-cycle
multiplies and a 30-cycle `fmadd.s`.

### 2.8 Ideas for your own experiments

- Change `rv.frm(...)` and run `lab.pi(30)`, `sum(...)` of floats, or `lab.mandel()`: what changes and why?
- Find two floats where `fmadd.s` and `fmul.s` + `fadd.s` differ (`rv.fmadd(a, b, c)` against
  `rv.fadd(rv.fmul(a, b), c)`), and check with `lab.exact` which one is right.
- Write `strlen`, `memcpy` or a CRC-32 in `asm.run` on a `bytearray` and time it with `rv.stats()` against Python.
- Measure the I-cache: a loop over 4 KiB of code against one over 16 KiB (`.rept`-like text with `'nop\n' * n`).
- Make the timer interrupt visible: read `mtime` (`rv.peek(0x0200bff8)`) twice around `board.sleep_ms(10)`.

---

## 3. Reference

### `rv`: the core

| Function | What |
|---|---|
| `rv.cycles()`, `rv.instret()` | the 64-bit `mcycle`, `minstret` |
| `rv.bench(f, *args)` | `(f(*args), cycles, instructions)` |
| `rv.mul mulh mulhsu mulhu div divu rem remu (a, b)` | one M instruction each (32-bit two's complement in and out) |
| `rv.fadd fsub fmul fdiv (a, b, rm=7)`, `fsqrt(a, rm=7)` | one F instruction each; `rm` 0 RNE, 1 RTZ, 2 RDN, 3 RUP, 4 RMM, 7 dynamic (`frm`) |
| `rv.fmadd fmsub fnmadd fnmsub (a, b, c, rm=7)` | fused, one rounding |
| `rv.fmin fmax fsgnj fsgnjn fsgnjx feq flt fle (a, b)`, `fclass(a)` | |
| `rv.fcvt_w_s fcvt_wu_s (x, rm=7)`, `fcvt_s_w fcvt_s_wu (n, rm=7)` | conversions |
| `rv.bits(x)`, `rv.float(n)` | `fmv.x.w`, `fmv.w.x`: a float's 32 bits, and back |
| `rv.flags()` | flags raised by the last F function (NV 16, DZ 8, OF 4, UF 2, NX 1); `lab.flags()` names them |
| `rv.frm([m])`, `rv.fflags([v])` | the CSRs: read, or write and return the old value |
| `rv.peek(addr, size=4)`, `rv.poke(addr, v, size=4)` | memory and I/O (aligned: an unaligned address raises ValueError, the core would trap) |
| `rv.addr(buf)`, `rv.fun_addr(f)` | the address of a buffer's data, of a built-in function's C code |
| `rv.exec(code, *args, ret='i', timeout=10000)` | runs machine code (bytes, up to 16 KiB, data may follow), section 4 |
| `rv.stats()`, `rv.code_addr()` | (cycles, instructions) of the last `rv.exec`; where the code runs |

### `asm`: the assembler

| Function | What |
|---|---|
| `asm.run(src, *args, ret='i', timeout=10000)` | assemble at `rv.code_addr()` and `rv.exec` |
| `asm.asm(src, base=0)` | machine code (bytes) |
| `asm.word(text)`, `asm.text(word, pc=0)` | one instruction: encode, decode |
| `asm.dis(code, addr=0)`, `asm.dis_at(addr, n=16)` | print a listing (of bytes, of memory) |

Source: statements separated by newlines or `;`, `#` comments, labels `name:` and local `1:` (`1b`, `1f`),
numbers `42 -7 0x2a 0b101 'A'`, x / ABI register names, f / ABI float names, rounding mode as an optional last
operand. All of RV32I, M, F, Zicsr, `ecall ebreak fence fence.i mret wfi`; pseudo-instructions `nop li la mv not neg
seqz snez sltz sgtz beqz bnez blez bgez bltz bgtz bgt ble bgtu bleu j jr ret call tail csrr csrw csrs csrc csrwi
csrsi csrci rdcycle[h] rdinstret[h] frcsr fscsr frrm fsrm frflags fsflags fsrmi fsflagsi fmv.s fabs.s fneg.s`;
directives `.word .float .string .asciz .space .align .equ`. Errors raise `asm.AsmError` with the line number.
`asm.py` also runs on a PC (`python3 -c "import asm; asm.dis(asm.asm('li a0, 0x12345678'))"`).

### `lab`: the experiments

`lab.demo()` lists them: `isa() m_ext() f_ext() hello() traps() latency(reps, n) speed(n) primes(n)
mandel(w, h, maxit) zoom(cx, cy, size, maxit) pi(n) inside(f, n) exact(x) flags(v) fact(n)`. Their sources
(`micropython/lab.py`) are short and meant to be read and copied.

### `board`

`board.led(c)`, `board.lcd_init()`, `board.lcd_fill(x, y, w, h, c)`, `board.lcd_text(x, y, s, scale, fg, bg)`,
`board.lcd_blit(x, y, w, h, buf)` (RGB565 pixels, e.g. an `array.array('H')`), `board.sleep_ms(n)`,
`board.ticks_ms()`, `board.ticks_us()`.

---

## 4. How `rv.exec` works

1. The code is copied into a 16 KiB buffer (`code_buf`, 16-byte aligned) in the SDRAM.
2. **The instruction cache.** The core has no `FENCE.I` (and the cache does not snoop the data side), so after the
   copy the I-cache may still hold old instructions for those addresses. `rv_icache_flush` (in `start.S`) runs
   through an 8 KiB sled of `nop`s, the size of the direct-mapped cache: every line is refilled with the sled, so
   the new code is fetched from the SDRAM. (The D-cache is write-through, so the SDRAM already has the code.)
   Without it, running three different programs in a row returned the result of the first one again; the RTL
   simulation shows `(1, 2, 3, 1)` with it.
3. `rv_call` (assembly) saves MicroPython's callee-saved registers, sets `mtvec` to its own trap entry, loads the
   arguments (`a0`..`a7`, `fa0`..`fa7`), **clears every other register** (so each run starts the same), clears
   `fflags`, gives the code its own 16 KiB stack, sets the timer to 10 ms, enables the timer interrupt, and
   jumps to the code with `ra` pointing back into `rv_call`.
4. Every trap goes to `rv_trap`, which saves all 63 registers in a context and calls `rv_trap_c` (C) on
   MicroPython's stack:
   - **timer** (every 10 ms): checks the UART for Ctrl-C (other characters are kept for the REPL) and the time-out;
   - **ECALL**: the print services, then `mepc + 4`;
   - **EBREAK**: prints the registers that are not zero, then `mepc + 4`;
   - **anything else**: stops the code. `rv_restore` puts MicroPython's registers, `mtvec` and the timer back, and
     `rv.exec` raises `RuntimeError` (with `mcause`, `mtval`, and the place as `code+offset`) or
     `KeyboardInterrupt`.
5. On `ret`, the result is taken from `a0` / `a1` / `fa0` and the cycle and instruction counts are kept for
   `rv.stats()`.

The F functions of `rv` (`rv.fadd(a, b, rm)` ...) are one instruction each in C inline assembly: for a static
rounding mode the instruction is chosen by a `switch`, for `rm=7` it uses `frm`; `fflags` is cleared before and
read right after, so `rv.flags()` gives the flags of that one instruction.

**Ctrl-C in Python**: the VM polls the UART every 64 bytecodes (`MICROPY_VM_HOOK_*`) and raises
`KeyboardInterrupt`, so `while True: pass` stops too.

**The built-in modules** `lab.py` and `asm.py` are compiled to MicroPython bytecode on the PC (`mpy-cross`) and
stored in the image as byte arrays (`build/lab_py.h`); `import` finds them through `mp_import_stat` and
`mp_reader_new_file` (`main.c`). Compiling `asm.py` from source on the board took about 4 s; the bytecode loads at
once.

**MicroPython build choices** (`mpconfigport.h`): integers of any size (MPZ; the "long long" variant wraps silently
above 2^63), single-precision floats on the FPU, `array`, `struct`, `memoryview`, `.mpy` loading.

---

## 5. The hardware (unchanged)

The sources (`src/`), the boot ROM and the pin file are those of the MicroPython throw / NTP-clock projects, and
`fpga/build/MpyTop.bit` is the same bitstream.

| Part | What |
|---|---|
| **Core** | RV32IMF, 5-stage pipeline (IF ID EX MEM WB), forwarding, 1-cycle multiplier, sequential divider (34 cycles), single-precision FPU, machine mode with CLINT timer interrupt, memory waits |
| **Traps** | illegal instruction (`mtval` = the instruction; also unknown CSRs and writes to read-only CSRs), ECALL, EBREAK (`mtval` = pc), misaligned load / store (`mtval` = address), misaligned jump target (trap at the jump, `mtval` = target) |
| **CSRs** | `misa` 0x40001120, `mstatus` (FS), `mtvec mepc mcause mtval mie mip mscratch`, `mcycle[h] minstret[h]` and `cycle time instret` read-only, `fflags frm fcsr`, `mhartid mvendorid marchid mimpid` |
| **Memory** | 32 MB SDRAM at 0x80000000 (8 KiB direct-mapped I-cache, 8 KiB write-through D-cache, 16-byte lines), 4 KiB boot ROM at 0, I/O at 0x10000000, CLINT at 0x02000000 (`mtimecmp` 0x02004000, `mtime` 0x0200bff8) |
| **I/O** | UART 115200 (256-byte receive FIFO), LED, PMOD LCD port (SPI), I2C, SPI flash, UART1 |

Clock 25 MHz; 15,578 LUT4 (64 %), timing 26.17 MHz.

---

## 6. Building

```bash
make -C boot
```

```bash
make -C micropython MICROPY_TOP=/path/to/micropython
```

```bash
python3 tools/mkimage.py --combine fpga/build/MpyTop.bit micropython/build/mpy.img fpga/icesugar_pro_micropython.bin
```

MicroPython 1.24.1's sources at `MICROPY_TOP`; build its `mpy-cross` first (`make -C $MICROPY_TOP/mpy-cross`), or
give its path with `MPY_CROSS=...`. The compiler is clang with ld.lld (RISC-V target, `-march=rv32imf -mabi=ilp32f`); no C library is
needed. To rebuild the bitstream too: `make -C fpga` (Java 17+, sbt, Yosys, nextpnr-ecp5, ecppack).

Changing `lab.py` or `asm.py`: edit, `make -C micropython ...`, the `mkimage` line, `icesprog`. Or try your own
Python first by pasting it at the prompt (Ctrl-E).

---

## 7. How it was checked

1. **The assembler and disassembler against LLVM** (`tools/asm_check.py`, **pass**): a 2228-byte program with every
   RV32IMF / Zicsr instruction (random operands, all rounding modes), the pseudo-instructions, labels, directives:
   the same bytes as `llvm-mc`. 1176 words (from that program and random words of every opcode) disassembled and
   assembled again by `llvm-mc` and by `asm.py`: the same words; words left as `.word` are unknown to LLVM too.
   `li` for 3016 values (one or two instructions, the right value); nine bad sources give `AsmError` with the line.
2. **The floating-point model** (`tools/fp32.py`, exact rational arithmetic: every rounding mode, the five flags,
   tininess after rounding, canonical NaN) against the PC's FPU (`tools/fp32_check.py`, **pass**, 30000 operations).
   It is the FPU of the simulator and matches the core's RTL.
3. **The whole REPL session in the instruction-level simulator** (`tools/lab_session.py`, **pass**): the boot ROM and
   the flash file run in `tools/mpysim.py` (traps, timer interrupt, exact F arithmetic with flags, UART, LCD model);
   about 60 lines are typed at the prompt and every answer is checked (all the outputs of section 2), plus Ctrl-C
   in a Python loop and in machine code without time-out.

   ```bash
   python3 tools/lab_session.py boot/boot.hex fpga/icesugar_pro_micropython.bin --png lcd.png
   ```
4. **On the RTL of the board** (`hwsim/`: the Verilog of the whole system compiled with CXXRTL, with models of the
   SDRAM and the flash): the REPL lines of `HW_SCRIPT` typed into the simulated UART. Same answers as the simulator
   for the M and F corner cases, rounding modes and flags, `rv.frm` and MicroPython's floats, every trap, the
   time-out, ECALL and EBREAK, the I-cache flush (`(1, 2, 3, 1)` for programs returning 1, 2, 3, 1), Ctrl-C in
   Python and in machine code; and the cycle counts of section 2.7.

   ```bash
   make -C hwsim
   ```
   ```bash
   cd hwsim && HW_SCRIPT=lines.txt build/hwsim ../fpga/icesugar_pro_micropython.bin 400000000
   ```

Found on the way: MicroPython's "long long" integers wrapped silently (`2**64` gave 0, and `import asm` failed on a
large constant): switched to MPZ. The bytecode modules first did not load (`OSError: 2`): MicroPython only takes the
`.mpy` path when `MICROPY_HAS_FILE_READER` is set. The C library lacked `strtoll` and the 64-bit division helpers
(`__udivdi3` ...): added in `libextra.c` and checked on the PC. The first latency table gave 3 cycles for `fadd.s`,
`fmul.s` and `fdiv.s`: the loops ran on registers that `rv.exec` had cleared, and the FPU answers `0 * x` and
`0 / x` right after unpacking; every F row now runs on ordinary numbers, and one row shows the early end on purpose.

---

## 8. Files

| Path | Contents |
|---|---|
| `micropython/modrv.c` | **the `rv` module**: counters, M and F instructions, CSRs, peek / poke, `rv.exec` and its trap handler (C side) |
| `micropython/start.S` | start-up; **`rv_call`, `rv_trap`, `rv_restore`, `rv_icache_flush`** (the assembly side of `rv.exec`) |
| `micropython/asm.py` | **the assembler / disassembler** (built in as bytecode) |
| `micropython/lab.py` | **the experiments** (built in as bytecode) |
| `micropython/main.c` | start-up, help text, the built-in `.mpy` modules |
| `micropython/modboard.c` | the `board` module (LED, LCD with `lcd_blit`, time, Ctrl-C polling) |
| `micropython/mpconfigport.h`, `Makefile`, `link.ld`, `libextra.c`, `include/`, `uart_core.c` | the port |
| `fpga/icesugar_pro_micropython.bin` | **the flash file**: bitstream + MicroPython image |
| `tools/lab_session.py` | the REPL session test (section 7.3) |
| `tools/asm_check.py` | `asm.py` against LLVM |
| `tools/fp32.py`, `tools/fp32_check.py` | exact binary32 arithmetic, and its check |
| `tools/mpysim.py`, `tools/rvsim.py`, `tools/lcdmodel.py` | the instruction-level simulator of the board |
| `tools/mkimage.py`, `tools/pystr.py` | the flash image; Python / `.mpy` files to C arrays |
| `hwsim/` | the RTL simulation of the whole board (CXXRTL) |
| `src/`, `boot/`, `fpga/` | the hardware: Chisel sources and tests, boot ROM, FPGA build (unchanged) |
| `doc/zoom0.png`, `doc/zoom1.png` | the LCD pictures above |
