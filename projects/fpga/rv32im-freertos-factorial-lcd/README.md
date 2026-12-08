# FreeRTOS on the RV32IM core on the iCESugar-Pro: n! on the PMOD-TFTLCD

The RV32IM 5-stage pipelined core (written in Chisel, with the machine timer interrupt, no A extension) on the
**iCESugar-Pro v1.3** board (Lattice ECP5 LFE5U-25F), running **FreeRTOS V11.1.0**. You type **n** on a terminal; the
firmware computes **n!** exactly (all its digits, up to 999! with 2,565 digits) and shows it on the
**PMOD-TFTLCD v1.1** (Muse Lab: 2.8-inch TFT, 320 × 240, SPI) and on the terminal.

What is new compared with the terminal LED example (`rv32im-freertos-uart-led`), on which it is built:

| Part | What | Where |
|---|---|---|
| Hardware | an **SPI transmitter** for the LCD (6.25 MHz, one byte every 32 clock cycles, a holding register so the bytes follow without gaps), three I/O registers, the LCD signals at all 17 possible placements on headers P2 to P6 (53 pins) | `src/main/scala/rv32i/Lcd.scala`, `IceSugarPro.scala`, `fpga/icesugar_pro.lpf` |
| Firmware | the factorial (exact, base 10,000), an LCD driver (ILI9341 set-up, windows, an 8 × 16 font at 1×, 2× and 3×), the screens, the commands | `firmware/main.c`, `firmware/font8x16.h` |
| Checks | an LCD controller model that rebuilds the picture and reads the text back from the pixels; Chisel tests of the SPI port; the start-up on the whole system cycle by cycle | `tools/lcdmodel.py`, `tools/fact_check.py`, `tools/rvsim.py`, `LcdSpec`, `FpgaFreeRtosSpec` |

The core, the RAM, the CLINT, the UART and the LED are unchanged. A ready-made bitstream is included:
`fpga/IceSugarProTop.bit`.

![The LCD after "100"](doc/lcd_100.png)

## 1. Quick start

1. Plug the **PMOD-TFTLCD** into any PMOD-shaped spot of headers **P2, P3, P4, P5 or P6**, with its GND and 3V3 pins on
   the header's GND and 3V3 pins (section 3). P2, the header next to the HDMI socket, is a good choice. The touch
   header (J3) is not used.
2. Connect the board with a USB-C cable. The on-board iCELink appears as a USB drive called **iCELink** and as a
   serial port (`/dev/ttyACM0` on Linux).
3. Open a terminal **at 115200 baud** before programming:

   ```bash
   picocom -b 115200 /dev/ttyACM0
   ```

   Do not forget `-b 115200`: without it picocom uses 9600 baud and you see only a few unreadable characters.
4. Copy `fpga/IceSugarProTop.bit` onto the iCELink drive, or run:

   ```bash
   icesprog fpga/IceSugarProTop.bit
   ```

The terminal shows the banner; the RGB LED is blue while the LCD starts (about 5 s: the start-up and the welcome
screen go to all 17 placements), then green, and the prompt `> `
appears. The LCD shows the welcome screen, with the number of the placement that reached it; type `pos` and that
number (for example `pos 3`) so that every later screen is drawn only there:

![The welcome screen](doc/lcd_welcome.png)

Type a number and Enter:

```
> 20
20! = 2432902008176640000
(19 digits, computed in 0.045 ms)
(LCD drawn in 1126.074 ms)
>
```

(The times above are those of the instruction-level simulator, which counts the LCD port's real speed; the board
will be close.)

The RGB LED is blue while the firmware works and green when it is done. If all three colours **blink fast
together**, the firmware has stopped on a fault (see `prvFault` in `firmware/main.c`).

## 2. Commands

| You type | Effect |
|---|---|
| `20` (any n from 0 to 999; `20!` works too) | computes n!, prints it on the terminal with its number of digits and the times, and shows it on the LCD |
| `turn` | turns the LCD picture: normal, turned by 180°, mirrored left-right, mirrored top-bottom (four steps) |
| `pos 12` | drives only LCD placement 12 (1 to 17, as the welcome screen says): 17 times faster drawing |
| `pos all` | drives all 17 placements again (the default) |
| `pos` | shows the placements driven |
| `help` or `?` | the list of commands |

Backspace or Delete removes the last character, Ctrl-U the whole line. While the firmware computes and draws (about
5 s with all 17 placements, under 0.4 s after `pos <k>`), it does not read the keyboard: wait for the prompt before typing the next line.

**What the LCD shows.** A title bar with `n! =`, the digits, and a status line with the number of digits and the
computing time. The digits use the largest text size at which they all fit:

| Digits | Text size | Characters per line × lines | n |
|---|---|---|---|
| up to 39 | 3× (24 × 48 pixels) | 13 × 3 | 0 to 34 |
| 40 to 100 | 2× (16 × 32) | 20 × 5 | 35 to 69 |
| 101 to 440 | 1× (8 × 16) | 40 × 11 | 70 to 227 |
| more than 440 | 1×, cut | 40 × 10, then a note | 228 to 999: the first 400 digits, then "... N more digits on the terminal" |

The terminal always gets every digit.

![999! on the LCD](doc/lcd_999.png)

## 3. The LCD module and where it goes

The PMOD-TFTLCD v1.1 carries a 2.8-inch 320 × 240 TFT with an **ILI9341**-class controller, written over SPI, and a
resistive touch controller (XPT2046). Its schematic (`pmod-tftlcd-v1.1.pdf` in Muse Lab's `wuxx/icesugar` repository)
shows two 12-pin headers:

| J2 (TFT) pin | Signal | | J2 pin | Signal |
|---|---|---|---|---|
| 1 | TFT_SPI_CS | | 12 | — |
| 2 | TFT_SPI_MOSI | | 11 | TFT_RS (data / command) |
| 3 | — | | 10 | — |
| 4 | TFT_SPI_CLK | | 9 | — |
| 5 | GND | | 8 | GND |
| 6 | 3V3 | | 7 | 3V3 |

Pins 12 … 7 face pins 1 … 6. The display's RESET is tied to 3V3 and its backlight is always on; SDO is not
connected. So the LCD needs only **four signals** (CS, SCK, MOSI, RS), takes a **software reset**, and cannot be read
back. J3 carries the touch controller (not used here).

**Where it goes.** The iCESugar-Pro has five 2 × 15 extension headers with FPGA signals, P2 to P6 (P1 carries none).
Muse Lab's pin map (`doc/iCESugar-pro-pinmap.png` in `wuxx/icesugar-pro`) shows **9 PMOD-shaped spots**: four signal
positions next to a GND + 3V3 pair, on both rows. P2, P3, P5 and P6 have two spots each; P4 has one (its second has
an NC pin where CS would go). The table of all their pins is in `tools/headers.py`, which generates the Chisel
tables, the pin constraints and the firmware's names from it, and in `PINTEST.md`.

Lining up the module's GND and 3V3 with a header's fixes its position along the row, but which spot it sits in, and
whether J2's pin-1 row lands on the header's row A or row B, depends on how the module is plugged. Rather than guess,
the hardware can drive the SPI signals at **every placement**, one at a time: 9 spots × 2 orientations, less one that
would need ball R8 (the configuration flash's chip select, never driven), **17 placements**:

| Placement | Spot, J2 pin-1 row | CS | MOSI | SCK | RS |
|---|---|---|---|---|---|
| 1 | P2 left, pin 1 on row A | F2 | D1 | B1 | C2 |
| 2 | P2 left, pin 1 on row B | E1 | C2 | A2 | D1 |
| 3 | P2 right, pin 1 on row A | B5 | B6 | B8 | A6 |
| 4 | P2 right, pin 1 on row B | A5 | A6 | A8 | B6 |
| 5 | P3 left, pin 1 on row A | P7 | R6 | T3 | R5 |
| 6 | P3 left, pin 1 on row B | T6 | R5 | R3 | R6 |
| 7 | P3 right, pin 1 on row A | P1 | N1 | K1 | M2 |
| 8 | P3 right, pin 1 on row B | N3 | M2 | G2 | N1 |
| 9 | P4 top, pin 1 on row A | E4 | D4 | R7 | C3 |
| 10 | P5 left, pin 1 on row A | D9 | D8 | D6 | C7 |
| 11 | P5 left, pin 1 on row B | C8 | C7 | C5 | D8 |
| 12 | P5 right, pin 1 on row A | E14 | E12 | D12 | C13 |
| 13 | P5 right, pin 1 on row B | E13 | C13 | C11 | E12 |
| 14 | P6 left, pin 1 on row A | J14 | H14 | F14 | H13 |
| 15 | P6 left, pin 1 on row B | J13 | H13 | F13 | H14 |
| 16 | P6 right, pin 1 on row A | P11 | N12 | M12 | P13 |
| 17 | P6 right, pin 1 on row B | P12 | P13 | M13 | N12 |

The firmware draws everything once per placement, with that placement's CS low and all the other CS lines high. Only
the placement where the module really is gets its CS low, so only its bytes reach the controller; the others go
nowhere. The welcome screen says which placement reached the LCD (each placement draws its own number); `pos <k>`
then drives only that one, which makes the drawing 17 times faster. The pins at J2 positions 3 and 10 are never
driven: on J3, the touch header, pin 3 is the touch controller's output. On P5's right spot, the carrier board's
DAPLink chip is also connected to the pins and may disturb them (noted by Muse Lab and by the Retro Ramblings blog
"Ports, PMODs and Pin Numbering").

## 4. The system

| Block | Details |
|---|---|
| Clock | 25 MHz oscillator (P6), used directly: **25 MHz** system clock |
| Core | RV32IM 5-stage pipeline + the machine timer interrupt (no A extension); reset pc 0x80000000 |
| RAM | **32 KiB at 0x80000000**: instructions and data, block RAM, loaded with the firmware by the bitstream |
| CLINT | mtimecmp at 0x02004000, mtime at 0x0200BFF8; mtime counts at **1 MHz** |
| LED | 0x10000000: bits 2:0 = {blue, green, red} (B11 red, A11 green, A12 blue) |
| UART | 115200 baud 8N1 on the iCELink serial port (B9 TX, A9 RX) |
| **LCD** | SPI transmitter, SCK = 25 MHz / 4 = **6.25 MHz** (the ILI9341 allows up to 10 MHz for writes), 53 pins on P2 to P6 |

| Register | Address | Access | Meaning |
|---|---|---|---|
| `UART_TX` | 0x10000004 | W | byte to send (only when status bit 0 is 1) |
| `UART_STATUS` | 0x10000008 | R | bit 0: transmitter ready; bit 1: a received byte is waiting |
| `UART_RX` | 0x1000000C | R | the received byte; reading it clears status bit 1 |
| **`LCD_TX`** | 0x10000010 | W | bit 8: RS (0 = command, 1 = data); bits 7:0: the byte. Only when `LCD_STATUS` bit 0 is 1 |
| **`LCD_CTRL`** | 0x10000014 | R/W | bit 0: CS active; bits 5:1: placement − 1 (0 to 16) |
| **`LCD_STATUS`** | 0x10000018 | R | bit 0: `LCD_TX` can take a byte; bit 1: idle (every byte sent) |

**The SPI transmitter** (`SpiTx`) sends each byte MSB first in SPI mode 0: SCK idles low, the controller samples MOSI
on the rising edge, 2 clock cycles low and 2 high per bit. RS stays at the byte's value while the byte is sent (the
controller samples it with the last bit). A one-byte holding register takes the next byte while the current one is
shifted, so a polling loop keeps the line busy: 32 cycles per byte, 4.9 million cycles (0.2 s) for a full screen
(320 × 240 pixels × 2 bytes). `LcdPins` routes SCK, MOSI and RS to the selected placement and drives every CS line;
all 12 outputs are registered, so they cannot glitch.

Memory use (`firmware/link.ld`):
- **The image:** 21,436 bytes (17,920 code, 3,500 read-only data including the 1,520-byte font and the 17 placement
  names, 16 data).
- **`.bss`:** 8,912 bytes: the 5 KiB FreeRTOS heap (task control blocks, the task stacks, the two queues), the
  2,572-byte number buffer, the line buffers and the echo buffer.
- **Interrupt stack:** 1 KiB.

In total 31,372 bytes of the 32,768. The FreeRTOS heap went down from 12 KiB to 5 KiB (the three task stacks and
the queues need about 3 KiB) to make room.

Last build (Yosys 0.71, nextpnr-ecp5 0.11.1):

| Resource | Used | Of |
|---|---|---|
| Logic cells (nextpnr) | 8,572 (35 %) | 24,288 |
| Flip-flops | 2,199 (9 %) | 24,288 |
| DP16KD block RAM | 32 (all carry the firmware image) | 56 |
| MULT18X18D | 4 | 28 |
| I/O pins | 59: clock, 3 LED, 2 UART, 53 for the LCD on P2 to P6 | 197 |

Maximum frequency **41.67 MHz**, constraint 25 MHz: **PASS**. The LCD port (17 placements) adds about 120 cells and
80 flip-flops to the terminal LED example's system.

The full header test (`fpga/AllPinTest.bit`): 5,705 logic cells (mostly its message text), 236 flip-flops, 103 I/O
pins (97 header pins + clock, LED, UART), 61.98 MHz.

## 5. The firmware (`firmware/main.c`)

Two FreeRTOS tasks, as in the terminal LED example:

- **console** (priority 1) owns the UART. The core has no UART interrupt and the receiver holds one byte, so this
  task polls the UART all the time. It echoes and edits the line being typed, passes each finished line to the
  worker (by index, through a queue) and sends the worker's text (by pointer, through a second queue).
- **worker** (priority 2) owns the LCD. At start-up it sends a software reset to all 17 placements, waits 150 ms,
  sends sleep-out, waits 150 ms, then the set-up sequence (power, VCOM, gamma, 16-bit pixels, display on, landscape)
  and draws the welcome screen. Then for each line: the command, or n!. It hands its text to the console piece by
  piece and waits for each piece to go out (a task notification), because the text is in its own buffers. The
  2,565 digits of 999! go out directly from the digit buffer, with nothing copied.

**The factorial.** n! is kept as a big number in base 10,000: four decimal digits per 32-bit word, least
significant first. Multiplying by k = 2, 3, …, n is one MUL, one DIVU and one REMU per word; with n ≤ 999, a
product plus carry stays below 10<sup>7</sup>, far from 2<sup>32</sup>. The decimal text is then made **in the same
memory**: each word becomes its own four bytes (digits least significant first), the leading zeros go, and the string
is reversed. Sharing the buffer saves 2.5 KiB, which the 32 KiB RAM needed.

**Drawing.** `prvLcdWindow` sets a rectangle (column and page address), then memory-write and the pixels follow, two
bytes each (RGB565). A character at size s is a window of 8s × 16s pixels filled from the font, so each font pixel
becomes an s × s square. The font is the 8 × 16 part of **GNU Unifont** (printable ASCII), turned into a C table by
`tools/mkfont.py`.

**Timing on the board.** The LCD port sends one byte per 32 cycles (1.28 µs). A full screen is 153,600 bytes:
about 0.2 s per placement. Driving all 17 placements multiplies every drawing by 17, so until you type `pos <k>`,
each screen takes about 4 to 6 s. The factorial itself is fast: 100! takes about 1 ms and 999! about 155 ms (the
compiler turns the divisions by 10,000 into a multiplication by a constant, so the 34-cycle divider is not used).

| Line typed | Bytes per placement | Time, one placement (`pos k`) | Time, all 17 (the default) |
|---|---|---|---|
| start-up (welcome screen) | 225,539 | 0.29 s | 4.9 s |
| `5` (3 digits, 3×) | 172,717 | 0.22 s | 3.8 s |
| `69` (99 digits, 2×) | 269,539 | 0.35 s | 5.9 s |
| `100` (158 digits, 1×) | 210,562 | 0.27 s | 4.6 s |
| `999` (2,565 digits, cut) | 285,589 | 0.37 s | 6.2 s |

Large characters cost more than small ones because each character is a full window of pixels, background
included.

## 6. Building it yourself

Tools:

- **Firmware:** clang and ld.lld with the RISC-V target (LLVM 14 or newer; Ubuntu: `sudo apt install clang lld llvm`),
  or a GNU RISC-V toolchain (`make GCC=1`), and Python 3
- **Hardware:** Java 11+ and sbt for Chisel; Yosys, nextpnr-ecp5 and ecppack (the YosysHQ oss-cad-suite, or
  `make YOWASP=1` with `pip install yowasp-yosys yowasp-nextpnr-ecp5`)

Everything at once, from the `fpga` folder:

```bash
make
```

This builds the firmware (`firmware/freertos.hex`), generates the Verilog with the firmware in the RAM
(`sbt "runMain rv32i.EmitFpga"`), then runs Yosys, nextpnr-ecp5 and ecppack and leaves
`fpga/build/IceSugarProTop.bit`.

To regenerate the font (needs Pillow and the Unifont font, Ubuntu: `sudo apt install fonts-unifont`):

```bash
python3 tools/mkfont.py
```

## 7. How it was checked

1. **The LCD port, in Chisel** (`LcdSpec`, 3 tests, **pass**):
   - `SpiTx` sends 60 random bytes with random RS, decoded by an SPI receiver written in the test: every byte and RS
     right, MSB first, SPI mode 0; SCK never shorter than 2 cycles high, 2 low (period 4 cycles = 6.25 MHz);
     back to back at 32.99 cycles per byte; idle and SCK low afterwards.
   - `LcdPins`, every combination of placement, CS, SCK, MOSI and RS: the selected placement carries the signals, the
     CS lines of all 16 other placements stay high, and every other spot is quiet.
   - The whole system with a program on the core: for each of the 17 placements in turn it selects it, sends 4
     bytes (command and data) and releases it. 17 receivers on the 53 pins, one per placement: each gets exactly its
     own 4 bytes, nothing else, and no byte is cut short.

   ```bash
   sbt "testOnly rv32i.LcdSpec"
   ```

2. **The firmware at instruction level** (`tools/rvsim.py` with the LCD controller model `tools/lcdmodel.py`):
   a 17-line session (`tools/fact_check.py`) typed one character every 20 ms. It covers n = 5, 20, 0, `1!`, 69, 100,
   999, 3; the errors 1000 and `12x`; an empty line; `help`; `pos`, `pos <k>`, `pos 18`, `pos all`; `turn`.
   - **The terminal:** every reply in order, with all the digits of n! compared with Python's `math.factorial`; 18
     prompts; no lost byte.
   - **The LCD:** after start-up and after every line, the model's picture is read back character by character
     against the font: the welcome screen with the right placement number; the title, every digit shown (at the
     expected size), the "more digits" note for 999! and the status line. The commands set up the controller
     (reset, sleep out, 16-bit pixels, display on) and `turn` leaves MADCTL at 0xE8.
   - With 17 placements, run with the module at placement 14 (P6 left, pin 1 on row B): **pass**, 0 lost bytes,
     18 LCD screens right. (With the earlier 4-placement design it also passed at placements 3 and 1; the pictures in
     `doc/` come from that run and look the same.)

   ```bash
   python3 tools/rvsim.py firmware/freertos.hex --place 14 --png /tmp
   ```

   About 70 minutes (every screen is drawn 17 times). While writing the checks, the prompt counter first counted the `<n> ` of the help text as a
   prompt and typed too early; the firmware lost those bytes, as it would on the board (it does not read the
   keyboard while drawing). Fixed in the checker; the firmware's behaviour is described in section 2.

3. **The whole system, cycle by cycle** (`FpgaFreeRtosSpec`): the generated hardware (core, RAM with the real
   firmware image, CLINT, UART, LCD port) runs the firmware in the Chisel simulator. The test decodes the UART and
   plays the LCD controller at each of the 17 placements by decoding the 53 LCD pins. A full LCD screen is 5 million
   cycles, too long for this simulator (about 70 to 100 cycles per second), so the run covers the start-up, with a
   tick of 10,000 cycles instead of 250,000. **Pass** (386,250 cycles, 87 minutes):
   - the banner on the UART;
   - every placement receives, in turn, the software reset (cycles 31,514 to 32,586), then sleep out 150,000
     cycles later (181,754 to 182,826: the 150 ms wait), then, after the second wait, the 88 set-up bytes
     (from cycle 331,797 for placement 1 to 380,189 for placement 17, about 3,000 cycles each), each compared byte
     by byte, with RS, against the ILI9341 set-up written in the test;
   - then placement 1 receives the start of the welcome screen (the title bar's window and its first pixels, from
     cycle 383,391), while placements 2 to 17 receive nothing more;
   - no byte is cut short.

   ```bash
   sbt "testOnly rv32i.FpgaFreeRtosSpec"
   ```

4. **The core:** unchanged from the RV32IM examples (40 core tests). They are still here:

   ```bash
   sbt "testOnly rv32i.AluSpec rv32i.CoreDivSpec rv32i.CoreIrqSpec rv32i.CoreNoAmoSpec rv32i.CoreProgramSpec rv32i.CoreTimingSpec rv32i.CsrFileSpec rv32i.DecoderSpec rv32i.DivUnitSpec rv32i.ImmGenSpec rv32i.MultiplierSpec rv32i.RegFileSpec rv32i.WaveformSpec"
   ```

5. **The full header test** (`PinTestSpec`, 2 tests, **pass**): the 97 pin messages are compared with the pin table
   (each names its ball and place; no ball twice; R8 not driven). The design itself is simulated on its first 6 pins
   (with all 97, the message table makes the simulator take over 2 hours): exactly one pin HIGH at a time, in order
   1 to 6 and back to 1, each announced on the terminal; `n` and `p` hold the next / previous pin; `h` sets all
   HIGH, `0` all LOW; space restarts the stepping from pin 1. The generated Verilog of the board design is the same
   as the one in `fpga/AllPinTest.bit`.

6. **The hardware build:** synthesis, placement and routing complete with no warning, the 53 LCD pins are placed,
   timing passes at 25 MHz, all 32 block RAMs carry the firmware image, and ecppack produces the bitstream.

**Not done, and what to look out for on the board:**
- **Not run on a board.** Everything above is simulation and the build.
- **The controller.** Muse Lab's schematic names the panel "TFTLCD_2.8inch_SPI" but not its controller. The seller
  and the 2.8-inch 320 × 240 SPI modules with an XPT2046 touch controller point to the ILI9341, whose set-up the
  firmware sends. If the screen stays white, the controller is probably a different one.
- **The orientation.** The firmware uses the usual landscape setting (MADCTL 0x28). If the text is upside down or
  mirrored, type `turn` until it is right. If red and blue are swapped (the title bar looks dark red instead of dark
  blue), the panel has RGB order instead of BGR: change the `0x08` bit in `ucMadctl` in `main.c`.
- **If nothing shows:** the welcome screen should appear from whichever placement matches. If the screen stays
  white, see `PINTEST.md`: the full header test `fpga/AllPinTest.bit` checks every header pin with a multimeter and
  finds where the module's J2 pins really are.

## 8. Files

| Path | Contents |
|---|---|
| `firmware/main.c` | **The application**: the `console` and `worker` tasks, the factorial, the LCD driver, the screens, the commands |
| `firmware/font8x16.h` | The 8 × 16 font (GNU Unifont, printable ASCII), generated by `tools/mkfont.py` |
| `firmware/` | Also `FreeRTOSConfig.h` (5 KiB heap), `start.S`, `link.ld`, `lib.c` + `include/`, `Makefile`, `tohex.py`, `FreeRTOS-Kernel/` (V11.1.0, MIT licence), and the built `freertos.elf` / `.hex` / `.lst` |
| `src/main/scala/rv32i/Lcd.scala` | **The LCD port**: `SpiTx` (SPI transmitter) and `LcdPins` (the 17 placements) |
| `src/main/scala/rv32i/Headers.scala`, `tools/headers.py` | The header pin tables (generated by `tools/headers.py`, which also writes `fpga/*.lpf` and `firmware/placements.h`) |
| `src/main/scala/rv32i/IceSugarPro.scala` | The system (`IceSugarSoC`: RAM, CLINT, LED, UART, LCD registers), the top level with the header pins (`IceSugarProTop`), `EmitFpga` |
| `src/main/scala/rv32i/` | Also the core (`Core`, `CsrFile`, `Decoder`, …, see `CORE.md`) and the UART (`Uart.scala`) |
| `src/test/scala/rv32i/LcdSpec.scala` | The LCD port: SPI timing and bytes, the placement routing, a program on the whole system |
| `src/test/scala/rv32i/FpgaFreeRtosSpec.scala` | The real firmware on the whole system, cycle by cycle: banner and LCD start-up at the 17 placements |
| `src/test/scala/rv32i/` | Also the core tests (including `CoreNoAmoSpec` and `CoreIrqSpec`) |
| `tools/rvsim.py` | Instruction-level simulator of the system, with the UART and the LCD port |
| `tools/lcdmodel.py` | The LCD controller model: rebuilds the picture, reads the text back, writes PNG files |
| `tools/fact_check.py` | The test session and the checks of the terminal and the LCD |
| `tools/mkfont.py` | Makes `firmware/font8x16.h` from GNU Unifont |
| `fpga/` | `Makefile`, `icesugar_pro.lpf` (pins), `allpintest.lpf`, `IceSugarProTop.bit`, `AllPinTest.bit`, `build/` (Verilog, logs) |
| `PINTEST.md`, `fpga/AllPinTest.bit` | **Full header test** (no processor): all 97 signal pins of P2 to P6 HIGH or LOW, or one at a time, chosen from the terminal, to check the pins and find the module's placement with a multimeter. Source `src/main/scala/rv32i/PinTest.scala`, test `PinTestSpec` |
| `doc/` | LCD pictures from the model (placement 3 run): welcome screen, 20!, 69!, 100!, 999!, 999! after `turn` (the picture is the same: the model shows what the firmware means; the panel turns it) |
| `CORE.md`, `DESIGN_NOTES.md` | The core: instructions, tests, interface; design choices |
