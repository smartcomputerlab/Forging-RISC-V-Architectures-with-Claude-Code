# RV32IMF + FreeRTOS on the iCESugar-Pro with an ESP32 WiFi web page: the throw of an object

The RV32IMF throw project (`rv32imf-freertos-throw`: the 5-stage RV32IMF core with its FPU and timer interrupt,
FreeRTOS, the 0.96-inch LCD on P3) with an **ESP32** added on header **P2** through a second UART. The ESP32 is a
**WiFi access point** with a **web page**: from a phone or a PC you type the speed V and the angle A of a throw; the
FPGA computes the distance R, the flight time T and the highest point H on its FPU, shows them **on the LCD and on the
USB terminal**, and sends them back to the page. Throws typed on the USB terminal appear on the page too.

![The web page](doc/web_page.png)

```
 phone / PC  --WiFi-->  ESP32 (access point 192.168.4.1, web page)  --UART 115200-->  iCESugar-Pro (RV32IMF, FreeRTOS)
 browser     <--------  GET /throw?v=20&a=45, GET /results          <--------------  RES web 20.00 45.00 40.77 2.88 10.19 40
                                                                                       |-> LCD 0.96" (P3)  |-> USB terminal
```

## 1. Wiring

The ESP32 goes on the **left PMOD spot of P2** (the long header next to the HDMI socket), row A, with three wires.
The LCD stays on P3, placement 4.

| iCESugar-Pro P2 | FPGA ball | | ESP32 DevKit | |
|---|---|---|---|---|
| column 1, row A | F2 | FPGA TX → | **GPIO16** (RX2) | data to the ESP32 |
| column 2, row A | D1 | ← FPGA RX | **GPIO17** (TX2) | data from the ESP32 |
| column 5 | GND | — | **GND** | **always connect the grounds** |

```
iCESugar-Pro P2 (left, row A)         ESP32 DevKit
  col 1  F2  TX  ──────────────────►  GPIO16 (RX2)
  col 2  D1  RX  ◄──────────────────  GPIO17 (TX2)
  col 5  GND     ───────────────────  GND
```

- Both sides use **3.3 V logic**: no level shifter. A 330 Ω–1 kΩ resistor in series in each data wire is optional
  protection.
- **Power the ESP32 from its own USB cable** (WiFi current peaks of several hundred mA are too much for the board's
  3.3 V rail); only the grounds are joined.
- The ESP32's GPIO1/GPIO3 stay on its USB port (programming, debug messages); the FPGA link uses UART2.
- Which physical row of P2 is "row A": load `fpga/AllPinTest.bit`, press `0`, then `n` until the terminal says
  `F2 ... P2 column 1 from the left, row A`, and see which pin reads 3.3 V (`PINTEST.md`).

## 2. The ESP32 program (`esp32/throw_ap/throw_ap.ino`)

1. Install the **Arduino IDE** and, in Boards Manager, the **esp32** package by Espressif.
2. Open `esp32/throw_ap/throw_ap.ino`, choose the board **ESP32 Dev Module** and the ESP32's serial port, Upload.
3. Optionally change the network name and password at the top of the sketch (`AP_SSID`, `AP_PASS`, at least 8
   characters).
4. The ESP32's serial monitor (115200 baud) prints `Access point iCESugar-Throw, page at http://192.168.4.1` and
   every line exchanged with the FPGA.

What it does: `WiFi.softAP` (its own network, no router needed), a `WebServer` on port 80 with three addresses:

| Address | Answer |
|---|---|
| `/` | the page (HTML + JavaScript, built in: no internet needed) |
| `/throw?v=20&a=45` | sends `20 45` to the FPGA, waits up to 3 s for its `RES web ...` or `ERR web ...` line, answers in JSON |
| `/results` | the last 20 throws (from the page or the USB terminal), newest first, and whether the FPGA has been heard |

The page sends the form with `/throw`, shows R, T, H (or the error), and refreshes the table every 2 s from
`/results`.

## 2b. Or: an ESP32-C3 with MicroPython (`esp32c3_micropython/main.py`)

The same access point, page and link, written in MicroPython for an **ESP32-C3** DevKit, using the board's UART
example pins: `UART(1, tx=Pin(0), rx=Pin(1))`. The FPGA side does not change.

| iCESugar-Pro P2 | FPGA ball | | ESP32-C3 | |
|---|---|---|---|---|
| column 1, row A | F2 | FPGA TX → | **GPIO1** (UART1 RX) | data to the ESP32-C3 |
| column 2, row A | D1 | ← FPGA RX | **GPIO0** (UART1 TX) | data from the ESP32-C3 |
| column 5 | GND | — | **GND** | always connect the grounds |

```
iCESugar-Pro P2 (left, row A)         ESP32-C3
  col 1  F2  TX  ──────────────────►  GPIO1 (RX)
  col 2  D1  RX  ◄──────────────────  GPIO0 (TX)
  col 5  GND     ───────────────────  GND
```

- The speed is **115200 baud** (the FPGA's UART), not the 9600 of the board's UART example.
- In that example the comment says "TX on GPIO1, RX on GPIO0" but the code says `tx=Pin(0), rx=Pin(1)`; this
  program follows the code: GPIO0 sends, GPIO1 receives. If your board turns out to be wired the other way, swap
  `UART_TX_PIN` and `UART_RX_PIN` at the top of `main.py` (or swap the two wires).
- Power the ESP32-C3 from its own USB cable; join the grounds.

To install: flash MicroPython for the ESP32-C3 (micropython.org, "ESP32_GENERIC_C3"), then copy the program as
`main.py` and reset the board (or use Thonny: open the file, File > Save as > MicroPython device > `main.py`):

```bash
mpremote cp esp32c3_micropython/main.py :main.py
```

```bash
mpremote reset
```

The REPL (USB) prints `Access point iCESugar-Throw - page at http://192.168.4.1` and every line from the FPGA.
Then use it as in section 3.

How it works: `network.WLAN(network.AP_IF)` for the access point; a small web server on a socket, with
`select.poll` so that the same loop also reads the UART (`uart.any()`, `uart.read()`): lines from the FPGA (`RES`,
`ERR`, `HELLO`) are taken in at any time, so throws typed on the FPGA's terminal reach the page's table; `/throw`
sends `V A` and waits up to 3 s for the FPGA's answer; `/results` returns the last 20 throws in JSON. The page is the
same as the Arduino sketch's.

## 3. Using it

1. Load `fpga/IceSugarProTop.bit` on the iCESugar-Pro (the USB terminal at 115200 baud shows the banner; the FPGA
   sends `HELLO RV32IMF throw` to the ESP32).
2. With a phone or a PC, join the WiFi network **iCESugar-Throw** (password **throw1234**) and open
   **http://192.168.4.1**. The page says "FPGA: connected" once the ESP32 has heard the FPGA (after its HELLO or a
   first result; if the ESP32 starts after the FPGA, after the first throw).
3. Type V and A and press **Throw**. The result appears on the page, on the LCD, and on the USB terminal:

   ```
   > [web] 20 45
   V = 20.00 m/s, A = 45.00 deg
   distance  R = 40.77 m
   time      T = 2.88 s
   height    H = 10.19 m
   (computed in 0.040 ms)
   (LCD drawn in 56 ms)
   >
   ```

4. Throws typed on the USB terminal work as before, and appear in the page's table as `usb`.

## 4. The link between the FPGA and the ESP32

UART1 at 115200 baud 8N1, one ASCII line per message, LF at the end:

| Direction | Line | Meaning |
|---|---|---|
| ESP32 → FPGA | `20 45` | a throw from the web page (the same input as on the terminal) |
| FPGA → ESP32 | `HELLO RV32IMF throw` | the FPGA has started |
| FPGA → ESP32 | `RES web 20.00 45.00 40.77 2.88 10.19 40` | a result: source (`web` or `usb`), V, A, R, T, H, computing time in µs |
| FPGA → ESP32 | `ERR web A must be 0 to 90 degrees` | a refused throw (also `ERR usb ...` for A > 90 typed on the terminal) |

From the web, only throws are accepted (`ERR web only throws: V A` otherwise); the ESP32 also checks the numbers
before sending them (up to 4 digits and 2 decimals).

## 5. What changed in the FPGA

| Part | Change |
|---|---|
| UART receivers | both UARTs now have a **256-byte receive FIFO** (`UartRxFifo` in `Uart.scala`): bytes wait there while the firmware is busy (drawing the LCD takes 56 ms, enough for 640 bytes at 115200 baud). Same registers as before: status bit 1 = a byte is waiting, reading RX takes the oldest; new status bit 2 = a byte was lost (FIFO full). The USB terminal firmware works unchanged. |
| UART1 | a second UART for the ESP32 at **0x10000020** (TX), **0x10000024** (STATUS), **0x10000028** (RX); the I/O area grows from 32 to 64 bytes; pins `esp_tx` (F2) and `esp_rx` (D1) in `fpga/icesugar_pro.lpf` |
| Firmware | the console task also reads UART1 (no echo); each line from the ESP32 goes to the worker like a typed line, marked as coming from the web; the worker shows it as `[web] V A` on the terminal, computes it, draws the LCD and answers the ESP32 (`prvEspPuts`); every throw from the terminal is sent to the ESP32 too |

Last build (Yosys 0.71, nextpnr-ecp5 0.11.1, seed 3):

| Resource | Used | Of |
|---|---|---|
| Logic cells (nextpnr) | 15,157 (62 %) | 24,288 |
| Flip-flops | 4,008 (16 %) | 24,288 |
| DP16KD block RAM | 34: 32 for the 32 KiB RAM with the firmware, 2 for the two receive FIFOs | 56 |
| MULT18X18D | 4 | 28 |
| I/O pins | 24: clock, 3 LED, 2 UART, 2 UART1, the 16 pins of P3 | 197 |

Maximum frequency **26.21 MHz**, constraint 25 MHz: **PASS**, about the same margin as the throw project
(26.35 MHz). The critical path is inside the FPU. The placement depends on nextpnr's random seed: with the default
seed this design reached 25.37 MHz, with seeds 2, 3, 4 25.57, 26.21 and 25.76 MHz; the Makefile uses seed 3.

Memory: 30,248 bytes of the 32 KiB RAM (image 22,504: code 18,968, read-only data 3,480, data 56; `.bss` 6,720;
interrupt stack 1,024).

## 6. The throw computation, the core and FreeRTOS

Unchanged from `rv32imf-freertos-throw`:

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

## 7. Building it yourself

Tools: clang and ld.lld with the RISC-V target (or a GNU RISC-V toolchain, `make GCC=1`), Python 3, Java 11+ and sbt,
Yosys, nextpnr-ecp5 and ecppack (or `make YOWASP=1`). In the `fpga` folder:

```bash
make
```

builds the firmware (`firmware/freertos.hex`, and `freertos_nolcd.hex` for the system test), generates the Verilog
with the firmware in the RAM, and runs Yosys, nextpnr-ecp5 and ecppack.

The ESP32 sketch: section 2. To try the web page without any hardware, run the FPGA firmware in the simulator with a
Python stand-in for the ESP32, and open http://localhost:8080:

```bash
python3 tools/esp32_mock.py firmware/freertos.hex
```

## 8. How it was checked

1. **The receive FIFO** (`UartFifoSpec`, **pass**): 300 random bytes sent back to back on the line without reading:
   the first 256 are kept, in order, the overflow flag is set; once emptied, new bytes are received normally.

2. **UART1 in the whole system, cycle by cycle** (`Uart1SocSpec`, **pass**): a program on the core sends "HELLO\n"
   on UART1 as fast as the transmitter takes it; the test loops UART1's TX pin back to its RX pin, so the bytes pile
   up in the FIFO; the program then reads them through `UART1_STATUS` / `UART1_RX` and sends them on the USB UART,
   which the test decodes ("HELLO\n"), and UART1's final status is 1 (transmitter ready, nothing waiting, no
   overflow).

3. **The firmware at instruction level** (`tools/rvsim.py`, now with both UARTs and their FIFOs; the LCD model at
   placement 4): the 30-line session of the throw project plus 5 lines from the ESP32 (`@web` in
   `tools/throw_check.py`): two throws (`30 60`, `12.25,40`), A = 95, `help`, `7.5 abc`. **Pass**: every reply on
   the terminal in order (the web lines shown as `[web] ...`), 30 prompts, every LCD screen right, and **the 19 lines
   sent to the ESP32 exactly as expected**: HELLO, a `RES usb` or `RES web` line with every digit for each of the
   16 throws, `ERR usb` / `ERR web` for the refused ones.

4. **The web page, end to end** (`tools/web_check.js`, Playwright with headless Chromium): the page of the sketch,
   served by `tools/esp32_mock.py`, a Python stand-in for the ESP32 that follows the sketch's logic, talking to the
   real FPGA firmware in the simulator. **Pass**, 8 checks: the page shows the FPGA as connected; the form's throw
   20 m/s at 45° returns R = 40.77 m, T = 2.88 s, H = 10.19 m, appears in the table as `web`, is drawn on the LCD
   and shown on the USB terminal as `[web] 20 45`; a throw typed on the USB terminal (10 m/s, 30°) appears in the
   table as `usb`; A = 95 shows the FPGA's error; V = `12x` is refused by the ESP32. The screenshot above comes from
   this test (the µs column shows the simulator's time; on the board a throw takes about 40 µs).

   ```bash
   python3 tools/esp32_mock.py firmware/freertos.hex --port 8765 --test &
   node tools/web_check.js 8765
   ```

5. **The MicroPython program for the ESP32-C3** (`tools/upy_check.py`): `main.py` runs unchanged on the PC's
   Python, with stand-ins only for the board modules (`machine.UART` wired to the simulated FPGA's UART1,
   `machine.Pin`, `network.WLAN`); its own web server serves the page, and the same browser test
   (`tools/web_check.js`) drives it against the real FPGA firmware: **pass**, the same 8 checks (FPGA connected, the form's throw
   with R = 40.77 m, T = 2.88 s, H = 10.19 m, in the table as `web`, on the LCD and the terminal, a terminal throw in
   the table as `usb`, the FPGA's error for A = 95, V = `12x` refused before it reaches the FPGA).

   ```bash
   python3 tools/upy_check.py firmware/freertos.hex --port 8767 --test-port 8768 &
   node tools/web_check.js 8767 shot.png 8768
   ```

   This checks the program's logic, web server and protocol. MicroPython itself could not be run here; the program
   uses only MicroPython's standard modules (`machine`, `network`, `socket`, `select`, `json`, `time.ticks_ms`), and
   avoids what MicroPython lacks (f-strings are not used, no other library).

6. **The ESP32 sketch** was compiled with the host's C++ compiler (`-Wall -Wextra`, no warning) against stand-in
   declarations of the ESP32 Arduino functions it uses (`WiFi.softAP`, `WebServer`, `Serial2.begin(baud, config,
   rx, tx)`, `String`). That checks its C++, not the ESP32 library itself: the Arduino ESP32 toolchain could not be
   run here. Compile it in the Arduino IDE (section 2).

7. **Unchanged from the throw project** (and passing there): the RV32IMF core with the timer interrupt
   (`CoreIrqSpec`, the Stage 10 core tests), the LCD port, and the throw on the generated hardware cycle by cycle.

**Not done:** none of this has run on the board or on a real ESP32 yet.

## 9. Files

| Path | Contents |
|---|---|
| `esp32/throw_ap/throw_ap.ino` | **The ESP32 program** (Arduino): access point, web page, link to the FPGA |
| `esp32c3_micropython/main.py` | **The same for an ESP32-C3 in MicroPython** (UART1 on GPIO0 TX / GPIO1 RX) |
| `tools/upy_check.py` | Runs `main.py` on a PC against the simulated FPGA, for the browser test |
| `firmware/main.c` | The FreeRTOS application: the throw, the LCD, the USB terminal, **the ESP32 link** (`prvEspPuts`, the console's UART1 reading) |
| `src/main/scala/rv32i/Uart.scala` | The UARTs, with **`UartRxFifo`** |
| `src/main/scala/rv32i/IceSugarPro.scala` | The system with **UART1** and the top level with `esp_tx` / `esp_rx` |
| `src/test/scala/rv32i/UartFifoSpec.scala`, `Uart1SocSpec.scala` | Tests of the FIFO and of UART1 in the system |
| `tools/esp32_mock.py` | A stand-in for the ESP32 (Python): the page of the sketch, served against the FPGA firmware in the simulator |
| `tools/web_check.js` | Browser test of the page (Node.js + Playwright) |
| `tools/rvsim.py`, `tools/throw_check.py` | The simulator (now with both UARTs and their FIFOs) and the session, with web lines |
| `doc/web_page.png` | The page, from the browser test |
| | Everything else as in `rv32imf-freertos-throw` (core, FPU, LCD, pin test, FreeRTOS with the FP context) |
