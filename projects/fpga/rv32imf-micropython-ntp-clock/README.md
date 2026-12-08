# MicroPython on the RV32IMF core on the iCESugar-Pro: an NTP clock, the time from an ESP32-C3 over WiFi

The RV32IMF 5-stage pipelined core (Chisel, single-precision FPU) runs **MicroPython 1.24.1** on the iCESugar-Pro,
from the board's 32 MB SDRAM. An **ESP32-C3** joins the WiFi network of the phone's access point (**PhoneAP**,
password **smartcomputerlab**), asks an **NTP server** (pool.ntp.org) for the time, converts it to local time
(**CET/CEST**, with the EU summer-time rule) and sends it to the board on UART1 (P2), one line at the start of every
second. The board (`micropython/app.py`) shows it as a clock on the **PMOD-LCD 0.96"** (P3), and on its terminal once
a minute.

```
 pool.ntp.org <--WiFi "PhoneAP"--> ESP32-C3 (MicroPython: SNTP, CET/CEST) --UART1 115200--> iCESugar-Pro (RV32IMF, MicroPython)
                                    TIME 2026-12-05 09:31:07 5 CET +60 12                    -> LCD 0.96": the clock
```

![the LCD](doc/lcd_clock.png)

The hardware is the one of the MicroPython throw and loan projects (UART1 with a receiver: the MQTT project's UART1
only sends), and **its bitstream is used unchanged**. New: the board's MicroPython program and the ESP32-C3's.

## 1. Wiring

| From | To |
|---|---|
| **ESP32-C3 GPIO0** (its UART1 TX) | **P2 column 2, row A (D1)**: the FPGA's UART1 RX: **the time** |
| ESP32-C3 GPIO1 (its UART1 RX) | P2 column 1, row A (F2): the FPGA's UART1 TX (only the board's `HELLO CLOCK`; may stay unconnected) |
| **ESP32-C3 GND** | **P2 column 5 (GND)**: always connect the grounds |
| PMOD-LCD 0.96 | **P3**, right half, the module's signal row on row B (placement 4) |
| USB-C | the iCELink: power, programming, the terminal |

The same wires as the throw project (ESP32-C3 version). Both boards run at 3.3 V; the ESP32-C3 has its own USB power.
Note the direction: **GPIO0 → D1** carries the time (in the MQTT project only F2 → GPIO1 was used).

## 2. Programming

**The board:** `fpga/icesugar_pro_micropython.bin` (the throw project's bitstream, then this MicroPython image at
1 MiB):

```bash
icesprog fpga/icesugar_pro_micropython.bin
```

**The ESP32-C3** (MicroPython on it):

```bash
mpremote cp esp32c3_micropython/main.py :main.py
```

```bash
mpremote reset
```

Its REPL shows:

```
NTP clock: pool.ntp.org over WiFi PhoneAP, every 3600 s; local time CET/CEST; one TIME line a second to the FPGA
WiFi: connecting to PhoneAP (txpower 8.5 dBm) ...
WiFi: connected, address 192.168.43.20
NTP: 2026-12-05 09:31:07, the first answer
FPGA: HELLO CLOCK
NTP: 2026-12-05 10:31:07, corrected by -42 ms          (an hour later; an example value: the ESP32-C3's own drift)
```

Turn on the phone's access point first (with mobile data: the NTP server is on the internet).

## 3. What you see

**The LCD:** the time large (`09:31:07`), the date with the weekday (`Sat 2026-12-05`), the zone (`CET UTC+01:00`,
in summer `CEST UTC+02:00`), and a status line:

| Status | Meaning |
|---|---|
| `waiting for ESP32` (yellow) | nothing from the ESP32-C3 yet (wiring, or it does not run) |
| `waiting for NTP ...` (yellow) | the ESP32-C3 runs but has no time yet (no WiFi, no internet, no answer) |
| `NTP synced` / `NTP 12 min ago` (green) | the time, and how long ago the ESP32-C3 last asked the server (every hour) |
| `ESP32 silent 5 s` (red) | no line for more than 2.5 s: **the board counts by itself** from the last time it got (its own 1 MHz timer), and says for how long; the next line sets it right again |

**The terminal** (115200 baud), once a minute and on events:

```
NTP clock: the time from the ESP32-C3 (UART1, P2) on the LCD; Ctrl-C for the REPL
ESP32-C3: waiting for NTP (WiFi PhoneAP)
01:59:52 Sun 2026-03-29  CET (UTC+01:00)  NTP sync 0 min ago
03:00:00 Sun 2026-03-29  CEST (UTC+02:00)  NTP sync 0 min ago
```

(From the test, which put the clock just before the change to summer time: 01:59:59 CET is followed by 03:00:00
CEST.)

## 4. How it works

**The ESP32-C3** (`esp32c3_micropython/main.py`, nothing to install):

- **SNTP:** one UDP packet of 48 bytes to pool.ntp.org, port 123 (version 4, client mode); from the answer's transmit
  time (seconds since 1900 and a fraction) and half the round trip it gets the time in milliseconds since 1970 UTC.
  Again every hour (`RESYNC_S`); after a failed request, every 30 s (`RETRY_S`). Between two requests it counts with
  its own clock (`ticks_ms`), so the server is asked only once an hour.
- **Local time:** the standard offset (`TZ_OFFSET_MIN = 60`, "CET"), plus one hour from the last Sunday of March
  01:00 UTC to the last Sunday of October 01:00 UTC ("CEST", the EU rule since 1996). For another zone, change the
  settings at the top (`EU_DST = False` for a fixed offset). The calendar (day number → date, weekday) is in the file:
  MicroPython on the ESP32 has no time zones.
- **The line,** at the start of every second: `TIME 2026-12-05 09:31:07 5 CET +60 12`: the local date and time, the
  weekday (0 Monday .. 6 Sunday), the zone, its offset from UTC in minutes, the minutes since the last NTP answer.
  Before the first answer: `NOTIME waiting for NTP (WiFi PhoneAP)` every 2 s. After a correction backwards, no second
  is sent twice.

**The board** (`micropython/app.py`): reads UART1 byte by byte (`board.esp_read`), parses each line, and redraws
only what changed on the LCD (each second the eight digits of the time; the date, the zone, the status when they
change). The date and time come as numbers in the line, not as seconds since 1970: MicroPython's
integers on this core stop at 2^30, too small for a Unix time; `app.add_seconds` (the count while the ESP32-C3 is
silent) works on the calendar fields directly, with the leap years. **Ctrl-C** gives the MicroPython prompt:

```
>>> app.add_seconds((2028, 2, 28, 23, 59, 59, 0), 2)
(2028, 2, 29, 0, 0, 1, 1)
>>> app.parse('TIME 2026-12-05 09:31:07 5 CET +60 12')
('time', (2026, 12, 5, 9, 31, 7, 5), 'CET', 60, 12)
>>> app.run()          # the clock again
```

**Accuracy:** the ESP32-C3's time is within a few tens of ms of the server's (half the round trip is corrected, the
rest of the WiFi delay is not); the line leaves at the start of the second and takes about 3.5 ms at 115200 baud; the
board shows it as soon as it has read it. The display is right to well under a second.

## 5. The hardware (the same as the throw project's)

Nothing changed in the hardware for the clock: the sources (`src/`), the boot ROM and the pin file are the throw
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
The flash file (clock): bitstream 371,935 bytes, MicroPython image 185,924 bytes at 0x100000, 1,234,500 bytes in all.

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

1. **The whole clock, without hardware** (`tools/clock_check.py`, **pass**): the board (the boot ROM and the
   flash file) runs in the instruction-level simulator (`tools/mpysim.py`) with the LCD model; **the ESP32-C3 program
   runs unchanged on the PC**, with stand-ins only for `machine` (its UART1 wired to the simulated board's, both
   ways) and `network`; its clock is the simulated board's, so both sides keep the same time; its NTP requests go to
   a local stand-in for pool.ntp.org (UDP), which answers with **2026-03-29 00:59:52 UTC**, eight seconds before
   summer time begins. Checked:
   - the first NTP request dropped by the stand-in: the ESP32-C3 sends `NOTIME`, the board shows "waiting for NTP",
     the request is made again 2 s later (`RETRY_S`, 30 s on the board) and answered; every request is 48 bytes,
     version 4, client mode;
   - **the LCD** (read back from the model's pixels) shows only times, dates and zones the ESP32-C3 sent, second by
     second: `01:59:52` ... `01:59:59 | Sun 2026-03-29 | CET UTC+01:00`, then directly
     `03:00:00 | Sun 2026-03-29 | CEST UTC+02:00` (no 02:xx);
   - **the ESP32-C3 silent** (its UART output cut for 5 s): the board counts alone, one second at a time, with
     "ESP32 silent N s" in red and the terminal saying so; then the lines again: the right time, "NTP synced";
   - the board's `HELLO CLOCK` reached the ESP32-C3; at the prompt, `app.add_seconds` across 29 February 2028, the
     end of 2026 and 28 February 2100 (not a leap year), and `app.parse`.

   Found on the way: two faults of the test (a wait condition that looked at the wrong field of its records; LCD
   readings taken in the middle of a redraw: the screen is drawn character by character, so for a few ms it shows
   e.g. the new hour with the old minutes, `03:59:59`; a screen now counts only when the LCD got no byte since the
   previous reading), and **one improvement of the clock**: at the change to summer time the first version drew the
   new time, then the date, then the zone, so for about 70 ms (simulator time) the LCD read `03:00:00 ... CET`. It
   now draws only the parts that changed (each second: the eight digits of the time; the date, the zone and the
   status only when they change), which keeps every redraw short and the screen consistent.

   ```bash
   python3 tools/clock_check.py boot/boot.hex <flash file>
   ```

1b. **The ESP32-C3's calendar and time zone** (`tools/tz_check.py`, **pass**): `time_line` of the program against
   Python's `datetime` and the IANA time-zone database (Europe/Paris): 210,200 instants (200,000 at random from 1996
   to 2100, the second before and after every summer-time change from 2000 to 2100, 29 February, the ends of the
   years): all the same. (Before 1996 the EU's summer time ended in September: the program follows today's rule.)
   The check also found a mistake before it ran: the first formula for "the last Sunday of the month" moved some
   dates forward instead of back; it was corrected.

   ```bash
   python3 tools/tz_check.py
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

5. **The whole system as hardware** (`hwsim/`): run for the throw and loan projects, whose hardware this project
   uses unchanged (the CXXRTL model of the Chisel design receiving lines on UART1's RX pin and answering on its TX
   pin); not run again for the clock: only the MicroPython program differs.

6. **The hardware build:** the throw project's bitstream, unchanged (26.17 MHz at 25 MHz); the flash file is that
   bitstream with the loan's MicroPython image (checked: both parts byte for byte).

The tests of the previous MicroPython project (`SdramSpec`, the core tests with memory waits, the zero-wait
regression) were not rerun here: UART1 is the only hardware change, a separate I/O block on new registers (the
FreeRTOS throw-wifi project's transmitter and receive FIFO, tested there by `UartFifoSpec` and `Uart1SocSpec`).

**Not done:**
- **On the board so far:** the MicroPython projects with this bitstream (throw, loan) work, and the ESP32-C3 has
  joined PhoneAP in the MQTT and ThingSpeak projects. This clock's two programs are new and not yet tried on the
  hardware; NTP has been tested against a stand-in, not pool.ntp.org itself. The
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
| `micropython/` | **the MicroPython port**: `mpconfigport.h`, `main.c`, `modboard.c` (the `board` module), `uart_core.c`, `app.py` (**the application**: the clock on the LCD, the lines from the ESP32-C3, counting alone), `link.ld`, `Makefile`, `include/`, `libextra.c`, `font8x16.h` |
| `src/test/scala/rv32i/SdramSpec.scala`, `SdramModel.scala` | the controller and caches against an SDRAM model that checks the datasheet timing |
| `src/test/scala/rv32i/MpySocSpec.scala` | the whole system cycle by cycle: boot ROM, flash, SDRAM, caches, a program run from the SDRAM |
| `src/test/scala/rv32i/CoreSim.scala` | the core tests' harness, with random memory waits (`MEM_WAITS=0.3`) |
| `tools/mpysim.py` | the instruction-level simulator of the system (UART1 in both directions) |
| `tools/clock_check.py` | **the chain test**: the board in the simulator, the ESP32-C3 program, an NTP stand-in |
| `tools/tz_check.py` | the ESP32-C3's calendar and summer-time rule against Python's time-zone database |
| `tools/mkimage.py` | the image header and the combined flash file |
| `esp32c3_micropython/main.py` | **the ESP32-C3 program**: WiFi (PhoneAP), SNTP, CET/CEST, one TIME line a second to the board |
| `hwsim/` | **the whole system as hardware** (CXXRTL): `hwsim.cc` (SDRAM and flash models, decoders and senders on both UARTs, trap report, signal trace), `Makefile`; the Verilog comes from `EmitSocSim` in `MpySoc.scala` |
| `fpga/` | `Makefile`, `icesugar_pro.lpf` (generated by `tools/headers.py`), **`icesugar_pro_micropython.bin`** (bitstream + MicroPython, for the flash), `build/` (`MpyTop.bit`, `MpyTop.v`, logs) |
| `program.hex`, `data.hex` | Stage 10 test program and data, for `MemorySpec` |
