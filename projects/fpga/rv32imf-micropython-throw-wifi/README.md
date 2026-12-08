# MicroPython on the RV32IMF core on the iCESugar-Pro with an ESP32 WiFi web page: the throw of an object

The RV32IMF 5-stage pipelined core (Chisel, single-precision FPU) runs **MicroPython 1.24.1** on the iCESugar-Pro,
from the board's **32 MB SDRAM**. The application is a **Python script** (`micropython/app.py`): you type the speed V
and the angle A of a throw **on the USB terminal**, or **on the web page of an ESP32** (WiFi access point, linked to
the board by UART1 on P2); the board computes the distance R, the flight time T and the highest point H in single
precision on its FPU, and shows them **on the terminal, on the PMOD-LCD 0.96" (P3) and on the web page**.

This is the FreeRTOS throw-wifi project (`rv32imf-freertos-throw-wifi`) redone in MicroPython:

- **the same texts, commands and results, digit for digit**: the same single-precision computation (the same float
  constants, the same order of operations) and the same exact rounding to 2 decimals;
- **the same link to the ESP32** (`20 45` in, `RES web 20.00 45.00 40.77 2.88 10.19 ...` out), so **both ESP32
  programs of that project are used unchanged**: `esp32c3_micropython/main.py` (ESP32-C3, MicroPython) and
  `esp32/throw_ap/throw_ap.ino` (ESP32 DevKit, Arduino). If your ESP32-C3 still has that program, there is nothing
  to do on its side.

```
 phone / PC  --WiFi-->  ESP32 (access point 192.168.4.1, web page)  --UART1 115200-->  iCESugar-Pro (RV32IMF, MicroPython)
 browser     <--------  GET /throw?v=20&a=45, GET /results          <---------------  RES web 20.00 45.00 40.77 2.88 10.19 ...
                                                                                        |-> LCD 0.96" (P3)  |-> USB terminal

 power-up: boot ROM (in the FPGA) --tests--> SDRAM; --copies--> MicroPython image from the SPI flash (194 KB) --> runs app.py
```

![The web page](doc/web_page.png)

(The page and the LCD pictures come from the tests: the system in the simulator, the ESP32 program and a real
browser; the µs column shows the simulator's time, see section 3.)

## 1. Wiring

As in the FreeRTOS throw-wifi project. **ESP32-C3** (MicroPython, `esp32c3_micropython/main.py`):

| iCESugar-Pro P2 | FPGA ball | | ESP32-C3 | |
|---|---|---|---|---|
| column 1, row A | F2 | FPGA TX → | **GPIO1** (UART1 RX) | data to the ESP32-C3 |
| column 2, row A | D1 | ← FPGA RX | **GPIO0** (UART1 TX) | data from the ESP32-C3 |
| column 5 | GND | — | **GND** | always connect the grounds |

Or an **ESP32 DevKit** (Arduino, `esp32/throw_ap/throw_ap.ino`): F2 → **GPIO16** (RX2), D1 ← **GPIO17** (TX2), GND.

| Other | Where |
|---|---|
| PMOD-LCD 0.96 | **P3**, right half, the module's signal row on row B (placement 4) |
| USB-C | the iCELink: power, programming, the terminal |

- Both sides use 3.3 V logic: no level shifter.
- Power the ESP32 from its own USB cable; only the grounds are joined.
- If the ESP32-C3's access point does not appear, lower `TX_POWER` (8.5 dBm) at the top of `main.py` to 5.0.

## 2. Programming

The flash holds both the bitstream and, at 1 MiB, the MicroPython image: **one file** for everything,
`fpga/icesugar_pro_micropython.bin` (the bitstream padded with 0xFF to 1 MiB, then the image). Copy it onto the
iCELink drive, as with the earlier `.bit` files:

```bash
cp fpga/icesugar_pro_micropython.bin /media/$USER/iCELink/
```

or with `icesprog`:

```bash
icesprog fpga/icesugar_pro_micropython.bin
```

This version has a new bitstream (UART1 with a receiver): program this file, not the one of the other MicroPython
projects.

**The ESP32** (only if it does not already have the program of the FreeRTOS throw-wifi project):

```bash
mpremote cp esp32c3_micropython/main.py :main.py
```

```bash
mpremote reset
```

(ESP32-C3 with MicroPython; or, for an ESP32 DevKit, open `esp32/throw_ap/throw_ap.ino` in the Arduino IDE, board
"ESP32 Dev Module", Upload.)

## 3. Using it

1. Power the board: the terminal (`picocom -b 115200 /dev/ttyACM0`) shows the boot ROM, MicroPython's banner and:

   ```
   MicroPython on RV32IMF (5-stage pipeline, FPU, Chisel) on iCESugar-Pro: the throw of an object
   Flat ground, no air drag, g = 9.81 m/s^2. Type V (m/s) and A (degrees), e.g. 20 45, and Enter.
   Results here and on the LCD (P3, placement 4). help for more. Ctrl-C: the MicroPython prompt.
   WiFi: join the ESP32 access point iCESugar-Throw and open http://192.168.4.1 to throw from a browser.
   > 20 45
   V = 20.00 m/s, A = 45.00 deg
   distance  R = 40.77 m
   time      T = 2.88 s
   height    H = 10.19 m
   (computed in 3.451 ms)
   (LCD drawn in 82.325 ms)
   >
   ```

   The board sends `HELLO RV32IMF throw` to the ESP32 at start.

2. With a phone or a PC, join the WiFi network **iCESugar-Throw** (password **throw1234**) and open
   **http://192.168.4.1**. Type V and A and press **Throw**: the result appears on the page, on the LCD, and on the
   terminal as `[web] 20 45`. Throws typed on the terminal appear in the page's table as `usb`.

![the LCD](doc/lcd_throw.png)

**The times** above come from the cycle-level simulation of the hardware at 25 MHz (`hwsim/`, with the SDRAM and
the caches): about **3.5 ms** for a throw and **82 ms** to redraw the LCD. MicroPython computes a throw in a few
milliseconds instead of the C firmware's 40 µs: every float operation is an interpreted bytecode with a heap
object, not one FPU instruction. The results are the same, digit for digit. (The LCD picture and the web page's µs
column come from the instruction-level simulator, which runs 5 instructions per µs: 4.5 ms there.)

**Commands** (as in the FreeRTOS project, `help` lists them):

| Command | |
|---|---|
| `V A` | a throw: V in m/s (0 to 9999.99), A in degrees (0 to 90), up to 2 decimals, separated by a space or a comma: `20 45`, `12.5, 30.25` |
| `pos <k>` | use LCD placement k (1 to 4); `pos` alone shows the placement in use |
| `search` | search for the LCD (each placement in turn, 3 s each) |
| `turn` | turn the LCD picture by 180 degrees |
| `help` or `?` | the list |

Backspace / DEL delete the last character, Ctrl-U the whole line; the line ends with CR, LF or CR LF; arrow keys are
ignored. Lines up to 39 characters (a bell beyond). Bytes typed while the board is busy wait in the 256-byte receive
FIFO.

**The link with the ESP32** (UART1, 115200 baud 8N1, one ASCII line per message, LF at the end; unchanged):

| Direction | Line | Meaning |
|---|---|---|
| ESP32 → board | `20 45` | a throw from the web page |
| board → ESP32 | `HELLO RV32IMF throw` | the board has started |
| board → ESP32 | `RES web 20.00 45.00 40.77 2.88 10.19 4484` | a result: source (`web` or `usb`), V, A, R, T, H, computing time in µs |
| board → ESP32 | `ERR web A must be 0 to 90 degrees` | a refused throw (`ERR usb ...` for one typed on the terminal) |

From the web, only throws are accepted (`ERR web only throws: V A` otherwise).

## 4. The Python program and the REPL

**`app.py`** is the FreeRTOS firmware's `main.c` in Python:

- `throw100(v100, a100)`: V and A in hundredths; sin and cos as polynomials on [0, π/4] (Taylor series to x⁹ and
  x¹⁰, Horner's scheme), the angle reduced exactly in integer hundredths of a degree (above 45°: sin(A) = cos(90° −
  A)); then R = V² (sc + sc) / g, T = (vs + vs) / g, H = V² (s·s) / (g + g). **Every Python float operation is one
  single-precision FPU instruction**, rounded to nearest, in the C code's order (MicroPython never fuses a multiply
  and an add, which is what the C version needed `-ffp-contract=off` for). The constants (9.81f, π/18000, the
  Taylor coefficients) are the C program's float values, built exactly as `ldexp(mantissa, exponent)` rather than
  from decimal literals.
- `fix2(f)`: rounding half up to 2 decimals **from the exact value of the float**, as the firmware's `prvPutFix2`.
  MicroPython's integers here stop at 2^30 (no big integers), and f · 100 with a 24-bit significand needs 31 bits:
  the rounding is rearranged (`floor((floor(frac · 25 / 2^(k−3)) + 1) / 2)`) so that no intermediate value exceeds
  2^30. Checked on every result of the session, up to R = 10193659.00 m (V = 9999.99 m/s).
- `parse`, `execute`, `run`: the command line (the same limits and messages), the LCD screens, the console loop that
  reads the terminal and the ESP32 byte by byte.

**Ctrl-C** stops the console (`KeyboardInterrupt`) and gives the MicroPython prompt:

```
>>> app.throw(20, 45)
(40.77472, 2.883208, 10.19368)
>>> [app.fix2(x) for x in app.throw(20, 45)]
['40.77', '2.88', '10.19']
>>> app.fix2(0.005), app.fix2(0.015), app.fix2(2.675)     # the exact values are just below: 0.00499999989...
('0.00', '0.01', '2.67')
>>> app.esp('RES usb 1.00 2.00 3.00 4.00 5.00 6')     # a line of your own to the ESP32
>>> app.run()                                         # the console again
```

- **Ctrl-D** at the prompt: soft reset, and the console starts again.
- Floats are single precision, on the core's FPU. Integers go up to 2^30.

**The `board` module** (`micropython/modboard.c`, in C):

| Function | |
|---|---|
| `board.usb_read()` | **new:** the next byte typed on the terminal, or −1; Ctrl-C raises `KeyboardInterrupt` |
| `board.write(text)` | **new:** text to the terminal as it is (`\r\n` written by the program, no translation) |
| `board.esp_read()` | **new:** the next byte from the ESP32 (UART1's 256-byte FIFO), or −1 |
| `board.esp_send(data)` | bytes to the ESP32 (UART1); `app.esp(text)` adds the line end |
| `board.ticks_us()` | **new:** microseconds (the CLINT's 1 MHz counter) |
| `board.lcd_init(place=3, turn=0)`, `board.lcd_turn(t)` | start the LCD at a placement; turn the picture (**new**, MADCTL only) |
| `board.lcd_fill(...)`, `board.lcd_text(...)` | drawing |
| `board.led(c)`, `board.sleep_ms(n)`, `board.ticks_ms()`, `board.i2c_write/read` | as before |

**Also fixed here:** `board.sleep_ms` looks for Ctrl-C on the terminal; it used to throw away any other byte typed
during the wait. It now keeps them for `usb_read` and the REPL.

## 5. The hardware (what is new)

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
The flash file: bitstream 371,935 bytes, MicroPython image 194,528 bytes at 0x100000, 1,243,104 bytes in all.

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

1. **The throw session of the FreeRTOS project, against the MicroPython system** (`tools/throw_session.py` with
   `tools/throw_check.py`, **pass**). `tools/throw_check.py` is the FreeRTOS project's, unchanged: an independent
   model of the computation (each operation rounded to binary32 in Python, results rounded half up with
   `Decimal` from their exact value, and a sanity check against double precision), the 30-line session, and the
   checks of the terminal, the LCD and the lines to the ESP32. `tools/mpysim.py` runs the RV32IMF instruction by
   instruction with the system's memory map, from the boot ROM on (the SDRAM test, the copy of the image from the
   flash model), then MicroPython and `app.py`, with the LCD model and UART1 in both directions. Result:
   - 29 lines (20 typed on the terminal, 5 from the "ESP32": `30 60`, `12.25,40`, `20 95`, `help`, `7.5 abc`;
     `pos`, `search`, `turn`, errors), every reply in order, 30 prompts;
   - **every digit of every result as the model's**, including the extremes `9999.99 44.99` (R = 10193659.00 m,
     H = 2547525.00 m: the small-integer rounding at its largest) and `0.01 89.99`, both branches of the angle
     reduction, 0 and 90 degrees;
   - every LCD screen read back from the model's pixels (the start screen, each result, the search reaching the
     real placement, `pos 4`);
   - **the 19 lines to the ESP32 exactly as expected**: `HELLO RV32IMF throw`, `RES usb` / `RES web` with every
     digit, `ERR usb` / `ERR web` for the refused lines;
   - no received byte lost.

   ```bash
   python3 tools/throw_session.py boot/boot.hex <flash file>
   ```

1b. **The web page, end to end, with the ESP32-C3 program unchanged** (`tools/upy_check.py` + `tools/web_check.js`,
   **pass**): `esp32c3_micropython/main.py` runs on the PC's Python (stand-ins only for `machine.UART`, wired to the
   simulated board's UART1, `machine.Pin` and `network.WLAN`); its own web server serves the page; a real browser
   (Playwright, headless Chromium) uses it. 8 checks: the page shows the board as connected (HELLO); the form's
   throw 20 m/s at 45° returns R = 40.77 m, T = 2.88 s, H = 10.19 m, is listed as `web`, is drawn on the LCD and
   shown on the terminal as `[web] 20 45`; a throw typed on the terminal (10 m/s, 30°) is listed as `usb`; A = 95
   shows the board's error; V = `12x` is refused by the ESP32.

   ```bash
   python3 tools/upy_check.py boot/boot.hex <flash file> --port 8767 --test-port 8768 &
   node tools/web_check.js 8767 shot.png 8768
   ```

1c. **The same browser test with the Arduino sketch's page** (`tools/esp32_mock.py`, a stand-in for
   `esp32/throw_ap/throw_ap.ino` that serves the page read from the sketch): **pass**, the same 8 checks. The
   screenshot at the top comes from it.

   ```bash
   python3 tools/esp32_mock.py boot/boot.hex <flash file> --port 8765 --test &
   node tools/web_check.js 8765 shot.png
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

5. **The whole system as hardware, at full length** (`hwsim/`, **pass**): the Chisel Verilog of `MpySoC`, with the
   board's parameters, compiled to C++ by Yosys's CXXRTL backend, about 50,000 cycles per second, against an SDRAM
   model (the same rules as `SdramModel.scala`), the flash holding the real `icesugar_pro_micropython.bin`, a
   decoder on the terminal's TX pin and on UART1's TX pin, and **serial senders into both receive pins**. It runs
   everything the board runs: the boot ROM's full 64 KiB SDRAM test, the flash copy, MicroPython, `app.py`.
   **The throw version, in 70 million cycles (2.8 s of board time):** the banner and `HELLO RV32IMF throw` on the
   UART1 pin; then `20 45` sent into the UART1 receive pin (the "ESP32"): `[web] 20 45` and the results on the
   terminal, `RES web 20.00 45.00 40.77 2.88 10.19 3451` on the UART1 pin; then `10 30` typed into the terminal's
   receive pin: echoed, computed, `RES usb 10.00 30.00 8.83 1.02 1.27 3459`. A throw takes 3.45 ms, an LCD redraw
   82 ms. No trap, no SDRAM timing error. (Was also the test that found the cache bug of section 5.)

   ```bash
   make -C hwsim run          # or YOWASP=1 CXXRTL_INC=<yosys share>/include/backends/cxxrtl/runtime
   ```

6. **The hardware build:** synthesis, placement and routing complete; 26.17 MHz at 25 MHz; the bitstream carries
   the current boot ROM, the read-latency fix, the cache fix and UART1 with its receiver.

The tests of the previous MicroPython project (`SdramSpec`, the core tests with memory waits, the zero-wait
regression) were not rerun here: UART1 is the only hardware change, a separate I/O block on new registers (the
FreeRTOS throw-wifi project's transmitter and receive FIFO, tested there by `UartFifoSpec` and `Uart1SocSpec`).

**Not done:**
- **On the board so far:** the MicroPython SHT40 project and its LoRa and MQTT versions work. This throw version is
  not yet tried on the board; its UART1 and the ESP32 programs are the FreeRTOS throw-wifi project's. The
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
| `micropython/` | **the MicroPython port**: `mpconfigport.h`, `main.c`, `modboard.c` (the `board` module), `uart_core.c`, `app.py` (**the application**: the throw, the console, the LCD, the link with the ESP32), `link.ld`, `Makefile`, `include/`, `libextra.c`, `font8x16.h` |
| `src/test/scala/rv32i/SdramSpec.scala`, `SdramModel.scala` | the controller and caches against an SDRAM model that checks the datasheet timing |
| `src/test/scala/rv32i/MpySocSpec.scala` | the whole system cycle by cycle: boot ROM, flash, SDRAM, caches, a program run from the SDRAM |
| `src/test/scala/rv32i/CoreSim.scala` | the core tests' harness, with random memory waits (`MEM_WAITS=0.3`) |
| `tools/mpysim.py` | the instruction-level simulator of the system (UART1 in both directions) |
| `tools/mkimage.py` | the image header and the combined flash file |
| `esp32c3_micropython/main.py` | **the ESP32-C3 program** (MicroPython: access point, web page, link), the FreeRTOS throw-wifi project's, unchanged |
| `esp32/throw_ap/throw_ap.ino` | **the ESP32 DevKit program** (Arduino), the same, unchanged |
| `tools/throw_check.py` | the FreeRTOS project's model, session and checks, unchanged |
| `tools/throw_session.py` | plays that session against the MicroPython system (`tools/mpysim.py`) |
| `tools/upy_check.py`, `tools/esp32_mock.py`, `tools/web_check.js` | the ESP32-C3 program / the sketch's page against the simulated system, and the browser test |
| `hwsim/` | **the whole system as hardware** (CXXRTL): `hwsim.cc` (SDRAM and flash models, decoders and senders on both UARTs, trap report, signal trace), `Makefile`; the Verilog comes from `EmitSocSim` in `MpySoc.scala` |
| `fpga/` | `Makefile`, `icesugar_pro.lpf` (generated by `tools/headers.py`), **`icesugar_pro_micropython.bin`** (bitstream + MicroPython, for the flash), `build/` (`MpyTop.bit`, `MpyTop.v`, logs) |
| `program.hex`, `data.hex` | Stage 10 test program and data, for `MemorySpec` |
