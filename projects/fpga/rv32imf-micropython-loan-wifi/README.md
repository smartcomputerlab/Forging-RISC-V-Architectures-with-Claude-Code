# MicroPython on the RV32IMF core on the iCESugar-Pro with an ESP32 WiFi web page: the monthly repayment of a loan

The RV32IMF 5-stage pipelined core (Chisel, single-precision FPU) runs **MicroPython 1.24.1** on the iCESugar-Pro,
from the board's **32 MB SDRAM**. The application is a **Python script** (`micropython/app.py`): you type the amount
**A** of a loan, the yearly interest rate **I** (%) and the duration **N** (years) **on the USB terminal**, or **on
the web page of an ESP32-C3** (WiFi access point, linked to the board by UART1 on P2). The board computes, in single
precision on its FPU:

| | |
|---|---|
| monthly rate, number of payments | r = I / 12 / 100, n = 12 N |
| **monthly payment** | **M = A · r / (1 − (1 + r)^−n)** (M = A / n when I = 0) |
| total paid | T = M · n |
| total interest | C = T − A |

and shows them **on the terminal, on the PMOD-LCD 0.96" (P3) and on the web page**.

This is the MicroPython throw project (`rv32imf-micropython-throw-wifi`) with another computation. **The hardware is
the same, and so is the bitstream**: the same RV32IMF core with its FPU, SDRAM, caches, boot ROM, LCD port and UART1
to the ESP32. Only the MicroPython image (the second part of the flash file) and the ESP32-C3's program changed.

```
 phone / PC  --WiFi-->  ESP32-C3 (access point 192.168.4.1, web page)  --UART1 115200-->  iCESugar-Pro (RV32IMF, MicroPython)
 browser     <--------  GET /loan?a=200000&i=3.5&n=20, GET /results    <---------------  RES web 200000.00 3.50 20 1159.92 ...
                                                                                            |-> LCD 0.96" (P3)  |-> USB terminal
```

![The web page](doc/web_page.png)

(The page and the LCD pictures come from the tests: the system in the simulator, the ESP32-C3 program and a real
browser; the µs column shows the simulator's time, see section 3.)

## 1. Wiring

As in the throw project (ESP32-C3 with MicroPython):

| iCESugar-Pro P2 | FPGA ball | | ESP32-C3 | |
|---|---|---|---|---|
| column 1, row A | F2 | FPGA TX → | **GPIO1** (UART1 RX) | data to the ESP32-C3 |
| column 2, row A | D1 | ← FPGA RX | **GPIO0** (UART1 TX) | data from the ESP32-C3 |
| column 5 | GND | — | **GND** | always connect the grounds |

| Other | Where |
|---|---|
| PMOD-LCD 0.96 | **P3**, right half, the module's signal row on row B (placement 4) |
| USB-C | the iCELink: power, programming, the terminal |

- Both sides use 3.3 V logic: no level shifter.
- Power the ESP32-C3 from its own USB cable; only the grounds are joined.
- If the access point does not appear, lower `TX_POWER` (8.5 dBm) at the top of `main.py` to 5.0.

## 2. Programming

**The board:** one file, `fpga/icesugar_pro_micropython.bin` (the bitstream, the same as the throw project's, then
the MicroPython image at 1 MiB):

```bash
cp fpga/icesugar_pro_micropython.bin /media/$USER/iCELink/
```

or with `icesprog`:

```bash
icesprog fpga/icesugar_pro_micropython.bin
```

**The ESP32-C3** (MicroPython on it; **this program is new**: the loan's page and link):

```bash
mpremote cp esp32c3_micropython/main.py :main.py
```

```bash
mpremote reset
```

## 3. Using it

1. Power the board: the terminal (`picocom -b 115200 /dev/ttyACM0`) shows the boot ROM, MicroPython's banner and:

   ```
   MicroPython on RV32IMF (5-stage pipeline, FPU, Chisel) on iCESugar-Pro: the monthly repayment of a loan
   Type the amount A, the yearly interest rate I (%) and the years N, e.g. 200000 3.5 20, and Enter.
   Results here and on the LCD (P3, placement 4). help for more. Ctrl-C: the MicroPython prompt.
   WiFi: join the ESP32 access point iCESugar-Loan and open http://192.168.4.1 to compute from a browser.
   > 200000 3.5 20
   A = 200000.00, I = 3.50 % per year, N = 20 years (240 months)
   monthly payment  M = 1159.92
   total paid       T = 278380.66
   total interest   C = 78380.66
   (computed in 3.185 ms)
   (LCD drawn in 89.847 ms)
   >
   ```

   The board sends `HELLO RV32IMF loan` to the ESP32-C3 at start.

2. With a phone or a PC, join the WiFi network **iCESugar-Loan** (password **loan1234**) and open
   **http://192.168.4.1**. Type A, I and N and press **Compute**: the result appears on the page, on the LCD, and on
   the terminal as `[web] 200000 3.5 20`. Loans typed on the terminal appear in the page's table as `usb`.

![the LCD](doc/lcd_loan.png)

**The times** above come from the cycle-level simulation of the hardware at 25 MHz (`hwsim/`, with the SDRAM and the
caches): about **3 ms** for a loan (2.6 ms for 3 years, 3.2 ms for 20: the powering takes log₂ n steps) and
**88 ms** to redraw the LCD. (The LCD picture and the web page's µs column come from the instruction-level simulator, which runs 5
instructions per µs: slower than the board.)

**Commands** (`help` lists them):

| Command | |
|---|---|
| `A I N` | a loan: amount A (up to 7 digits and 2 decimals, so up to 9999999.99), yearly rate I in % (up to 2 digits and 2 decimals: 0 to 99.99), years N (whole, 1 to 50), separated by spaces or commas: `200000 3.5 20`, `250000, 2.75, 25` |
| `pos <k>` | use LCD placement k (1 to 4); `pos` alone shows the placement in use |
| `search` | search for the LCD (each placement in turn, 3 s each) |
| `turn` | turn the LCD picture by 180 degrees |
| `help` or `?` | the list |

Backspace / DEL delete the last character, Ctrl-U the whole line; the line ends with CR, LF or CR LF; arrow keys are
ignored. Lines up to 39 characters. Bytes typed while the board is busy wait in the 256-byte receive FIFO.

**The link with the ESP32-C3** (UART1, 115200 baud 8N1, one ASCII line per message, LF at the end):

| Direction | Line | Meaning |
|---|---|---|
| ESP32 → board | `200000 3.5 20` | a loan from the web page |
| board → ESP32 | `HELLO RV32IMF loan` | the board has started |
| board → ESP32 | `RES web 200000.00 3.50 20 1159.92 278380.66 78380.66 3185` | a result: source (`web` or `usb`), A, I, N, M, T, C, computing time in µs |
| board → ESP32 | `ERR web N must be 1 to 50 years` | a refused loan (`ERR usb ...` for one typed on the terminal) |

From the web, only loans are accepted (`ERR web only loans: A I N` otherwise).

## 4. The computation in single precision

**The problem.** The FPU computes in IEEE 754 single precision: 24 significant bits, about 7 decimal digits. The
obvious way, (1 + r)^n by repeated multiplication, fails: r is about 0.003, so 1 + r keeps only about 5 of r's
digits, and n multiplications (240 for 20 years) add n rounding errors. I measured it on 4,000 random loans: up to
**1.3·10⁻³ relative error**, the cents wrong in about half the cases.

**What `app.py` does instead** (`loan100`): it computes **u = (1 + r)^n − 1** by binary powering (about log₂ n
squarings and multiplications, 9 to 15 steps) **in "minus one" form**, where the small numbers are kept as they are
instead of being added to 1:

| Step | Formula | Single-precision operations |
|---|---|---|
| squaring | (1 + b)² − 1 = b · (2 + b) | `b = b * (2.0 + b)` |
| multiplying | (1 + u)(1 + b) − 1 = u + b + u · b | `u = u + b + u * b` |
| the payment | A r / (1 − (1 + r)^−n) = A r (1 + u) / u | `m = a * r * (1.0 + u) / u` |

Over the same 4,000 loans the worst relative error is **3.4·10⁻⁷**, about 3 ulps of single precision: 4,000 times
better. What that means for the cents (20,000 random loans, against the exact formula in 60-digit decimal
arithmetic):

| Monthly payment M | cents exactly right | 1 cent off | more |
|---|---|---|---|
| up to 1,000 | 99.5 % | 0.5 % | 0 |
| 1,000 to 10,000 | 96.5 % | 3.5 % | 0 |
| 10,000 to 100,000 | 72 % | 27 % | 1 % |
| above 100,000 | 35 % | 41 % | 24 % |

Above about 10,000 a single-precision number itself cannot hold cents exactly (its spacing reaches 0.001 at 8,192
and 0.0156 at 131,072): that is the format, not the method. A bank's figures would need double precision (which the
F extension does not have) or decimal integers. T and C are computed on the FPU from the unrounded M (T = M · n), so T
can differ by a few cents from "M rounded to the cent, times n".

**The rest** is the throw project's: every Python float operation is one FPU instruction, rounded to nearest, in a
fixed order, so an independent model (`tools/loan_check.py`) reproduces every bit; results are printed rounded half
up to 2 decimals from the exact value of the float (`fix2`, with small integers only: MicroPython's integers here
stop at 2^30). The input limits keep everything within that range: A ≤ 9999999.99 is at most 999,999,999 hundredths,
and the largest total, T = 499950016.00 (A = 9999999.99, I = 99.99 %, N = 50), is below 2^30.

**Ctrl-C** stops the console (`KeyboardInterrupt`) and gives the MicroPython prompt:

```
>>> app.loan(200000, 3.5, 20)
(1159.919, 278380.7, 78380.66)
>>> [app.fix2(x) for x in app.loan(200000, 3.5, 20)]
['1159.92', '278380.66', '78380.66']
>>> app.run()                                         # the console again
```

(MicroPython prints floats with 7 significant digits, so 278380.65625, the float's exact value, shows as 278380.7;
`fix2` gives it to the cent.)

**The `board` module** is the throw project's (`board.usb_read`, `board.write`, `board.esp_read`, `board.esp_send`,
`board.ticks_us`, the LCD functions; see `help()` at the prompt).

## 5. The hardware (the same as the throw project's)

Nothing changed in the hardware for the loan: the sources (`src/`), the boot ROM and the pin file are the throw
project's, byte for byte, and `fpga/build/MpyTop.bit` is its bitstream. The table describes what the MicroPython
projects added to the RV32IMF core of the FreeRTOS projects.

| Part | File | What |
|---|---|---|
| **Core: memory waits** | `Core.scala` | fetch and data ports have `ready` and `nextAddr`. Fetch not ready: a bubble goes into ID. A load/store not ready: MEM holds, WB gets bubbles, IF/ID/EX freeze (EX commits, traps and redirects nothing meanwhile, and its operands are refreshed from the forwarding paths) |
| **SDRAM controller** | `Sdram.scala` (`SdramCtrl`) | IS42S16160B at 25 MHz: CAS latency 2, 16-byte line reads (burst 8), word writes (2 halfwords with byte masks), auto-precharge on every access, a refresh every 160 cycles (6.4 µs), the power-up sequence (200 µs, precharge, 8 refreshes, mode 0x223) |
| **Caches** | `Sdram.scala` (`LineCache`, `SdramArbiter`) | 8 KiB instruction cache and 8 KiB write-through data cache, direct-mapped, 16-byte lines, read at the core's next address, so a hit costs no extra cycle; a miss about 13 cycles, a store about 6 |
| **SDRAM clock** | `MpySoc.scala` (`MpyTop`) | the system clock inverted by an `ODDRX1F`: the SDRAM samples in the middle of our cycle (20 ns margins at 40 ns) |
| **Boot ROM** | `boot/boot.c`, `MpySoc.scala` | 4 KiB of block RAM in the bitstream at 0x00000000 (reset address) |
| **SPI flash port** | `MpySoc.scala` | `SpiMaster` on registers 0x10000020–28; the clock through `USRMCLK` (the configuration clock pin), CS# on N8, MOSI T8, MISO T7 (balls from LiteX's board file) |
| **UART receive FIFO** | `Uart.scala` | 256 bytes, so text pasted into the REPL is kept |
| **UART1 to and from the ESP32** | `MpySoc.scala`, `Uart.scala` | **new here:** the FreeRTOS throw-wifi project's UART1 (`UartTx` and `UartRxFifo` with a 256-byte receive FIFO, 115200 baud) on registers 0x1000002C (UART1_TX), 0x10000030 (UART1_STATUS: bit 0 transmitter ready, bit 1 a byte waits, bit 2 a byte was lost) and 0x10000034 (UART1_RX); 0x20–0x28 are taken by the flash here. Pins `esp_tx` on P2 column 1, row A (F2), `esp_rx` on P2 column 2, row A (D1, pull-up) |

Memory map: 0x00000000 boot ROM, 0x02000000 CLINT, 0x10000000 I/O (LED, UART, LCD, I2C, flash, UART1), 0x80000000 SDRAM.
MicroPython: code and data from 0x80000000, then 1 MiB heap and 64 KiB stack (`micropython/link.ld`).

**Last build** (Yosys, nextpnr-ecp5 `--seed 4`, ecppack):

| Resource | Used | Of |
|---|---|---|
| LUT4 | 15,578 (64 %) | 24,288 |
| Flip-flops | 4,400 (18 %) | 24,288 |
| DP16KD block RAM | 14 (both caches, the boot ROM twice, UART1's receive FIFO) | 56 |
| MULT18X18D | 4 | 28 |
| I/O pins | 68 (39 for the SDRAM, 3 for the flash, 2 for UART1) | 197 |

Maximum frequency **26.17 MHz**, constraint 25 MHz: **pass** (4.7 %). Seeds 2, 3, 4, 6 gave 25.20, 23.99 (fail),
26.17, 24.58 (fail) MHz: the margin depends on the placement; if a change makes the build fail timing, try other
seeds (`make -C fpga SEED=2`).
The flash file (loan): bitstream 371,935 bytes, MicroPython image 194,624 bytes at 0x100000, 1,243,200 bytes in all.

**Fixed after the first try on the board:** the first bitstream stopped at the boot ROM with
`boot: address test at 0x80000000: 0x0001a5a5, expected 0xa5a50000`: every SDRAM read came one halfword late (the
low half read was the high half written, the high half was the next halfword). The controller waited 4 cycles for
read data instead of 3: I had taken CAS latency 2 to mean data after the *second* clock edge following the READ,
while the SDRAM drives it after the *first* and it is sampled at the second. My SDRAM model had the same mistake,
so the simulation could not see it. Both are fixed (`ReadLatency` = 3). With the old controller, the corrected
model now fails exactly as the board did (low half read = high half expected), and the fixed controller passes.

**Fixed after the second try on the board:** the boot ROM then passed its tests and started MicroPython, but the
boot message came again and again, with nothing from MicroPython. The new hardware simulation (`hwsim/`, section 8, item 5)
showed it: half a second after the start, the core trapped (store address misaligned, address 0x70f) at 0x800211cc,
the trap vector is 0, so the boot ROM started again. The instruction executed at 0x800211cc was not the `auipc`
that is there but `sh a1, 0x710(a0)` from 0x800002dc. **The instruction cache had filled a line with the wrong
code:** a fetch missed at 0x800002d0, the refill started, the next cycle a `ret` sent the fetch to 0x800211cc, and
the cache wrote the line read for 0x800002d0 under the address it was now asked for (it used the requester's
current address during the whole refill). The cache now latches the line address when a refill starts
(`refillLine`) and fills that line under its own tag. `SdramSpec` now also jumps to another address while a fetch
waits: the old cache fails it at cycle 134, the fixed one passes.

## 6. Changing the application

Edit `micropython/app.py`, then rebuild the image and the flash file (the bitstream does not change):

```bash
make -C micropython MICROPY_TOP=/path/to/micropython
```

```bash
python3 tools/mkimage.py --combine fpga/build/MpyTop.bit micropython/build/mpy.img fpga/icesugar_pro_micropython.bin
```

MicroPython's source: `git clone --depth 1 --branch v1.24.1 https://github.com/micropython/micropython`.
Toolchain: clang and ld.lld with the RISC-V target (no C library needed: `micropython/include` has the few headers,
`libextra.c` the few runtime helpers). For a quick try, functions can also be typed at the prompt.

## 7. Building everything

```bash
make -C boot
```

```bash
make -C micropython MICROPY_TOP=/path/to/micropython
```

```bash
make -C fpga
```

The last step generates the Verilog (`sbt "runMain rv32i.EmitMpy"`), runs Yosys, nextpnr-ecp5 and ecppack, and
writes `fpga/build/icesugar_pro_micropython.bin` (the ready-made one is `fpga/icesugar_pro_micropython.bin`).

## 8. How it was checked

1. **The loan session against the MicroPython system** (`tools/loan_session.py` with `tools/loan_check.py`,
   **pass**). `tools/loan_check.py` has the same form as the throw projects' `throw_check.py`: an independent model
   of the computation (each operation rounded to binary32 in Python, results rounded half up with `Decimal` from
   their exact value), checked itself against the exact formula in 60-digit decimal arithmetic (below 10⁻⁶
   relative on every session loan), a 33-line session, and the checks of the terminal, the LCD and the lines to the
   ESP32. `tools/mpysim.py` runs the RV32IMF instruction by instruction from the boot ROM on, then MicroPython and
   `app.py`, with the LCD model and UART1 in both directions. Result:
   - 32 lines (27 typed on the terminal, 5 from the "ESP32": `200000 3.5 20`, `15000,6,5`, `1000 5 60`, `help`,
     `7.5 abc`), every reply in order, 33 prompts;
   - **every digit of every result as the model's**: 200000 at 3.5 % for 20 years (1159.92), 10000 at 5 % for 3
     years (299.71), no interest (`12000 0 2`: 500.00), the largest (`9999999.99 99.99 50`: M = 833250.00,
     T = 499950016.00), the smallest (`0.01 0.01 1`), 1 and 50 years;
   - the refusals: N = 0, 51 or 2.5, an 8-digit amount, I = 123, 3 decimals, 2 numbers only, text;
   - every LCD screen read back from the model's pixels (the start screen, each result, the search reaching the real
     placement, `pos 4`);
   - **the 20 lines to the ESP32 exactly as expected** (`HELLO RV32IMF loan`, `RES usb` / `RES web` with every digit,
     `ERR`);
   - no received byte lost.

   ```bash
   python3 tools/loan_session.py boot/boot.hex <flash file>
   ```

1b. **The web page, end to end** (`tools/upy_check.py` + `tools/web_check.js`, **pass**): the ESP32-C3 program
   (`esp32c3_micropython/main.py`) runs on the PC's Python (stand-ins only for `machine.UART`, wired to the simulated
   board's UART1, `machine.Pin` and `network.WLAN`); its own web server serves the page; a real browser (Playwright,
   headless Chromium) uses it. 8 checks: the page shows the board as connected (HELLO); the form's loan 200000 at
   3.5 % for 20 years returns M = 1159.92, T = 278380.66, C = 78380.66, is listed as `web`, is drawn on the LCD and
   shown on the terminal as `[web] 200000 3.5 20`; a loan typed on the terminal (10000, 5 %, 3 years) is listed as
   `usb`; N = 60 shows the board's error; A = `12x` is refused by the ESP32-C3. (The first screenshot showed the
   8-column table wider than a phone screen: it now scrolls inside its card, with short headings.)

   ```bash
   python3 tools/upy_check.py boot/boot.hex <flash file> --port 8767 --test-port 8768 &
   node tools/web_check.js 8767 shot.png 8768
   ```

2. **The SDRAM controller and the caches** (`SdramSpec`, **pass**): the Chisel controller with an instruction
   cache, a data cache and the arbiter, against a model of the SDRAM chip (`SdramModel.scala`).
   - **The model checks the datasheet rules on every command:** only NOPs during the power-up wait; precharge-all
     and refreshes before the mode register; the mode register value; a refresh at least every 7.8 µs; ACTIVE only
     on an idle bank, after tRP; READ/WRITE only on the open row, after tRCD; tRAS, tWR, tRFC; no bus fight on DQ.
     It returns read data with the CAS latency 2 timing worked out for the inverted clock, and garbage on DQ when
     the chip would not drive it.
   - **Traffic:** random loads, stores (every byte-enable pattern) and fetches on 16-line caches, so evictions and
     refills happen all the time.
   - **Jumps during a miss:** the fetch side also moves to another address while it waits, as the core does after
     a branch (one waiting cycle in 12).
   - **Result** (read latency 3, refill line latched): 73,029 cycles; 2,174 loads, 1,092 stores, 3,000 fetches
     (5,798 jumps while waiting), every one right; 4,800 line reads, 2,184 halfword writes, 453 refreshes (longest
     gap 173 cycles, limit 195); the SDRAM holds every stored word at the end. The previous cache fails it at
     cycle 134 (a fetch got the line of the address it had left). The first version of the model (and of the controller) had the read
     data one cycle too late: see section 5.

3. **The core with memory waits.** `CoreSim` (the lockstep harness that compares every retired instruction with
   the reference model) can make fetches and loads/stores randomly "not ready" (`MEM_WAITS=0.3`).
   - **Integer programs and 3,000 random instructions:** pass with 30 % waits.
   - **FP pipeline programs:** every instruction matches the reference model with waits; only the tests' exact
     stall counts differ, as expected.
   - **This found a real bug, fixed:** while EX waited on a load or store in MEM, a value forwarded from WB vanished
     when WB turned into bubbles, and EX then used the stale register value (a REM gave 1 instead of 0). EX's
     operands are now refreshed from the forwarding paths every frozen cycle.

   **Zero-wait regression** (memory always ready: the cycle counts must not change): **43 of 43 pass**. It covers
   `CoreProgramSpec`, `CoreFpSpec`, `CoreFpPipeSpec`, `CoreTimingSpec` (cycle-exact), `CoreDivSpec`, `CoreIrqSpec`,
   `CsrFileSpec`, `LcdSpec`, `I2cSocSpec` and `MemorySpec`, with `FPU_TESTS=10`. `MemorySpec` needs
   `program.hex` and `data.hex` of Stage 10: the earlier projects had lost them, so they are back in this folder.

   ```bash
   FPU_TESTS=10 sbt "testOnly rv32i.CoreProgramSpec rv32i.CoreFpSpec rv32i.CoreFpPipeSpec rv32i.CoreTimingSpec rv32i.CoreDivSpec rv32i.CoreIrqSpec rv32i.CsrFileSpec rv32i.LcdSpec rv32i.I2cSocSpec rv32i.MemorySpec"
   ```

   ```bash
   MEM_WAITS=0.3 sbt "testOnly rv32i.CoreProgramSpec"
   ```

4. **The whole system, cycle by cycle** (`MpySocSpec`): the generated hardware (core with waits, boot ROM, SDRAM
   controller and caches against the SDRAM model, the flash port against a flash model) boots a small test program
   from the flash (MicroPython itself is far too long for this simulator). The run took 46,405 cycles (2 h 15 min):
   - the boot ROM (`boot_sim.hex`: the real ROM with a 1 KiB data test) printed "SDRAM ok";
   - it sent 0xAB, then 0x03, read 337 bytes from the flash, found the checksum right, and jumped to 0x80000000;
   - the program, running from the SDRAM through the instruction cache, wrote 64 words, read them back through the
     data cache, and printed "OK" (not "BAD");
   - the SDRAM model saw 182 line reads, 872 halfword writes and 288 refreshes, and no timing violation.

   **The run's verdict was "failed", because of the test bench, not the hardware.** The program writes "\n" and then
   sets the LED. The test stopped decoding the UART when the LED changed, so the "\n" (80 cycles on the line) was
   never collected, and the check "ends with OK\n" failed. The check is now "OK" and no "BAD". **It has not been run
   again since** (2 h 15 min).

   An earlier run found a mistake in the test's own flash model: it changed MISO at the rising clock edge that ends
   a byte, while a real flash changes it only after the falling edge. That corrupted the last bit of each byte.
   The model is fixed; the hardware was right.

   ```bash
   sbt "testOnly rv32i.MpySocSpec rv32i.SdramSpec"
   ```

5. **The whole system as hardware, at full length** (`hwsim/`, **pass**): the Chisel Verilog of `MpySoC` (the throw
   project's), compiled to C++ by Yosys's CXXRTL backend, with the SDRAM and flash models, decoders on both TX pins
   and serial senders into both receive pins, running the real flash file. **The loan version, in 75 million cycles
   (3 s of board time):** the banner and `HELLO RV32IMF loan` on the UART1 pin; `200000 3.5 20` sent into the UART1
   receive pin: `[web] 200000 3.5 20` and the results on the terminal, `RES web 200000.00 3.50 20 1159.92 278380.66
   78380.66 3185` on the UART1 pin; `10000 5 3` typed into the terminal's receive pin: `RES usb 10000.00 5.00 3 299.71
   10789.52 789.52 2553`. A loan takes 2.6 to 3.2 ms at 25 MHz, an LCD redraw 86 to 90 ms. No trap, no SDRAM timing
   error.

   ```bash
   make -C hwsim run          # or YOWASP=1 CXXRTL_INC=<yosys share>/include/backends/cxxrtl/runtime
   ```

6. **The hardware build:** the throw project's bitstream, unchanged (26.17 MHz at 25 MHz); the flash file is that
   bitstream with the loan's MicroPython image (checked: both parts byte for byte).

The tests of the previous MicroPython project (`SdramSpec`, the core tests with memory waits, the zero-wait
regression) were not rerun here: UART1 is the only hardware change, a separate I/O block on new registers (the
FreeRTOS throw-wifi project's transmitter and receive FIFO, tested there by `UartFifoSpec` and `Uart1SocSpec`).

**Not done:**
- **On the board so far:** the MicroPython SHT40 project, its LoRa and MQTT versions and the throw version work.
  This loan version uses the throw version's bitstream; its MicroPython program and the ESP32-C3's are new. The
  parts a simulation cannot fully vouch for:
  - **the SDRAM's real timing** with the inverted clock on this board's wiring (analysed for 40 ns cycles, checked
    only against my model);
  - **the flash pins and `USRMCLK`** (balls from LiteX's board file);
  - **writing a 1.2 MB file through the iCELink.**

  The boot ROM's messages are there to tell which part fails, if one does.
- MicroPython's speed on the real core is not measured. The simulator counts instructions, not cycles: cache
  misses and SDRAM writes make the real core slower than one instruction per clock.

## 9. Files

| Path | Contents |
|---|---|
| `src/main/scala/rv32i/Core.scala` | the RV32IMF core, now with memory waits |
| `src/main/scala/rv32i/Sdram.scala` | **SDRAM controller, caches, arbiter** |
| `src/main/scala/rv32i/MpySoc.scala` | **the MicroPython system** (`MpySoC`), the top level (`MpyTop`), `EmitMpy` |
| `src/main/scala/rv32i/` | also the FPU, the LCD port, `SpiMaster`, the UART, `IceSugarPro.scala` (the FreeRTOS-generation system, used by the I2C and LCD tests) |
| `boot/` | **the boot ROM** (`boot.c`), `boot.hex` (in the bitstream), `boot_sim.hex` (1 KiB data test, for `MpySocSpec`) |
| `micropython/` | **the MicroPython port**: `mpconfigport.h`, `main.c`, `modboard.c` (the `board` module), `uart_core.c`, `app.py` (**the application**: the loan, the console, the LCD, the link with the ESP32), `link.ld`, `Makefile`, `include/`, `libextra.c`, `font8x16.h` |
| `src/test/scala/rv32i/SdramSpec.scala`, `SdramModel.scala` | the controller and caches against an SDRAM model that checks the datasheet timing |
| `src/test/scala/rv32i/MpySocSpec.scala` | the whole system cycle by cycle: boot ROM, flash, SDRAM, caches, a program run from the SDRAM |
| `src/test/scala/rv32i/CoreSim.scala` | the core tests' harness, with random memory waits (`MEM_WAITS=0.3`) |
| `tools/mpysim.py` | the instruction-level simulator of the system (UART1 in both directions) |
| `tools/mkimage.py` | the image header and the combined flash file |
| `esp32c3_micropython/main.py` | **the ESP32-C3 program** (MicroPython: access point iCESugar-Loan, the loan's web page, the link) |
| `tools/loan_check.py` | the model of the computation, the session and the checks |
| `tools/loan_session.py` | plays that session against the MicroPython system (`tools/mpysim.py`) |
| `tools/upy_check.py`, `tools/web_check.js` | the ESP32-C3 program against the simulated system, and the browser test |
| `hwsim/` | **the whole system as hardware** (CXXRTL): `hwsim.cc` (SDRAM and flash models, decoders and senders on both UARTs, trap report, signal trace), `Makefile`; the Verilog comes from `EmitSocSim` in `MpySoc.scala` |
| `fpga/` | `Makefile`, `icesugar_pro.lpf` (generated by `tools/headers.py`), **`icesugar_pro_micropython.bin`** (bitstream + MicroPython, for the flash), `build/` (`MpyTop.bit`, `MpyTop.v`, logs) |
| `program.hex`, `data.hex` | Stage 10 test program and data, for `MemorySpec` |
