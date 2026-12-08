# MicroPython on the RV32IMF core on the iCESugar-Pro: the SHT40 station in Python

The RV32IMF 5-stage pipelined core (Chisel, single-precision FPU) runs **MicroPython 1.24.1** on the iCESugar-Pro.
MicroPython lives in the board's **32 MB SDRAM**. The application is a **Python script** (`micropython/app.py`): every
10 s it reads the **SHT40** (I2C, header P5) and shows the temperature and humidity on the **PMOD-LCD 0.96"** (P3)
and on the terminal. **Ctrl-C** gives you the MicroPython prompt (`>>>`), where you can type Python, call the
application's functions, or draw on the LCD.

```
 power-up / reset
   boot ROM (4 KiB, in the FPGA) --tests--> SDRAM 32 MiB          (prints the result on the terminal)
   boot ROM --reads--> SPI flash at 1 MiB: MicroPython image (182 KB, checksum) --copies--> SDRAM 0x80000000
   jumps to MicroPython (in the SDRAM, through 8 KiB instruction + 8 KiB data caches)
     -> app.py: SHT40 every 10 s -> LCD + terminal        Ctrl-C -> >>> REPL
```

**Why the SDRAM:** MicroPython with its compiler and REPL needs about 160 KB of code and constants plus a heap. I
measured it compiled for this core (clang `-Oz`): 112 KB of code + 13.5 KB of constants in the smallest
configuration, 155 KB + 27 KB in the one used here. The ECP5-25F has 112 KiB of block RAM in all, and the earlier
designs kept two copies of their memory. The SDRAM is on the iCESugar-Pro core module (next to the FPGA), as is the
SPI flash: **no extra hardware is needed**.

## 1. Wiring

Only what the earlier projects used:

| Module | Where |
|---|---|
| SHT40 | **P5 row A**: column 1 3V3, column 2 GND, column 3 SCL (D6), column 4 SDA (D7) |
| PMOD-LCD 0.96 | **P3**, right half, the module's signal row on row B (placement 4) |
| USB-C | the iCELink: power, programming, the terminal |

The SDRAM (IS42S16160B) and the SPI flash (W25Q256JV) are already wired on the core module.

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

The file is 1.2 MB instead of the usual 0.4 MB. If your iCELink refuses a file larger than the bitstream, tell me:
the image can also be written on its own at offset 0x100000 with a flash tool that supports offsets.

## 3. What you see

Terminal at **115200 baud** (`picocom -b 115200 /dev/ttyACM0`):

```
iCESugar-Pro RV32IMF boot ROM: SDRAM ok (32 MiB address lines, 64 KiB data); flash 182028 bytes, checksum ok; starting MicroPython

MicroPython 1.24.1 on the iCESugar-Pro (RV32IMF (Chisel, 5-stage pipeline, FPU)), heap 1024 KiB in the SDRAM
SHT40 every 10 s on the LCD and here; Ctrl-C for the REPL
#1  0:00:00  T = 23.45 C  RH = 41.27 %
#2  0:00:10  T = 23.45 C  RH = 41.27 %
```

![the LCD](doc/lcd_micropython.png)

The LED is blue while the boot ROM works, green while MicroPython runs a good reading, and red after a sensor
error. **Boot errors** (the boot ROM prints them, then the red LED blinks):

| Message | Meaning |
|---|---|
| `boot: address test at 0x8xxxxxxx` | an SDRAM address line does not work (two addresses hold the same word) |
| `boot: data test at ...` | an SDRAM data line or byte mask does not work |
| `boot: no MicroPython image in the flash at 0x00100000` | the flash has only a bitstream: program the combined `.bin` |
| `boot: image checksum ...` | the image in the flash is damaged: program it again |

## 4. The REPL

**Ctrl-C** stops the application (you see `KeyboardInterrupt`) and gives the prompt:

```
>>> app.read()
(29.99886, 59.99908)
>>> print(2 ** 20, 7 // 2, 10 / 4, '%.3f' % (1 / 3))
1048576 3 2.5 0.333
>>> import math; print('%.4f %.4f' % (math.sin(1.0), math.sqrt(2)))
0.8415 1.4142
>>> board.lcd_fill(0, 64, 160, 16, 0); board.lcd_text(0, 64, 'Hello RV32IMF', 1, 0xffff, 0)
104
>>> app.run(2)            # the station again, every 2 s (Ctrl-C stops it)
>>> help()                # the board's functions
```

(This output is from the simulator, with the sensor model set to 30.00 °C and 60.00 %. 29.99886 is the value of the
SHT40's 16-bit word nearest to 30 °C: the sensor resolves about 0.003 °C.)

- To end a block typed at the prompt (`def`, `for`, ...): **Backspace** (removes the automatic indent), then
  **Enter**.
- **Ctrl-D** at the prompt: soft reset, and the application starts again.
- Floats are single precision, on the core's FPU (about 7 significant digits). Integers go up to 2^30
  (no big integers).
- There is no file system: the application is built into the image (section 6).

**The `board` module** (`micropython/modboard.c`, in C because these parts need speed):

| Function | |
|---|---|
| `board.led(c)` | RGB LED, bits 2:0 = blue, green, red |
| `board.sleep_ms(n)`, `board.ticks_ms()` | time (from the CLINT's 1 MHz counter); `sleep_ms` notices Ctrl-C |
| `board.i2c_write(addr, data)` | START, address, bytes, STOP; `True` if all acknowledged (`b''`: is the device there?) |
| `board.i2c_read(addr, n)` | n bytes, or `None` if the address is not acknowledged |
| `board.lcd_init(place=3, turn=0)` | start the LCD (placement 4) |
| `board.lcd_fill(x, y, w, h, colour)` | a rectangle, RGB565 |
| `board.lcd_text(x, y, text, scale=1, fg=0xffff, bg=0)` | 8 x 16 font, scale 1 to 4; `'\x7f'` is the degree sign |

The I2C is the slow, tolerant version of the SHT40 projects (about 23 kHz, 2 µs hold, 4 mA pins). **The SHT40 logic
itself is in Python** (`app.py`): the address search (0x44 to 0x46), the 0xFD measurement, the CRC-8 check, the
formulas, the screen layout, the 10 s loop.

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

Memory map: 0x00000000 boot ROM, 0x02000000 CLINT, 0x10000000 I/O (LED, UART, LCD, I2C, flash), 0x80000000 SDRAM.
MicroPython: code and data from 0x80000000, then 1 MiB heap and 64 KiB stack (`micropython/link.ld`).

**Last build** (Yosys, nextpnr-ecp5 `--seed 2`, ecppack):

| Resource | Used | Of |
|---|---|---|
| LUT4 | 15,431 (63 %) | 24,288 |
| Flip-flops | 4,276 (17 %) | 24,288 |
| DP16KD block RAM | 13 (both caches, the boot ROM twice) | 56 |
| MULT18X18D | 4 | 28 |
| I/O pins | 66 (39 for the SDRAM, 3 for the flash) | 197 |

Maximum frequency **27.29 MHz**, constraint 25 MHz: **pass** (9 %). Seeds 2, 3, 7 gave 27.29, 26.72, 25.89 MHz;
seed 5 failed (24.77 MHz): the margin depends on the placement, so try another seed if a change makes it fail.
The flash file: bitstream 373,152 bytes, MicroPython image 182,044 bytes at 0x100000, 1,230,620 bytes in all.

**Fixed after the first try on the board:** the first bitstream stopped at the boot ROM with
`boot: address test at 0x80000000: 0x0001a5a5, expected 0xa5a50000`: every SDRAM read came one halfword late (the
low half read was the high half written, the high half was the next halfword). The controller waited 4 cycles for
read data instead of 3: I had taken CAS latency 2 to mean data after the *second* clock edge following the READ,
while the SDRAM drives it after the *first* and it is sampled at the second. My SDRAM model had the same mistake,
so the simulation could not see it. Both are fixed (`ReadLatency` = 3). With the old controller, the corrected
model now fails exactly as the board did (low half read = high half expected), and the fixed controller passes.

**Fixed after the second try on the board:** the boot ROM then passed its tests and started MicroPython, but the
boot message came again and again, with nothing from MicroPython. The new hardware simulation (`hwsim/`, section 8)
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

1. **MicroPython on the whole system, instruction by instruction** (`tools/mpy_check.py`, **pass**).
   `tools/mpysim.py` simulates the RV32IMF instruction by instruction with the system's memory map:
   - the boot ROM (`boot.hex`);
   - 32 MiB of SDRAM;
   - a model of the SPI flash holding the combined file;
   - the UART with its FIFO;
   - the LCD and SHT40 models of the earlier projects.

   It starts at the boot ROM, exactly like the board:
   - **boot:** the SDRAM test, 182,028 bytes read from the flash, checksum ok, MicroPython's banner (1 MiB heap),
     the application starting by itself;
   - **readings every 10 s:** the terminal values match the SHT40 formulas, and the LCD (read back from the model's
     pixels) shows the same digits; a negative temperature; humidity above 100 % shown as 100.00;
   - **the sensor unplugged:** an error on the terminal, `--.--` and a red "no sensor" on the LCD, red LED; plugged
     in again: back;
   - **Ctrl-C:** `KeyboardInterrupt`, then the `>>>` prompt;
   - **the REPL:** `app.read()`, integer and float arithmetic, `math`, a list comprehension, `help()`, drawing on
     the LCD with `board.lcd_text`, `gc.mem_free()`, a recursive function typed at the prompt (`f(12)` =
     479001600);
   - **Ctrl-D:** soft reset, and the application starts again with the new values;
   - **boot errors:** a flash with no image, an image with one flipped bit (checksum), and an SDRAM with an address
     line stuck at 0. Each is reported by the boot ROM, the red LED blinks, and MicroPython does not start;
   - no byte typed on the terminal was lost; about 247 million instructions, 49 s of board time.

   **This test found a real bug in the boot ROM.** Its SDRAM address test wrote `0xa5a50000 | k` at word `k`. For
   some powers of two that bit was already set in 0xa5a5…, so the value equalled word 0's, and the test could not
   see a broken address line there (it reported "SDRAM ok" with address bit 20 stuck). Now `0xa5a50000 ^ k`. A
   stuck-at-0 fault on each of the 23 address bits (byte address bits 2 to 24) was then tried one by one: every
   one is reported.

   ```bash
   python3 tools/mpy_check.py boot/boot.hex <flash file>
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
   model (the same rules as `SdramModel.scala`), the flash holding the real `icesugar_pro_micropython.bin`, and a
   UART decoder. It runs everything the board runs: the boot ROM's full 64 KiB SDRAM test, the flash copy of
   182 KB, MicroPython. **This is the test that found the cache bug of section 5**, which the board showed and the
   other simulations could not reach (the instruction-level one has no cache; `MpySocSpec`'s program is too short).
   With the fix: the boot messages, the MicroPython banner, the application starting and its first reading (an
   error: the harness has no SHT40 model), then 90 million cycles (3.6 s of board time) without a trap and without
   an SDRAM timing error.

   ```bash
   make -C hwsim run          # or YOWASP=1 CXXRTL_INC=<yosys share>/include/backends/cxxrtl/runtime
   ```

6. **The hardware build:** synthesis, placement and routing complete; 27.29 MHz at 25 MHz; the bitstream carries the
   current boot ROM, the read-latency fix and the cache fix.

**Not done:**
- **On the board so far:** the boot ROM's SDRAM tests and the flash copy work (after the read-latency fix);
  MicroPython with the cache fix is not yet confirmed on the board. The parts a simulation cannot fully vouch for:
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
| `micropython/` | **the MicroPython port**: `mpconfigport.h`, `main.c`, `modboard.c` (the `board` module), `uart_core.c`, `app.py` (**the application**), `link.ld`, `Makefile`, `include/`, `libextra.c`, `font8x16.h` |
| `src/test/scala/rv32i/SdramSpec.scala`, `SdramModel.scala` | the controller and caches against an SDRAM model that checks the datasheet timing |
| `src/test/scala/rv32i/MpySocSpec.scala` | the whole system cycle by cycle: boot ROM, flash, SDRAM, caches, a program run from the SDRAM |
| `src/test/scala/rv32i/CoreSim.scala` | the core tests' harness, with random memory waits (`MEM_WAITS=0.3`) |
| `tools/mpysim.py`, `tools/mpy_check.py` | the instruction-level simulator of the system, and **the MicroPython test** |
| `tools/mkimage.py` | the image header and the combined flash file |
| `hwsim/` | **the whole system as hardware** (CXXRTL): `hwsim.cc` (SDRAM, flash and UART models, trap report, signal trace), `Makefile`; the Verilog comes from `EmitSocSim` in `MpySoc.scala` |
| `fpga/` | `Makefile`, `icesugar_pro.lpf` (generated by `tools/headers.py`), **`icesugar_pro_micropython.bin`** (bitstream + MicroPython, for the flash), `build/` (`MpyTop.bit`, `MpyTop.v`, logs) |
| `program.hex`, `data.hex` | Stage 10 test program and data, for `MemorySpec` |
