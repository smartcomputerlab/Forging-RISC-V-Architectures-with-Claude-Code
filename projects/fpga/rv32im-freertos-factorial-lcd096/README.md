# FreeRTOS on the RV32IM core on the iCESugar-Pro: n! on the PMOD-LCD 0.96 inch

The RV32IM 5-stage pipelined core (written in Chisel, with the machine timer interrupt, no A extension) on the
**iCESugar-Pro v1.3** board (Lattice ECP5 LFE5U-25F), running **FreeRTOS V11.1.0**. You type **n** on a terminal;
the firmware computes **n!** exactly (all its digits, up to 999! with 2,565 digits), prints it on the terminal and
shows it on the **PMOD-LCD 0.96 inch v1.0** (Muse Lab: 0.96-inch IPS TFT, 160 × 80, ST7735S controller, SPI)
plugged into header **P3**.

This is the factorial project of `rv32im-freertos-factorial-lcd` (made for the 2.8-inch PMOD-TFTLCD), adapted to
this smaller display:

| Part | What changed | Where |
|---|---|---|
| Hardware | the same SPI transmitter (6.25 MHz); the module's **RESET** line added; the signals driven on the 16 pins of P3 | `src/main/scala/rv32i/Lcd.scala`, `IceSugarPro.scala`, `fpga/icesugar_pro.lpf` |
| Firmware | the ST7735S set-up of Muse Lab's own demo for this panel; 160 × 80 screens; the display started at placement 4, where the module was found on the board, and a `search` command | `firmware/main.c` |
| Checks | an ST7735S model (panel offsets, hardware reset); Chisel tests of the pins and RESET; the start-up on the whole system | `tools/lcdmodel.py`, `tools/fact_check.py`, `tools/rvsim.py`, `LcdSpec`, `FpgaFreeRtosSpec` |

The core, the RAM, the CLINT, the UART, the LED and the factorial are unchanged. Two ready-made bitstreams are
included: `fpga/IceSugarProTop.bit` (the application) and `fpga/AllPinTest.bit` (the header pin test, `PINTEST.md`).

![100! on the LCD](doc/lcd_100.png)

## 1. Quick start

1. Plug the **PMOD-LCD 0.96** into header **P3** (the long header at the top left, next to the HDMI socket), into its
   left or right half, with the module's GND and 3V3 pins on P3's GND and 3V3 pins.
2. Connect the board with a USB-C cable: it appears as a USB drive called **iCELink** and as a serial port
   (`/dev/ttyACM0` on Linux).
3. Open a terminal **at 115200 baud** (without `-b 115200`, picocom uses 9600 baud and you see unreadable characters):

   ```bash
   picocom -b 115200 /dev/ttyACM0
   ```

4. Copy `fpga/IceSugarProTop.bit` onto the iCELink drive, or run:

   ```bash
   icesprog fpga/IceSugarProTop.bit
   ```

5. The RGB LED is blue for about 0.3 s while the display starts, then green; the LCD shows "LCD ready." and the
   terminal the prompt. The firmware starts the display at **placement 4** (P3 right half, the module's signal row on
   row B): that is where the module was found on the board. If the module is plugged in another way, type `search`
   (section 3).

   ![The start screen](doc/lcd_ready.png)

6. Type a number and Enter:

   ```
   > 100
   100! = 93326215443944152681699238856266700490715968264381621468592963895217599993229915608941463976156518286253697920827223758251185210916864000000000000000000000000
   (158 digits, computed in 0.938 ms)
   (LCD drawn in 66.208 ms)
   >
   ```

   (Times from the instruction-level simulator, which counts the LCD port's real speed; the board will be close.)

The RGB LED is blue while the firmware works or starts the display. If all three colours **blink fast together**,
the firmware has stopped on a fault (see `prvFault` in `firmware/main.c`).

## 2. Commands

| You type | Effect |
|---|---|
| `20` (any n from 0 to 999; `20!` works too) | computes n!, prints it with its number of digits and the times, and shows it on the LCD |
| `search` | searches for the display, if the module was moved: each placement in turn shows "This is placement k" for 3 s |
| `pos 4` | uses LCD placement 4 (1 to 4): the default, or the number the LCD showed while searching; the search stops |
| `pos` | shows the placement in use (or where the search is) |
| `turn` | turns the LCD picture by 180° |
| `help` or `?` | the list of commands |

Backspace or Delete removes the last character, Ctrl-U the whole line. A number typed while the firmware is still
searching is computed and printed, but not shown on the LCD (no placement chosen yet). The search pauses while you
type a line, so no key is lost to it.

**What the LCD shows** (8 × 16 font: 20 columns, 5 lines): a title bar with `n! =`, the digits in lines 2 to 4, and
a status line with the number of digits and the computing time. The digits use the largest text size at which they
all fit:

| Digits | Text size | n | Example |
|---|---|---|---|
| up to 6 | 3× (24 × 48 pixels), 6 per line, 1 line | 0 to 9 | ![5!](doc/lcd_5.png) |
| 7 to 10 | 2× (16 × 32), 10 per line, 1 line | 10 to 13 | ![12!](doc/lcd_12.png) |
| 11 to 60 | 1× (8 × 16), 20 per line, 3 lines | 14 to 47 | ![20!](doc/lcd_20.png) |
| more than 60 | 1×, the first 40 digits, then "+N more: terminal" | 48 to 999 | ![999!](doc/lcd_999.png) |

The terminal always gets every digit.

## 3. The module and where it goes

Muse Lab's schematic of the PMOD-LCD 0.96 inch v1.0 (`pmod-lcd-0.96-v1.0.pdf` in the `wuxx/icesugar` repository):

| J2 pin | Signal | | J2 pin | Signal |
|---|---|---|---|---|
| 12 | CS | | 1 | — |
| 11 | MOSI ("SDA") | | 2 | — |
| 10 | DC (data / command) | | 3 | — |
| 9 | SCK | | 4 | RESET |
| 8 | GND | | 5 | GND |
| 7 | 3V3 | | 6 | 3V3 |

Pins 12 … 7 face pins 1 … 6, so RESET faces SCK. The backlight is wired to 3V3 (always on). The bus is **SPI**, not
I2C: "SDA" and "SCL" are only this panel's names for the data and clock lines of its serial interface.

**Where it goes.** P3 has two PMOD-shaped spots, each with four signal positions next to a GND + 3V3 pair, on both
rows (from Muse Lab's pin map of the board; row A is the row the map lists first):

| P3 half | Row A (q1 … q4, q4 next to GND) | Row B |
|---|---|---|
| left (columns 1–4) | P7, R6, T4, T3 | T6, R5, R4, R3 |
| right (columns 10–13) | P1, N1, M1, K1 | N3, M2, L2, G2 |

Which half the module sits in, and whether its signal row lands on row A or row B, depends on how it is plugged: four
placements.

| Placement | P3 half, signal row | CS | MOSI | DC | SCK | RESET |
|---|---|---|---|---|---|---|
| 1 | left, row A | P7 | R6 | T4 | T3 | R3 |
| 2 | left, row B | T6 | R5 | R4 | R3 | T3 |
| 3 | right, row A | P1 | N1 | M1 | K1 | G2 |
| 4 | right, row B | N3 | M2 | L2 | G2 | K1 |

In one half, the two orientations share their outer pins: placement 1's SCK (T3) is placement 2's RESET, and the other
way round. So they cannot be served at the same time, as the 2.8-inch project did with its 17 placements: drawing on
one would keep resetting the other. The first version of the firmware therefore **searched**, one placement at a
time: hardware reset, sleep out, set-up, then the screen "This is placement k", for 3 s each. On the board, the
module answered at **placement 4** (P3 right, signal row on row B), so the firmware now starts there
(`DEFAULT_PLACE` in `main.c`); the search is still there as the `search` command, and `pos k` fixes a placement.

While a placement is selected, `LcdPins` drives its CS, MOSI, DC and SCK, its RESET (high, or low while the firmware
asks for a reset), holds its twin's CS high, and holds the other half of P3 inactive: CS and RESET high on both rows.

## 4. The system

| Block | Details |
|---|---|
| Clock | 25 MHz oscillator (P6), used directly: **25 MHz** system clock |
| Core | RV32IM 5-stage pipeline + the machine timer interrupt (no A extension); reset pc 0x80000000 |
| RAM | **32 KiB at 0x80000000**: instructions and data, block RAM, loaded with the firmware by the bitstream |
| CLINT | mtimecmp at 0x02004000, mtime at 0x0200BFF8; mtime counts at **1 MHz** |
| LED | 0x10000000: bits 2:0 = {blue, green, red} (B11 red, A11 green, A12 blue) |
| UART | 115200 baud 8N1 on the iCELink serial port (B9 TX, A9 RX) |
| **LCD** | SPI transmitter, SCK = 25 MHz / 4 = **6.25 MHz** (the ST7735S allows up to 15 MHz for writes), RESET line, the 16 pins of P3 |

| Register | Address | Access | Meaning |
|---|---|---|---|
| `UART_TX` | 0x10000004 | W | byte to send (only when status bit 0 is 1) |
| `UART_STATUS` | 0x10000008 | R | bit 0: transmitter ready; bit 1: a received byte is waiting |
| `UART_RX` | 0x1000000C | R | the received byte; reading it clears status bit 1 |
| **`LCD_TX`** | 0x10000010 | W | bit 8: DC (0 = command, 1 = data); bits 7:0: the byte. Only when `LCD_STATUS` bit 0 is 1 |
| **`LCD_CTRL`** | 0x10000014 | R/W | bit 0: CS active; bit 1: RESET active (pin low); bits 3:2: placement − 1 (0 to 3) |
| **`LCD_STATUS`** | 0x10000018 | R | bit 0: `LCD_TX` can take a byte; bit 1: idle (every byte sent) |

The SPI transmitter (`SpiTx`) is the one of the 2.8-inch project: MSB first, SPI mode 0, DC held for the whole byte,
a holding register so that the bytes follow without gaps, 32 clock cycles per byte. A full 160 × 80 screen is 25,600
bytes: 33 ms.

Memory use: the image is 19,792 bytes (16,640 code, 3,140 read-only data with the 1,520-byte font, 12 data), `.bss`
8,872 bytes (the 5 KiB FreeRTOS heap, the 2,572-byte number buffer, line and echo buffers), the interrupt stack
1 KiB: 29,688 bytes of the 32,768.

Last build (Yosys 0.71, nextpnr-ecp5 0.11.1):

| Resource | Used | Of |
|---|---|---|
| Logic cells (nextpnr) | 8,584 (35 %) | 24,288 |
| Flip-flops | 2,161 (8 %) | 24,288 |
| DP16KD block RAM | 32 (all carry the firmware image) | 56 |
| MULT18X18D | 4 | 28 |
| I/O pins | 22: clock, 3 LED, 2 UART, the 16 pins of P3 | 197 |

Maximum frequency **45.88 MHz**, constraint 25 MHz: **PASS**.

## 5. The firmware (`firmware/main.c`)

Two FreeRTOS tasks, as in the earlier projects:

- **console** (priority 1) owns the UART: it polls it, echoes and edits the line, passes finished lines to the worker
  (by index, through a queue), sends the worker's text (by pointer), and tells the worker how long the line being
  typed is.
- **worker** (priority 2) owns the LCD. At start-up it starts the display at placement 4 and draws the start screen.
  While searching (`search`), it starts the display at the next placement and draws the search screen, then waits
  up to 3 s for a line; it does not move on while a line is being typed. Otherwise it waits for lines. For n it computes n!, hands the text to the console piece by piece, and draws the result.

**Starting the display** (`prvLcdStart`), as in Muse Lab's demo `lcd_init.c`: RESET low for 20 ms, then high,
120 ms; sleep out (0x11), 120 ms; frame rates (0xB1–0xB3), inversion control (0xB4), power (0xC0–0xC4), VCOM (0xC5),
gamma (0xE0, 0xE1), 0xFC, 16-bit pixels (0x3A = 0x05), orientation (0x36 = 0x78; `turn`: 0xA8), display inversion on
(0x21, the panel is IPS), display on (0x29). Windows are offset by +1 column and +26 rows: the panel shows 160 × 80 of
the controller's 162 × 132 memory.

**The factorial** is unchanged: base 10,000, one MUL per word and step, the decimal text made in the same memory.

## 6. Building it yourself

Tools: clang and ld.lld with the RISC-V target (or a GNU RISC-V toolchain, `make GCC=1`) and Python 3 for the
firmware; Java 11+ and sbt for Chisel; Yosys, nextpnr-ecp5 and ecppack (or `make YOWASP=1`).

```bash
make
```

in the `fpga` folder builds the firmware, generates the Verilog with the firmware in the RAM
(`sbt "runMain rv32i.EmitFpga"`) and runs Yosys, nextpnr-ecp5 and ecppack. The pin tables (`Headers.scala`, the
`.lpf` files, `firmware/placements.h`) are generated from `tools/headers.py`:

```bash
python3 tools/headers.py
```

## 7. How it was checked

1. **The LCD port, in Chisel** (`LcdSpec`, 3 tests, **pass**):
   - `SpiTx`: 60 random bytes with random DC decoded by an SPI receiver written in the test: every byte right, MSB
     first, SPI mode 0, SCK never faster than 4 cycles per bit, back to back at 32.99 cycles per byte.
   - `LcdPins`, every combination of placement, CS, RESET, SCK, MOSI and DC: the selected placement carries CS, SCK,
     MOSI, DC and RESET; its twin's CS stays high; the other half of P3 has CS and RESET high on both rows.
   - The whole system with a program on the core: for each placement in turn it selects it and sends 4 bytes; four
     receivers on the 16 pins: each gets exactly its own 4 bytes.

2. **The firmware at instruction level** (`tools/rvsim.py` with the ST7735S model `tools/lcdmodel.py`, which also
   resets the module when bytes go to its twin placement, as the real pins would): a 21-line session
   (`tools/fact_check.py`) typed one character every 20 ms, with the module at placement 4:
   - the start-up: the controller set up (hardware reset, sleep out, 16-bit pixels, landscape, inversion on, display
     on) and the start screen read back from the pixels ("This is placement 4", "LCD ready.");
   - n = 7, 5, 12, 20, 0, `1!`, 44, 100, 999, 2 (every digit on the terminal compared with Python's
     `math.factorial`; on the LCD, the title, every digit shown at the expected size, the "+N more" note and the
     status line read back from the pixels); 1000 and `12x` (errors); an empty line; `help`; `pos`; `pos 4`;
     `pos 9`; `turn` (MADCTL 0xA8, the screen drawn again);
   - `search`, then `3` while searching (printed, "not on the LCD yet"), the search reaching placement 4 again (the
     screen "This is placement 4", "Type: pos 4"), and `pos 4`.

   **Pass**: every reply in order, 22 prompts, no lost byte, every screen right. (The first version, which searched
   from the start, also passed with the module at placement 2.)

   ```bash
   python3 tools/rvsim.py firmware/freertos.hex --place 4 --png /tmp
   ```

3. **The whole system, cycle by cycle** (`FpgaFreeRtosSpec`): the generated hardware runs the real firmware image in
   the Chisel simulator, and the test plays the LCD at the four placements by decoding the 16 pins of P3. It checks
   the banner; at placement 4, the hardware reset (RESET low for at least 20 ms, then high), sleep out 120 ms later,
   the whole set-up sequence of Muse Lab's demo (written in the test, byte by byte with DC) 120 ms after that, the
   orientation, inversion on, display on, and the start of the first screen with the panel's offsets; nothing at
   placements 1 to 3. About 80 minutes; **it was still running when this archive was made** (its result is not in
   this README).

   ```bash
   sbt "testOnly rv32i.FpgaFreeRtosSpec"
   ```

4. **The full header test** (`PinTestSpec`, unchanged from the 2.8-inch project: **pass** there), and the **core**
   (40 tests, unchanged).

5. **The hardware build:** synthesis, placement and routing complete with no warning, timing passes at 25 MHz, all
   32 block RAMs carry the firmware image, and ecppack produces the bitstream.

**On the board:** the first version (searching from the start) was run on the iCESugar-Pro with the module on P3:
the terminal worked, and `pos 4` gave the "LCD ready." screen, so the display, its set-up and the pins of
placement 4 work. This version starts at placement 4 directly; it has been checked in simulation and built, not yet
run on the board. If the module is moved and nothing shows, type `search`; if no placement shows anything, load
`fpga/AllPinTest.bit` and follow `PINTEST.md`.

## 8. Files

| Path | Contents |
|---|---|
| `firmware/main.c` | **The application**: the `console` and `worker` tasks, the search, the factorial, the ST7735S driver, the screens, the commands |
| `firmware/placements.h`, `font8x16.h` | The four placement names (generated by `tools/headers.py`); the 8 × 16 font (GNU Unifont, `tools/mkfont.py`) |
| `firmware/` | Also `FreeRTOSConfig.h` (5 KiB heap), `start.S`, `link.ld`, `lib.c` + `include/`, `Makefile`, `tohex.py`, `FreeRTOS-Kernel/` (V11.1.0, MIT licence), and the built `freertos.elf` / `.hex` / `.lst` |
| `src/main/scala/rv32i/Lcd.scala` | **The LCD port**: `SpiTx` (SPI transmitter) and `LcdPins` (the four placements on P3, with RESET) |
| `src/main/scala/rv32i/IceSugarPro.scala` | The system (`IceSugarSoC`), the top level with the P3 pins (`IceSugarProTop`), `EmitFpga` |
| `src/main/scala/rv32i/Headers.scala`, `tools/headers.py` | The header pin tables (generated; also `fpga/*.lpf` and `firmware/placements.h`) |
| `src/main/scala/rv32i/PinTest.scala` | The full header test (`AllPinTestTop`, `EmitPinTest`) |
| `src/test/scala/rv32i/` | `LcdSpec`, `FpgaFreeRtosSpec`, `PinTestSpec`, and the core tests |
| `tools/rvsim.py`, `tools/lcdmodel.py`, `tools/fact_check.py` | Instruction-level simulator of the system; the ST7735S model; the test session and checks |
| `fpga/` | `Makefile`, `icesugar_pro.lpf`, `allpintest.lpf`, `IceSugarProTop.bit`, `AllPinTest.bit`, `build/` |
| `PINTEST.md` | How to use `AllPinTest.bit` |
| `doc/` | LCD pictures from the model: the start screen ("LCD ready"), the search screen, 5!, 12!, 20!, 100!, 999! |
| `CORE.md`, `DESIGN_NOTES.md` | The core |
