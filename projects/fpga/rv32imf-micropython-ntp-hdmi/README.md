# MicroPython on the RV32IMF core on the iCESugar-Pro: an NTP clock on an HDMI screen (1280 x 720)

The NTP clock of the previous project, shown on a **monitor or TV through the board's HDMI socket, 1280 x 720 at
60 Hz** (720p, CEA-861), instead of the PMOD-LCD 0.96". An **ESP32-C3** joins the phone's access point (**PhoneAP**,
password **smartcomputerlab**), asks **pool.ntp.org** for the time, converts it to local time (**CET/CEST**) and
sends it to the board on UART1 (P2), one line at the start of every second. **The ESP32-C3 program is unchanged.**

```
 pool.ntp.org <--WiFi--> ESP32-C3 (SNTP, CET/CEST) --UART1 115200--> iCESugar-Pro (RV32IMF, MicroPython) --HDMI 720p--> monitor
                          TIME 2026-12-07 14:05:09 0 CET +60 3        320 x 180 framebuffer, 16 colours, each pixel 4 x 4
```

![the screen](doc/hdmi_screen.png)

(The picture is the simulated screen, 1280 x 720, decoded from the TMDS signals of the RTL simulation: section 8.)

New in this project: **video hardware** in the FPGA (`src/main/scala/rv32i/Hdmi.scala`: a 74 MHz pixel clock and a
370 MHz bit clock from a PLL, a framebuffer in block RAM, a palette, the 720p timing, three TMDS encoders, the
serializers), the **`board.hdmi_*` functions** in MicroPython, and the clock drawn for the screen (`app.py`).

## 1. Wiring

| From | To |
|---|---|
| **HDMI cable** | the board's **HDMI socket** (GPDI) → the monitor or TV (it must accept 1280 x 720 at 60 Hz: nearly all do) |
| **ESP32-C3 GPIO0** (its UART1 TX) | **P2 column 2, row A (D1)**: the FPGA's UART1 RX: **the time** |
| ESP32-C3 GPIO1 (its UART1 RX) | P2 column 1, row A (F2): the FPGA's UART1 TX (only the board's `HELLO CLOCK`; may stay unconnected) |
| **ESP32-C3 GND** | **P2 column 5 (GND)**: always connect the grounds |
| USB-C | the iCELink: power, programming, the terminal |

The LCD is no longer needed (its port is still in the hardware, unused). The ESP32-C3 wiring is the one of the
LCD clock.

## 2. Programming

**The board:** `fpga/icesugar_pro_micropython.bin` (the new bitstream, with the video, then the MicroPython image
at 1 MiB):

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

**The screen** (a 320 x 180 picture, each pixel a 4 x 4 square of the 1280 x 720 screen): a title bar
("NTP clock", "iCESugar-Pro RV32IMF"), **the time** in large digits (`14:05:09`, characters 32 x 64 pixels of the
framebuffer, 128 x 256 on the screen), **a bar of the seconds** (lit up to the current second), **the date** with
the weekday (`Mon 2026-12-07`), **the zone** (`CET UTC+01:00`, in summer `CEST UTC+02:00`) and **a status line**:

| Status | Meaning |
|---|---|
| `waiting for the ESP32-C3` (yellow) | nothing from the ESP32-C3 yet (wiring, or it does not run) |
| `waiting for NTP ...` (yellow) | the ESP32-C3 runs but has no time yet (no WiFi, no internet, no answer) |
| `NTP synced` / `NTP 12 min ago` (green) | the time, and how long ago the ESP32-C3 last asked the server (every hour) |
| `ESP32 silent 5 s` (red) | no line for more than 2.5 s: **the board counts by itself** (its 1 MHz timer); the next line sets it right |

Each second the board draws the changed parts **into a copy of the framebuffer** (`board.hdmi_hold(True)`), waits
for the vertical blank (`board.hdmi_vsync()`), then writes **only the words that changed** to the video
(`board.hdmi_hold(False)`): the screen never shows a half-drawn second (e.g. the new hour with the old minutes).

**The terminal** (115200 baud), once a minute and on events:

```
NTP clock: the time from the ESP32-C3 (UART1, P2) on the HDMI screen (1280 x 720); Ctrl-C for the REPL
ESP32-C3: waiting for NTP (WiFi PhoneAP)
01:59:52 Sun 2026-03-29  CET (UTC+01:00)  NTP sync 0 min ago
03:00:00 Sun 2026-03-29  CEST (UTC+02:00)  NTP sync 0 min ago
```

### Drawing on the screen from the REPL

**Ctrl-C** stops the clock; the `board` module draws on the screen directly:

```
>>> board.hdmi_info()                       # framebuffer w, h, screen w, h, frames shown since reset
(320, 180, 1280, 720, 21342)
>>> board.hdmi_init()                       # the default palette (the 16 EGA colours), black, picture on
>>> board.hdmi_fill(10, 10, 100, 50, 4)     # x, y, w, h, colour 0..15 (here dark red)
>>> board.hdmi_text(20, 80, "Hello HDMI", 2, 14, -1)   # x, y, text, scale 1..8, fg, bg (-1: transparent)
>>> board.hdmi_palette(4, 0x3060ff)         # colour 4 is now blue (all its pixels change at once)
>>> board.hdmi_pixel(5, 5, 15); board.hdmi_pixel(5, 5)
15
>>> app.run()                               # the clock again
```

| Function | What |
|---|---|
| `hdmi_init()` | default palette, the framebuffer cleared, the picture on |
| `hdmi_palette(i[, rgb])` | colour `i` (0..15) as `0xRRGGBB`: set or read |
| `hdmi_fill(x, y, w, h, c)` | a rectangle (clipped to 320 x 180) |
| `hdmi_pixel(x, y[, c])` | set or read a pixel |
| `hdmi_text(x, y, s, scale=1, fg=15, bg=0)` | the 8 x 16 font times `scale`; `bg=-1`: transparent; returns the next x |
| `hdmi_hold(on)` | `True`: draw only in the copy; `False`: the changes to the screen at once |
| `hdmi_vsync()` | waits for the next vertical blank (at most 50 ms); returns the frame count |
| `hdmi_info()` | (320, 180, 1280, 720, frames) |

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
only the parts that changed (each second the time digits and the seconds bar; the date, zone, status when they
change), held and shown in the vertical blank. The calendar (`app.add_seconds`, for the seconds while the ESP32-C3
is silent) works on the date fields, with the leap years.

## 5. The hardware

### The video (`src/main/scala/rv32i/Hdmi.scala`, new)

```
            system clock 25 MHz                        |     pixel clock 74 MHz               | bit clock 370 MHz
 core --> registers 0x20000000 --> framebuffer RAM (write) | (read) --> palette --> 3 TMDS   --> | serializers --> ODDRX1F --> HDMI pins
                                    320x180x4 bit, 4 BRAM   |  timing 1650 x 750    encoders     |  10 bits, 2 a cycle    (p and inverted n)
```

| Part | What |
|---|---|
| **PLL** (`HdmiPll`, EHXPLLL) | from the 25 MHz oscillator: VCO 370 MHz; **CLKOP 370 MHz** (the bit clock: 10 bits a pixel, 2 a cycle with DDR outputs) and **CLKOS 74 MHz** (the pixel clock). 720p asks for 74.25 MHz: 74.0 is 0.34 % slow, 59.8 frames a second, well within what monitors accept |
| **Timing** | CEA-861 1280 x 720 at 60 Hz: 1650 clocks a line (1280 picture, 110 front porch, 40 HSYNC, 220 back porch), 750 lines (720, 5, 5, 20), syncs positive |
| **Framebuffer** | 320 x 180 pixels of 4 bits (8 a 32-bit word, 7,200 words) in a dual-clock block RAM: the core writes it at the system clock, the video reads it at the pixel clock. Each pixel is shown 4 x 4 (1280 x 720). 1280 x 720 itself would need 450 KB: the FPGA has 126 KB of block RAM |
| **Palette** | 16 registers of 24 bits (0xRRGGBB); the default is the 16 EGA colours |
| **Pipeline** (pixel clock) | the counters → the RAM address → the word (registered) → the nibble → the colour → 3 TMDS encoders (3 stages each); the syncs and the display-enable are delayed to match |
| **TMDS encoders** | DVI 1.0 8b/10b: transition minimisation (XOR / XNOR), DC balance with a running disparity, the 4 control symbols in blanking (blue lane: HSYNC, VSYNC) |
| **Serializers** (bit clock) | per lane a 10-bit register that takes the word every 5th cycle and rotates by 2 bits; the two bits go out through an `ODDRX1F` (740 Mbit/s a lane), the inverted bits through a second one for the pair's other pin; the clock lane rotates 0000011111. Each lane resynchronizes its own 5-cycle ring on a toggle from the pixel clock, and takes the word 4 bit-clock cycles after the pixel clock edge (the word is stable from 0 to 5) |
| **Pins** | the board's GPDI wiring (balls from LiteX's board file): data0 G1/F1, data1 J1/H2, data2 L1/K2, clock E2/D3, LVCMOS33, drive 4 mA, fast slew: each pair driven by two single-ended outputs, as LiteX does on this board |

**Registers** (at 0x20000000; `board.hdmi_*` uses them):

| Address | Register |
|---|---|
| 0x20000000–0x2000707C | the framebuffer, write-only, whole words: word `y * 40 + x / 8`, pixel x in bits `4 (x % 8) + 3 .. 4 (x % 8)` |
| 0x20008000–0x2000803C | the palette, 16 x 0xRRGGBB (read/write) |
| 0x20008040 | CTRL: bit 0 the picture on (else black); read bit 1: in the vertical blank |
| 0x20008044 | FRAMES: frames shown since reset |
| 0x20008048 / 0x2000804C | INFO 320 + 180 << 16 / MODE 1280 + 720 << 16 |

**640 x 480 instead:** if a monitor refuses 720p, or the picture is unstable (see section 8, "not done"), the same
design runs at **640 x 480, 60 Hz** (25 MHz pixel clock, 250 Mbit/s a lane, the mode LiteX shows on this board):
the 320 x 180 picture is then scaled by 2 and centred. `sbt "runMain rv32i.EmitMpy boot/boot.hex vga"`, then
`make -C fpga` (the MicroPython image is the same).

### The rest (the MicroPython projects' system)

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

Memory map: 0x00000000 boot ROM, 0x02000000 CLINT, 0x10000000 I/O (LED, UART, LCD, I2C, flash, UART1),
**0x20000000 video**, 0x80000000 SDRAM.

**Last build** (Yosys, nextpnr-ecp5 `--seed 4`, ecppack):

| Resource | Used | Of |
|---|---|---|
| LUT4 | 17,361 (71 %) | 24,288 |
| Flip-flops | 5,143 (21 %) | 24,288 |
| DP16KD block RAM | 30: 16 for the framebuffer, 14 as before (caches, boot ROM, UART1's FIFO) | 56 |
| MULT18X18D | 4 | 28 |
| EHXPLLL | 1 (the video's) | 2 |
| IOLOGIC (ODDRX1F) | 9: 8 for HDMI, 1 for the SDRAM clock | 128 |
| I/O pins | 76 (8 for HDMI) | 197 |

| Clock | Maximum (nextpnr) | Needed |
|---|---|---|
| system (25 MHz oscillator) | 26.38 MHz | 25 MHz: **pass** |
| pixel | 97.28 MHz | 74 MHz: **pass** |
| bit (serializers) | 407.17 MHz | 370 MHz: **pass** |

The flash file: bitstream 432,617 bytes, MicroPython image 189,896 bytes at 0x100000, 1,238,472 bytes in all.
The system clock's margin depends on the placement: if a change makes it fail, try other seeds
(`make -C fpga SEED=2`).

(From the earlier MicroPython projects:) **Fixed after the first try on the board:** the first bitstream stopped at the boot ROM with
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
Toolchain: clang and ld.lld with the RISC-V target.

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

The last step generates the Verilog (`sbt "runMain rv32i.EmitMpy boot/boot.hex"`; add `vga` for 640 x 480), runs
Yosys, nextpnr-ecp5 and ecppack, and writes `fpga/build/icesugar_pro_micropython.bin` (the ready-made one is
`fpga/icesugar_pro_micropython.bin`).

## 8. How it was checked

1. **The TMDS encoder** (`HdmiSpec`, **pass**): the Chisel encoder against a reference written from the DVI 1.0
   specification (its flow chart, step by step), 20,000 cycles of random pixels, runs of 0, 255, 0x55 and blanking
   with all four control codes: every 10-bit word equals the reference's, decodes back to the pixel (as a monitor
   decodes it), and the running disparity stays within ±8.

2. **The serializer** (`HdmiSpec`, **pass**): the 370 MHz part, without the ODDRX1Fs (the simulator cannot run them;
   the test reads the two bits that go into each): random words changing every 5th cycle with the pixel toggle, the
   pixel clock started at each of the 5 possible phases against the serializer's reset. The four bit streams, cut
   every 10 bits where the clock lane rises, give the words in order, the same pixel on every lane, the clock lane
   always 1111100000 (bit order as sent). **This found a fault**: the clock lane rotated freely from reset, so the words were
   8 bits off its edge (and the offset depended on the start). It now resynchronizes like the data lanes.

   ```bash
   sbt "testOnly rv32i.HdmiSpec"
   ```

3. **The whole clock in the instruction-level simulator** (`tools/clock_check.py`, **pass**): the board (boot ROM,
   flash image, MicroPython) in `tools/mpysim.py` with a model of the video registers (`tools/videomodel.py`); **the
   ESP32-C3 program runs unchanged on the PC**, its UART1 wired to the board's, its NTP requests answered by a local
   stand-in with 2026-03-29 00:59:52 UTC, eight seconds before summer time. The screen is read back from the
   framebuffer (the characters recognised from the font), at every moment the video got no write since the previous
   reading:

   ```
         5.23 s  --:--:-- |  |  | waiting for the ESP32-C3
         5.76 s  --:--:-- |  |  | waiting for NTP (WiFi PhoneAP)
         8.21 s  01:59:52 | Sun 2026-03-29 | CET UTC+01:00 | NTP synced
         ...
        14.96 s  01:59:59 | Sun 2026-03-29 | CET UTC+01:00 | NTP synced
        16.04 s  03:00:00 | Sun 2026-03-29 | CEST UTC+02:00 | NTP synced
        ...
        20.54 s  03:00:04 | Sun 2026-03-29 | CEST UTC+02:00 | ESP32 silent 2 s
        23.06 s  03:00:07 | Sun 2026-03-29 | CEST UTC+02:00 | ESP32 silent 5 s
        24.04 s  03:00:08 | Sun 2026-03-29 | CEST UTC+02:00 | NTP synced
   ```

   Only times the ESP32-C3 sent (or the board counted while it was silent), never a mixed state. **The first version
   failed here:** it drew the parts one after the other straight into the video, and for a moment the screen read
   `03:00:00 ... CET UTC+01:00`. Now each second is drawn in the copy and shown at once (`hdmi_hold`, section 3).
   Also checked: `app.add_seconds` (29 February 2028, the end of 2026, 2100 not a leap year), `app.parse`, and the
   board's `HELLO CLOCK` reaching the ESP32-C3.

   ```bash
   python3 tools/clock_check.py boot/boot.hex fpga/icesugar_pro_micropython.bin
   ```

4. **The whole system as hardware, to the HDMI words** (`hwsim/` and `tools/hdmi_decode.py`, **pass**): the Verilog
   of the system (core, SDRAM controller and caches against an SDRAM model, flash, UARTs, **the video**) compiled with
   CXXRTL, the system clock and the 74 MHz pixel clock interleaved at their real rates. MicroPython boots from the
   flash image, the clock starts, a TIME line comes in on UART1 (`TIME 2026-12-07 14:05:09 0 CET +60 3`), and from
   the board's first redraw the three TMDS words are recorded at every pixel clock for 2 frames (2.5 million pixel
   clocks; 42 million system cycles in all). The decoder plays the monitor:

   ```
   lines: 1537 HSYNC pulses, period [1650] clocks, width [40]
   VSYNC at clock 1196255, 8250 clocks wide (5.0 lines)
   picture: 720 lines of 1280 clocks; the first starts 41250 clocks after VSYNC begins (25 lines), 260 after HSYNC
   DC balance: largest running disparity per lane (blue, green, red): [8, 8, 8]
   framebuffer: 320 x 180 blocks of 4 x 4 pixels, 0 not of one colour
   the screen reads: time '14:05:09', date 'Mon 2026-12-07', zone 'CET UTC+01:00', status 'NTP 3 min ago'
   PASS
   ```

   Every word is a valid TMDS word, the syncs decoded from the control symbols are the video's own, the timing is
   CEA-861 720p, the picture is the framebuffer scaled 4 times; `doc/hdmi_screen.png` is that decoded frame. On the
   way it found **a fault of the video**: outside the picture the framebuffer address went past the RAM's end (the
   simulator stopped on the out-of-range read; the FPGA would have read garbage it then discarded); the address is
   now 0 there.

   ```bash
   make -C hwsim YOWASP=1 build/hwsim
   ```

   ```bash
   HDMI_FRAMES=2.05 hwsim/build/hwsim fpga/icesugar_pro_micropython.bin 2000000000
   ```

   ```bash
   python3 tools/hdmi_decode.py hwsim/build/hdmi.dump screen.png
   ```

5. **The hardware build** (nextpnr-ecp5 timing analysis): **all three clocks pass** (seed 4): system 26.38 MHz (needs 25), pixel 97.28 MHz (needs 74), bit clock 407.17 MHz
   (needs 370). The first build failed the two video clocks (49.6 and 231.5 MHz): the pixel path went from the
   block RAM through the nibble select and the palette to the encoder in one cycle, and the serializer's one load
   signal crossed the chip. Now: registers between the RAM, the nibble and the palette, the encoder in 3 stages,
   one 5-cycle ring per lane next to its shift register, an output register beside each pin. The paths between the
   pixel and bit clocks are not analysed by nextpnr (it treats the clocks as unrelated); they are designed for 4
   bit-clock cycles (10.8 ns) of setup, as the serializer test checks logically.

6. The tests of the earlier MicroPython projects (the core with memory waits, the SDRAM controller and caches, the
   cycle-by-cycle system test) were not rerun: the video is a separate block on new addresses. `MpySocSpec` builds the
   system without it (`video = false`: its simulator cannot run the dual-clock RAM).

**Not done / to know before trying it:**

- **Not yet tried on the board.** The simulations check the logic up to the words that go into the output
  registers; what happens after (the ODDRX1Fs, the pins, the cable) cannot be simulated here.
- **740 Mbit/s on single-ended pins.** The board drives each HDMI pair with two LVCMOS33 outputs (it has no
  differential output buffers on those balls), as LiteX's board support does; LiteX shows 640 x 480 (250 Mbit/s) on
  this board. 720p needs 742.5 Mbit/s a lane, beyond what the LVCMOS33 datasheet figures promise. Others run 720p
  this way on ECP5 boards with the same wiring (the ULX3S), and many monitors accept it, but it is not guaranteed.
  **If the screen stays black or the picture flickers, build the 640 x 480 version** (section 5): same program,
  same clock, the picture smaller in the middle of the screen.
- The pixel clock is 74.0 MHz instead of 74.25 (59.8 Hz, 0.34 % slow): monitors normally accept such an offset (the
  usual tolerance is ±0.5 %), but a TV with a strict HDMI receiver may not.
- The HDMI is DVI (no audio, no InfoFrames): every HDMI monitor and TV accepts it.


## 9. Files

| Path | Contents |
|---|---|
| `src/main/scala/rv32i/Hdmi.scala` | **the video**: timing, framebuffer RAM, palette, `TmdsEncoder`, `TmdsSerializer`, `HdmiPll` |
| `src/main/scala/rv32i/MpySoc.scala` | the MicroPython system (`MpySoC`, the video at 0x20000000), the top level (`MpyTop`: PLL, serializers, HDMI pins), `EmitMpy` |
| `src/main/scala/rv32i/` | also the core, the SDRAM controller and caches, the FPU, the UARTs, the LCD and flash ports |
| `src/test/scala/rv32i/HdmiSpec.scala` | the TMDS encoder against the DVI specification |
| `boot/` | the boot ROM |
| `micropython/` | the MicroPython port: `modboard.c` (the `board` module, **`hdmi_*`**), `app.py` (**the clock on the screen**), ... |
| `esp32c3_micropython/main.py` | **the ESP32-C3 program** (unchanged): WiFi, SNTP, CET/CEST, one TIME line a second |
| `tools/mpysim.py`, `tools/videomodel.py` | the instruction-level simulator, with a model of the video registers |
| `tools/clock_check.py` | **the chain test**: the board in the simulator, the ESP32-C3 program, an NTP stand-in; reads the screen |
| `tools/hdmi_decode.py` | **the monitor for the RTL simulation**: decodes the TMDS words, checks the 720p timing, writes the picture |
| `tools/tz_check.py` | the ESP32-C3's calendar and summer time against Python's time-zone database |
| `tools/headers.py`, `tools/mkimage.py` | the pin file, the flash image |
| `hwsim/` | **the whole system as hardware** (CXXRTL): `hwsim.cc` records the TMDS words at each pixel clock |
| `fpga/` | `Makefile`, `icesugar_pro.lpf`, **`icesugar_pro_micropython.bin`** (bitstream + MicroPython), `build/` |
| `doc/hdmi_screen.png` | the screen, decoded from the RTL simulation's TMDS signals |
