# FreeRTOS on the RV32IMF core on the iCESugar-Pro: the throw of an object, on the terminal and the LCD

The **RV32IMF** 5-stage pipelined core (Stage 10: RV32IM + the F extension, a sequential IEEE 754 single-precision
FPU, written in Chisel) with a **machine timer interrupt** added, on the **iCESugar-Pro v1.3** board (Lattice ECP5
LFE5U-25F), running **FreeRTOS V11.1.0**. You type the speed **V** (m/s) and the angle **A** (degrees) of a throw on
a terminal; the firmware computes, in single precision on the FPU, for a throw from flat ground without air drag
(g = 9.81 m/s²):

| Result | Formula |
|---|---|
| distance | R = V² sin(2A) / g = 2 V² sin(A) cos(A) / g |
| flight time | T = 2 V sin(A) / g |
| highest point | H = V² sin²(A) / (2 g) |

and shows them on the terminal and on the **PMOD-LCD 0.96 inch** (ST7735S, 160 × 80) on header **P3**.

![20 m/s at 45 degrees](doc/lcd_20_45.png)

The project joins three earlier ones:

| Part | From | What changed |
|---|---|---|
| Core | `rv32imf-pipe5-icesugar-pro-throw` (Stage 10, RV32IMF) | the **machine timer interrupt** added, as in the RV32IM FreeRTOS core; it waits for an FPU operation or a division that has started |
| System | `rv32im-freertos-factorial-lcd096` | unchanged: 32 KiB RAM, CLINT, UART, RGB LED, the LCD's SPI port on P3 |
| FreeRTOS | the RV32IM FreeRTOS projects | the **floating-point registers and fcsr are saved on every task switch** (a chip-specific extension of the RISC-V port); compiled for `rv32imf` / `ilp32f` |
| Application | the throw program of `rv32imf-pipe5-icesugar-pro-throw` (assembly) | rewritten in C, with **the same operations in the same order**: the same results, bit for bit; on the terminal and the LCD |

A ready-made bitstream is included: `fpga/IceSugarProTop.bit` (and `fpga/AllPinTest.bit`, the header pin test,
`PINTEST.md`).

## 1. Quick start

1. Plug the **PMOD-LCD 0.96** into header **P3**, as in the factorial project: right half, the module's signal row on
   row B (placement 4, where it worked on the board).
2. Connect the board with a USB-C cable and open a terminal **at 115200 baud**:

   ```bash
   picocom -b 115200 /dev/ttyACM0
   ```

3. Copy `fpga/IceSugarProTop.bit` onto the iCELink drive, or run:

   ```bash
   icesprog fpga/IceSugarProTop.bit
   ```

4. The LCD shows the start screen ("LCD ready."), the terminal the banner and the prompt. Type V and A and Enter:

   ```
   > 20 45
   V = 20.00 m/s, A = 45.00 deg
   distance  R = 40.77 m
   time      T = 2.88 s
   height    H = 10.19 m
   (computed in 0.040 ms)
   (LCD drawn in 56 ms)
   >
   ```

   (0.040 ms is the time measured on the generated hardware in the cycle-accurate simulation: about 1,000 clock
   cycles for some 40 FPU instructions, most of them 5 to 31 cycles. Drawing the LCD takes about 56 ms.)

The RGB LED is blue while the firmware works, then green; blue at 45° (the angle of the longest throw for a given
speed); red after a wrong input. If all three colours **blink fast together**, the firmware has stopped on a fault.

## 2. Commands

| You type | Effect |
|---|---|
| `20 45`, `12.5, 30.25` | a throw: V in m/s (0 to 9999.99) and A in degrees (0 to 90), up to 2 decimals each, separated by a space or a comma |
| `pos` / `pos 4` | the LCD placement in use / use placement k (1 to 4) |
| `search` | search for the LCD (each placement in turn, 3 s each), if the module was moved |
| `turn` | turns the LCD picture by 180° |
| `help` or `?` | the list of commands |

A above 90 is refused ("A must be 0 to 90 degrees"); a line that is not two numbers, or a number with more than
4 digits before the point or 2 after it, gets a short explanation. Backspace or Delete removes the last character,
Ctrl-U the whole line.

**The LCD** (20 columns, 5 lines): a title bar with V and A, then R, T and H, then the computing time.

| Start screen | 25.5 m/s at 60° | The largest input |
|---|---|---|
| ![start](doc/lcd_start.png) | ![25.5 at 60](doc/lcd_25.5_60.png) | ![9999.99 at 44.99](doc/lcd_9999.99_44.99.png) |

## 3. The computation

The one of the earlier RV32IMF throw program, now in C (`prvThrow` in `firmware/main.c`):

- V and A are read in **hundredths** (integers): V = (float) V100 / 100.
- **sin and cos are polynomials** on [0, π/4]: Taylor series to x⁹ (sin) and x¹⁰ (cos), Horner's scheme in x². The
  angle is reduced **exactly**, in integer hundredths of a degree: x = A100 · (π / 18000) up to 45°, and above 45°
  sin(A) = cos(90° − A), cos(A) = sin(90° − A).
- R = V² (sc + sc) / g with sc = sin·cos; T = (vs + vs) / g with vs = V·sin; H = V² (s·s) / (g + g).
- Every operation is one IEEE 754 single-precision instruction on the FPU (FMUL, FADD, FDIV, FCVT.S.WU), rounded to
  nearest. The file is compiled with **`-ffp-contract=off`**: otherwise the compiler may fuse `p * x2 + c` into one
  FMADD, which rounds once instead of twice and changes the last bit of some results.
- The results are printed **rounded half up to 2 decimals from the exact value of the float**, with integer
  arithmetic only (`prvPutFix2`: the float is m · 2^e; hundredths = floor(m · 2^e · 100 + 1/2)).

So the firmware prints exactly what the earlier program printed (20 m/s at 45°: 40.77 m, 2.88 s, 10.19 m, its
documented example), and the checks compare every digit with an independent model.

## 4. The core: the timer interrupt in the FPU pipeline

FreeRTOS needs a periodic tick, so the Stage 10 core gets the machine timer interrupt of the RV32IM FreeRTOS core
(`src/main/scala/rv32i/Core.scala`, `CsrFile.scala`):

- mip.MTIP comes from the system's CLINT (mtime ≥ mtimecmp); mie.MTIE and mstatus.MIE enable it.
- It is **taken in EX**, before the instruction there executes, like an exception on that instruction: older
  instructions (MEM, WB) complete, the EX instruction and the two younger ones are discarded, mepc = its pc,
  mcause = 0x80000007, MIE → MPIE, fetch restarts at mtvec. MRET returns to that instruction.
- **A division or an FPU operation that has already started finishes first** (FDIV takes 31 extra cycles, FMUL and
  the fused operations 29): the interrupt is then taken on the next instruction. One that has not started yet is
  interrupted before it starts and runs after MRET.
- mstatus reads FS = Dirty (with SD = 1), as in Stage 10: the floating-point state always counts as present.

**FreeRTOS and the FP registers.** The RISC-V port saves only the integer registers. Its chip-specific extension
(`firmware/FreeRTOS-Kernel/portable/GCC/RISC-V/chip_specific_extensions/RISCV_MTIME_CLINT_rv32f/`) now saves
**f0–f31 and fcsr** on the task's stack at every task switch and restores them (34 more words per task context).
A new task starts with all f registers +0.0 and fcsr = 0 (round to nearest).

## 5. The system

| Block | Details |
|---|---|
| Clock | 25 MHz oscillator (P6), used directly: **25 MHz** |
| Core | RV32IMF 5-stage pipeline, sequential FPU, + the machine timer interrupt; reset pc 0x80000000 |
| RAM | **32 KiB at 0x80000000**: instructions and data, block RAM, loaded with the firmware by the bitstream |
| CLINT | mtimecmp at 0x02004000, mtime at 0x0200BFF8; mtime counts at **1 MHz** |
| LED | 0x10000000: bits 2:0 = {blue, green, red} |
| UART | 115200 baud 8N1 on the iCELink serial port (B9 TX, A9 RX) |
| LCD | SPI 6.25 MHz + RESET on P3 (registers `LCD_TX`, `LCD_CTRL`, `LCD_STATUS` at 0x10000010-18), as in the factorial project |

Memory use: the image is 21,264 bytes (17,944 code, 3,264 read-only data with the font, 56 data), `.bss` 6,408 bytes
(the 5 KiB FreeRTOS heap with the task stacks, the line and echo buffers), the interrupt stack 1 KiB: 28,696 bytes
of the 32,768.

Last build (Yosys 0.71, nextpnr-ecp5 0.11.1):

| Resource | Used | Of |
|---|---|---|
| Logic cells (nextpnr) | 15,006 (61 %) | 24,288 |
| Flip-flops | 3,898 (16 %) | 24,288 |
| DP16KD block RAM | 32 (all carry the firmware image) | 56 |
| MULT18X18D | 4 | 28 |
| I/O pins | 22 | 197 |

Maximum frequency **26.35 MHz**, constraint 25 MHz: **PASS**, with a small margin (5 %). The critical path is inside
the FPU. (The earlier RV32IMF board projects ran at 12.5 MHz for more margin; `IceSugarProTop` can still use the
12.5 MHz PLL if ever needed, with the UART divisor and the mtime divider adjusted.)

## 6. Building it yourself

Tools: clang and ld.lld with the RISC-V target (or a GNU RISC-V toolchain, `make GCC=1`), Python 3, Java 11+ and sbt,
Yosys, nextpnr-ecp5 and ecppack (or `make YOWASP=1`). In the `fpga` folder:

```bash
make
```

builds the firmware (`firmware/freertos.hex`, and `freertos_nolcd.hex` for the system test), generates the Verilog
with the firmware in the RAM, and runs Yosys, nextpnr-ecp5 and ecppack.

## 7. How it was checked

1. **The timer interrupt in the RV32IMF core** (`CoreIrqSpec`, 6 tests, **pass**), in lockstep with the reference
   model, which now models the interrupt: every interrupt the core takes must be pending in the model (MIE, MTIE,
   the line in its EX cycle), and every instruction that retires instead must not have one pending, except a
   division or an FPU operation already started.
   - MIE and MTIE, priority over an exception of the same instruction, mepc, mcause, mtval, MIE → MPIE.
   - Integer loops (MUL, DIV, loads, stores) under 116 interrupts: exact.
   - A division interrupted before it starts is re-run after MRET; one that has started finishes first.
   - **FDIV and FMADD** with the timer armed 0 to 40 cycles ahead: 33 interrupts taken before an FPU operation
     started (it then runs after MRET), the others after it finished; each retires once, in full; the accumulated
     result equals Java's `Math.fma` sequence bit for bit.
   - **FCVT, FSQRT, FDIV, FADD** under 119 interrupts: the sum equals the single-precision result computed in Scala,
     and fflags shows only NX (inexact).
   - 3,000 random instructions (integer and floating point: FMV, FADD, FMUL, FDIV, FMADD, FCVT, FSW) with 199
     interrupts at random times.

   ```bash
   sbt "testOnly rv32i.CoreIrqSpec"
   ```

2. **The Stage 10 core tests** (programs in lockstep, FP pipeline, timing, divider, CSRs) and the LCD port tests:
   **pass**, 32 tests in `CoreProgramSpec`, `CoreFpSpec`, `CoreFpPipeSpec`, `CoreTimingSpec`, `CoreDivSpec`,
   `CsrFileSpec` and `LcdSpec` (with `FPU_TESTS=10`, the short form of the FPU operand sweeps; 50 minutes): the
   interrupt changes leave every Stage 10 program, timing and floating-point result unchanged, and the LCD port works
   inside this system.

   ```bash
   FPU_TESTS=10 sbt "testOnly rv32i.CoreProgramSpec rv32i.CoreFpSpec rv32i.CoreFpPipeSpec rv32i.CoreTimingSpec rv32i.CoreDivSpec rv32i.CsrFileSpec rv32i.LcdSpec"
   ```

3. **The firmware at instruction level** (`tools/rvsim.py`, now with the F extension: each single-precision
   operation computed exactly and rounded to nearest; the fused operations with exact fractions), with the
   ST7735S model at placement 4: a 25-line session (`tools/throw_check.py`):
   - 15 throws, among them 20 m/s at 45° (the earlier program's example: 40.77 m, 2.88 s, 10.19 m), both angle
     branches (below and above 45°), 0 m/s, 0° and 90°, the largest input 9999.99 m/s at 44.99°, 0.01 m/s at
     89.99°, decimals and a comma; every printed digit compared with an independent model of the earlier program's
     computation (Python, each operation rounded to binary32), itself checked against double precision;
   - errors: A = 91, V alone, 5 digits before the point, 3 decimals, letters; an empty line; `help`; `pos`; `turn`;
     `search`, a throw while searching (printed, not drawn), the search finding placement 4 again, `pos 4`;
   - the LCD read back from the model's pixels after every line: the start screen, and for each throw the title
     (V, A), R, T, H and the status line.

   **Pass**: every reply in order, 25 prompts, no lost byte, 1,688 timer interrupts with task switches (the FP
   registers saved and restored each time). This check found one bug, now fixed: V typed without A was answered
   "A must be 0 to 90 degrees" (a stale value) instead of "type V and A".

   ```bash
   python3 tools/rvsim.py firmware/freertos.hex --place 4 --png /tmp
   ```

4. **The whole system, cycle by cycle** (`FpgaFreeRtosSpec`, "compute a throw"): the generated hardware (the RV32IMF
   core with its FPU and timer interrupt, the RAM with the firmware, the CLINT, the UART, the LCD port) runs the
   firmware built without LCD drawing (`firmware/freertos_nolcd.hex`; one LCD screen is 0.8 million cycles, too
   long for this simulator). The test types `20 45` on the UART at the board's byte rate (one byte every 2,170
   cycles) and checks the reply against a Scala model of the computation. **Pass** (89,305 cycles, 85 minutes):
   the banner, the prompt after 56,017 cycles, then exactly "V = 20.00 m/s, A = 45.00 deg / distance R = 40.77 m /
   time T = 2.88 s / height H = 10.19 m", computed in 0.040 ms (1,000 cycles at 25 MHz).

   A first version of this test typed one byte every 480 cycles, four times faster than the UART can deliver:
   two bytes were lost while the firmware switched tasks twice (each switch saving and restoring 32 f registers).
   At the real byte rate nothing is lost.

   The test's other part, the LCD start-up at placement 4, was not run for this project: with the FPU core the
   simulator runs at 15 to 20 cycles per second, so the 300,000 cycles would take about 5 hours. The LCD hardware
   is the one of the factorial project, where that test passed, and `LcdSpec` (item 2) checks it inside this system.

   ```bash
   sbt "testOnly rv32i.FpgaFreeRtosSpec -- -z \"compute a throw\""
   ```

5. **The hardware build:** synthesis, placement and routing complete with no warning, timing passes at 25 MHz
   (26.35 MHz), all 32 block RAMs carry the firmware image, and ecppack produces the bitstream.

**Not done:** this bitstream has not been run on a board. The LCD, its pins and the terminal side are those of the
factorial project, which worked on the board at placement 4.

## 8. Files

| Path | Contents |
|---|---|
| `firmware/main.c` | **The application**: the `console` and `worker` tasks, the throw (`prvThrow`, `prvSin`, `prvCos`), exact 2-decimal printing (`prvPutFix2`), the ST7735S driver and screens, the commands |
| `firmware/FreeRTOS-Kernel/portable/GCC/RISC-V/chip_specific_extensions/RISCV_MTIME_CLINT_rv32f/` | **The FP context** saved on task switches |
| `firmware/` | Also `FreeRTOSConfig.h`, `start.S`, `link.ld`, `lib.c`, `Makefile` (`-march=rv32imf -mabi=ilp32f -ffp-contract=off`), `placements.h`, `font8x16.h`, FreeRTOS V11.1.0, the built `freertos.elf` / `.hex` / `.lst` and `freertos_nolcd.hex` |
| `src/main/scala/rv32i/Core.scala`, `CsrFile.scala` | **The RV32IMF core with the timer interrupt** |
| `src/main/scala/rv32i/Fpu.scala`, `FpMisc.scala`, `FDecoder.scala`, `FRegFile.scala`, `FpRef.scala` | The F extension (unchanged from Stage 10) |
| `src/main/scala/rv32i/IceSugarPro.scala`, `Lcd.scala`, `Uart.scala`, `Headers.scala`, `PinTest.scala` | The system, the LCD port, the UART, the header tables, the pin test |
| `src/main/scala/rv32i/RefModel.scala` | The instruction-level reference model, with the timer interrupt |
| `src/test/scala/rv32i/CoreIrqSpec.scala` | **The interrupt tests** (integer and floating point) |
| `src/test/scala/rv32i/FpgaFreeRtosSpec.scala` | The real firmware on the whole system, cycle by cycle |
| `src/test/scala/rv32i/` | Also the Stage 10 core and FPU tests, `LcdSpec`, `PinTestSpec` |
| `tools/rvsim.py` | Instruction-level simulator of the system, now with the F extension (exactly rounded single precision) |
| `tools/throw_check.py` | The test session, the throw model and the checks |
| `tools/lcdmodel.py`, `tools/headers.py`, `tools/mkfont.py` | The LCD model, the header tables, the font |
| `fpga/` | `Makefile`, `icesugar_pro.lpf`, `allpintest.lpf`, `IceSugarProTop.bit`, `AllPinTest.bit`, `build/` |
| `doc/` | LCD pictures from the model |
| `DESIGN_NOTES.md` | Stage 10 design notes (the pipeline and the FPU) |
