# MicroPython on the RV32IMF core on the iCESugar-Pro: SHT40 + MAX44009 readings on an HDMI screen (720p)

The RV32IMF 5-stage pipelined core (Chisel, single-precision FPU) runs **MicroPython 1.24.1** on the iCESugar-Pro,
from the board's 32 MB SDRAM. The application (`micropython/app.py`) reads **two sensors on the same I2C bus** (P5)
**every 2 seconds**: the **SHT40** (temperature, humidity) and the **MAX44009** on a **GY-49** module (ambient
light, 0.045 to 188,000 lux), and shows them on a **monitor or TV through the board's HDMI socket, 1280 x 720 at
60 Hz**: a card for each value, with its unit, **a chart of the last 96 readings** (3 min 12 s) and their range, and a
status line. The terminal shows each reading too. **Ctrl-C** gives the MicroPython prompt (`>>>`).

```
 SHT40    --+
            +--I2C (P5)--> iCESugar-Pro (RV32IMF + MicroPython, app.py) --HDMI 1280 x 720--> monitor
 MAX44009 --+                 every 2 s: T, RH, lux; 320 x 180 framebuffer, 16 colours, each pixel 4 x 4
```

![the screen](doc/hdmi_screen.png)

(The screen as the RTL simulation's HDMI signals show it, decoded: section 8. Below, a moment of the instruction-level
test, after a cold and humid reading and a bright light: the charts' columns on the right.)

![the screen in the test](doc/sensors_sim.png)

**What it is made of:** the hardware and the bitstream of the **HDMI clock project** (its video: a PLL for the
74 MHz pixel clock and the 370 MHz bit clock, a framebuffer in block RAM, a palette, three TMDS encoders and the
serializers; and the I2C port, the SDRAM, the caches, the flash boot of the MicroPython projects), **unchanged**;
the **sensor code** of the SHT40 + MAX44009 project (the SHT40's CRC and formulas, the MAX44009's read with a repeated
START, the tolerant I2C with `board.i2c_speed` and `board.i2c_lines`); and a **new application** that draws the
readings on the screen. No ESP32-C3 is needed.

## 1. Wiring

| Module | Where |
|---|---|
| **HDMI cable** | the board's **HDMI socket** (GPDI) → the monitor or TV (it must accept 1280 x 720 at 60 Hz: nearly all do) |
| SHT40 | **P5 row A**: column 1 3V3, column 2 GND, column 3 SCL (D6), column 4 SDA (D7) |
| **GY-49 (MAX44009)** | **in parallel with the SHT40**: VIN to 3V3, GND to GND, SCL to SCL, SDA to SDA (the same P5 pins); **A0 to GND** (address 0x4A; A0 to 3V3 gives 0x4B: both are looked for); INT not connected |
| USB-C | the iCELink: power, programming, the terminal (115200 baud) |

**Two sensors on one bus:** every I2C device has its own address (SHT40 0x44, MAX44009 0x4A), so they share the two
wires. Join the two modules' VIN, GND, SCL and SDA (e.g. with a small breadboard, or two wires on each P5 pin) and run
one cable to P5. Both modules usually carry pull-up resistors on SCL and SDA; two sets in parallel (about 5 kΩ) are
fine. Power the GY-49 with **3.3 V** (the MAX44009 takes 1.7 to 3.6 V). Long wires: section 4c.

Check at the prompt (Ctrl-C): `[hex(a) for a in range(8, 0x78) if board.i2c_write(a, b"")]` must give
`['0x44', '0x4a']`.

The LCD of the earlier projects is not needed (its port is still in the hardware, unused).

## 2. Programming

```bash
icesprog fpga/icesugar_pro_micropython.bin
```

`fpga/icesugar_pro_micropython.bin` is the bitstream (with the video) and, at 1 MiB, this MicroPython image. After
programming, the board starts by itself: the terminal shows (the values are an example)

```
iCESugar-Pro RV32IMF boot ROM: SDRAM ok (32 MiB address lines, 64 KiB data); flash 192624 bytes, checksum ok; starting MicroPython
MicroPython 1.24.1 on the iCESugar-Pro (RV32IMF (Chisel, 5-stage pipeline, FPU)), heap 1024 KiB in the SDRAM
SHT40 + MAX44009 every 2 s on the HDMI screen (1280 x 720) and here; Ctrl-C for the REPL
#1  0:00:00  T = 23.45 C  RH = 41.27 %  L = 411.84 lx
#2  0:00:02  T = 23.45 C  RH = 41.27 %  L = 411.84 lx
```

## 3. What you see

**The screen** (320 x 180 pixels, each a 4 x 4 square of the 1280 x 720 picture):

- a title bar: "Environment", "SHT40 + MAX44009";
- three cards, **Temperature** (orange, °C), **Humidity** (cyan, % RH), **Light** (yellow, lux), each with:
  - **the value** in large digits (16 x 32 pixels a character: 64 x 128 on the screen): two decimals; the light
    above 1000 lux in whole lux (up to 188000);
  - **a chart of the last 96 readings** (one column each, the newest on the right): the columns scaled to the
    readings' range, which is at least 1 °C, 2 % RH or 10 lux wide (so the noise of a steady value stays small); a
    gap where a sensor did not answer;
  - **the range** of those readings (`21.0..23.5`);
- **the status line**: the reading's number and the time since the start, and `sensors ok` (green), or what failed
  (red): `no SHT40`, `no light`, `SHT40 CRC error`, `light over` (above the MAX44009's range). The value of a
  sensor that failed shows `--.--` in grey; the other one goes on.

**The LED:** green after a good reading, red when a sensor failed.

Each reading is drawn **in a copy of the framebuffer** (`board.hdmi_hold(True)`), then, in the vertical blank
(`board.hdmi_vsync()`), only the words that changed are written to the video (`board.hdmi_hold(False)`): the
screen never shows a half-drawn reading (e.g. a new temperature with the old status line).

**The terminal:** one line a reading, with the reason when a sensor fails:

```
#5  0:00:08  T = -- C  RH = -- %  L = 411.84 lx  (SHT40: SHT40 did not answer)
```

**Another period:** Ctrl-C, then `app.run(10)` (every 10 s: the charts then cover 16 minutes).

## 4. The program

**`micropython/app.py`** (Python): `read()` (the SHT40: command 0xFD, 6 bytes, CRC-8 of each half, the datasheet's
formulas; the humidity limited to 0..100 %), `read_lux()` (the MAX44009, section 4b), `screen()` (the fixed parts),
`show()` (a reading: the values, the charts, the status, held and shown in the vertical blank), `run(period=2)` (the
loop: the readings on time, every `period` seconds from the start, whatever the drawing takes).

**At the prompt** (Ctrl-C):

```
>>> app.read()
(23.44981, 41.26967)
>>> app.read_lux()
411.84
>>> board.hdmi_text(8, 162, 'Hello RV32IMF', 1, 1, 0)       # x, y, text, scale, colour 1 (white), background 0
112
>>> app.run()                                              # the readings again
```

**The `board` module** (`micropython/modboard.c`, in C):

| Function | |
|---|---|
| `board.led(c)` | RGB LED, bits 2:0 = blue, green, red |
| `board.sleep_ms(n)`, `board.ticks_ms()`, `board.ticks_us()` | time (the CLINT's 1 MHz counter); `sleep_ms` notices Ctrl-C |
| `board.i2c_write(addr, data)` | START, address, bytes, STOP; `True` if all acknowledged (`b''`: is the device there?) |
| `board.i2c_read(addr, n)` | n bytes, or `None` if the address is not acknowledged |
| `board.i2c_rd(addr, wdata, n, stop=True)` | START, address, wdata (e.g. a register number), repeated START, n bytes read, STOP (or none with `stop=False`) |
| `board.i2c_speed(khz)` | the I2C clock, about khz kHz (1 to 100; default 25, about 23 kHz); returns the half period in µs |
| `board.i2c_lines()` | (SCL level, SDA level, SCL rise time ns, SDA rise time ns), both lines released: for long wires |
| `board.hdmi_init()` | default palette (the 16 EGA colours), the framebuffer cleared, the picture on |
| `board.hdmi_palette(i[, rgb])` | colour `i` (0..15) as `0xRRGGBB`: set or read |
| `board.hdmi_fill(x, y, w, h, c)` | a rectangle (clipped to 320 x 180) |
| `board.hdmi_pixel(x, y[, c])` | set or read a pixel |
| `board.hdmi_text(x, y, s, scale=1, fg=15, bg=0)` | the 8 x 16 font times `scale` (1..8); `bg=-1`: transparent; `'\x7f'` the degree sign; returns the next x |
| `board.hdmi_hold(on)` | `True`: draw only in the copy; `False`: the changes to the screen at once |
| `board.hdmi_vsync()` | waits for the next vertical blank (at most 50 ms); returns the frame count |
| `board.hdmi_info()` | (320, 180, 1280, 720, frames shown since reset) |

(The LCD and UART1 functions of the earlier projects are there too: `board.lcd_*`, `board.esp_send`, `board.esp_read`.)

## 4b. The MAX44009: how it is read

The chip measures by itself every 800 ms, with an automatic range (no set-up needed). The result is in two
registers: **0x03** holds the exponent (bits 7:4) and the high half of the mantissa (bits 3:0), **0x04** the low half
(bits 3:0); **lux = 2^exponent × mantissa × 0.045** (from 0.045 to 188,006 lux, in steps of 0.2 % or better above
about 12 lux).

**Why a new `board` function:** if a new measurement lands between the reading of 0x03 and of 0x04, the two halves
come from two different measurements. The datasheet asks for the two registers to be read **with a repeated START
and no STOP in between**: then the chip does not update them. `board.i2c_read`/`i2c_write` always end with a STOP,
so `board.i2c_rd(addr, wdata, n, stop=True)` was added: START, the register number, repeated START, read; with
`stop=False` it leaves the bus without a STOP, and the next transfer starts with a repeated START. `app.read_lux()`:

```
hi = board.i2c_rd(0x4a, b"\x03", 1, False)      # register 0x03, no STOP
lo = board.i2c_rd(0x4a, b"\x04", 1)             # repeated START, register 0x04, STOP
lux = (1 << (hi[0] >> 4)) * (((hi[0] & 15) << 4) | (lo[0] & 15)) * 0.045
```

The test shows what the repeated START prevents: with a model that takes a new measurement at every STOP, switching
between 321.12 and 9861.12 lux, the app reads only those two values, while the same two reads with a STOP in between
give 308.16 lux, the high byte of one with the low byte of the other (section 8).

At the prompt: `app.read_lux()`; `board.i2c_rd(0x4a, b"\x02", 1)` reads the configuration register (0x03 after power-up).

## 4c. The sensors on longer wires

If the sensor works plugged into P5 but not on wires, check in this order (at the prompt, after Ctrl-C):

1. **Power at the sensor:** a steady 3.3 V between its VIN and GND pins. 0 V or an unsteady value: a wire or contact
   does not connect (Dupont wires and crimps often fail), or it is on another pin. Any 3V3 / GND pin of the board
   will do, e.g. P2 column 6 (3V3) and column 5 (GND).
2. **The scan:** `[hex(a) for a in range(8, 0x78) if board.i2c_write(a, b"")]` must give `['0x44', '0x4a']`. `[]`: SCL and SDA
   swapped, the other row of P5, or a broken signal wire. Every address: SDA held low.
3. **The lines:** `board.i2c_lines()` gives (1, 1, SCL rise ns, SDA rise ns). Compare with the sensor plugged in
   directly. A rise time of several µs: the pull-ups are too weak for the wire's capacitance (add 4.7 kΩ from SCL and
   from SDA to 3V3 at the sensor). 0 for a level: that line is held low.
4. **A slower bus:** `board.i2c_speed(2)`, then the scan and `app.read()` again (`board.i2c_speed(25)` is the
   default). If slow works and fast does not, the edges are too slow for the wire: keep the slow speed (it only
   makes a reading a little longer).
5. **If even 1–2 kHz fails** with good power and levels, it is ringing or crosstalk on the wires: the FPGA pulls SCL
   low within nanoseconds, a long wire rings, and the sensor counts one clock edge twice, which shifts every bit.
   Remedies, in order of effect: a **GND wire twisted with SCL** and **another twisted with SDA** (or a short
   shielded cable); a **100–330 Ω resistor in series** in SCL and in SDA at the FPGA end (it slows the edges); the
   pull-ups at the sensor end; wires as short as possible.

## 5. The hardware (the HDMI project's, unchanged)

### The video (`src/main/scala/rv32i/Hdmi.scala`, new)

```
            system clock 25 MHz                        |     pixel clock 74 MHz               | bit clock 370 MHz
 core --> registers 0x20000000 --> framebuffer RAM (write) | (read) --> palette --> 3 TMDS   --> | serializers --> ODDRX1F --> HDMI pins
                                    320x180x4 bit, 4 BRAM   |  timing 1650 x 750    encoders     |  10 bits, 2 a cycle    (p and inverted n)
```

| Part | What |
|---|---|
| **PLL** (`HdmiPll`, EHXPLLL) | from the 25 MHz oscillator: VCO 370 MHz; **CLKOP 370 MHz** (the bit clock: 10 bits a pixel, 2 a cycle with DDR outputs) and **CLKOS 74 MHz** (the pixel clock). 720p asks for 74.25 MHz: 74.0 is 0.34 % slow, 59.8 frames a second, normally accepted by monitors (section 8) |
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
| **UART1 to and from the ESP32** | `MpySoc.scala`, `Uart.scala` | (not used by this application) the FreeRTOS throw-wifi project's UART1 (`UartTx` and `UartRxFifo` with a 256-byte receive FIFO, 115200 baud) on registers 0x1000002C (UART1_TX), 0x10000030 (UART1_STATUS: bit 0 transmitter ready, bit 1 a byte waits, bit 2 a byte was lost) and 0x10000034 (UART1_RX); 0x20–0x28 are taken by the flash here. Pins `esp_tx` on P2 column 1, row A (F2), `esp_rx` on P2 column 2, row A (D1, pull-up) |

Memory map: 0x00000000 boot ROM, 0x02000000 CLINT, 0x10000000 I/O (LED, UART, LCD, I2C, flash, UART1),
**0x20000000 video**, 0x80000000 SDRAM.

**The bitstream** is the HDMI clock project's, byte for byte (`fpga/build/MpyTop.bit`; the sources in `src/` are the same). Its build (Yosys, nextpnr-ecp5 `--seed 4`, ecppack):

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

The flash file: bitstream 432,617 bytes, MicroPython image 192,640 bytes at 0x100000, 1,241,216 bytes in all.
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
Toolchain: clang and ld.lld with the RISC-V target. For a quick try, functions can also be typed at the prompt.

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

1. **The whole system in the instruction-level simulator** (`tools/mpy_check.py`, **pass**): the boot ROM, the flash
   image and MicroPython run in `tools/mpysim.py` with models of the SHT40 and the MAX44009 on one I2C bus (bit by
   bit, as the pins see them) and of the video registers (`tools/videomodel.py`). The screen is read back from the
   framebuffer (the characters recognised from the font, the colours, the chart columns counted):
   - **boot:** the SDRAM test, the image check, MicroPython, the application by itself; the title, the cards' titles
     and units, the palette, the picture on;
   - **readings 2 s apart** with the models' values, the same digits on the terminal and on the screen, each value
     in its card's colour, the status `#n  h:mm:ss ... sensors ok` in green; the charts: one column a reading,
     1 degree warmer gives the lowest and the highest column, a steady humidity a middle one;
   - **new values:** -5.50 °C, 101 % shown as 100.00, a bright light of 54,190 lux in whole lux;
   - **a sensor unplugged:** the SHT40 (`--.--` in grey for T and RH, `no SHT40` in red, the LED red, a gap in two
     charts, the light still read), then back; then the MAX44009 the same (`no light`);
   - **never half drawn:** every state of the screen that stayed for a moment (8 seen) showed the values of one
     reading only;
   - **the REPL** after Ctrl-C: `app.read()`, the I2C lines and a 2 kHz bus, `help()`, `app.read_lux()`, and **the
     MAX44009's torn read**: with a model that takes a new measurement at every STOP (321.12 and 9861.12 lux in
     turn), the app reads only those two values, while the two registers read with a STOP in between give 308.16;
     `board.hdmi_text` on the screen, `board.hdmi_info()`, `gc`, a function typed at the prompt;
   - **Ctrl-D:** soft reset, the application again, the charts started anew;
   - **boot errors:** no image, a corrupted image, an SDRAM address line stuck: the boot ROM's message each time.

   ```
   #3 at 0:00:04  T = -5.5  RH = 100.0  L = 54190.08   screen: -5.50 100.00 54190 | '#3  0:00:04   sensors ok'
   #5  0:00:08  T = -- C  RH = -- %  L = 411.84 lx  (SHT40: SHT40 did not answer)
     screen: --.-- --.-- 411.84 | '#5  0:00:08   no SHT40' (red), LED red
   charts (the last 8 columns): T [34, 36, 1, 34, 0, 31, 31, 31], RH [1, 1, 36, 4, 0, 9, 9, 9], light [1, 1, 36, 1, 1, 1, 0, 1]
   8 states of the screen seen, each one reading's values (0 mixed)
   PASS
   ```

   One fault found on the way, in the test: it expected the light value set in the model (412.2 lux) instead of
   what the MAX44009 can give for it (411.84: its 8-bit mantissa); the screen and the terminal were right.

   ```bash
   SCREEN_PNG=screen.png python3 tools/mpy_check.py boot/boot.hex fpga/icesugar_pro_micropython.bin
   ```

2. **The whole system as hardware, to the HDMI words** (`hwsim/` and `tools/hdmi_decode.py`, **pass**): the Verilog
   of the system (core, SDRAM controller and caches against an SDRAM model, flash, I2C, the video) compiled with
   CXXRTL, with **an SHT40 and a MAX44009 model on the I2C pins** (23.45 °C, 41.27 %, 412.2 lux) and the 74 MHz pixel
   clock interleaved with the system clock at their real rates. MicroPython boots from the flash file, the
   application reads both sensors (through the real I2C port, bit by bit), and when the terminal shows reading #2,
   the three TMDS words are recorded at every pixel clock for 2 frames (90 million system cycles in all). The
   decoder plays the monitor:

   ```
   lines: 1537 HSYNC pulses, period [1650] clocks, width [40]
   VSYNC at clock 1196255, 8250 clocks wide (5.0 lines)
   picture: 720 lines of 1280 clocks; the first starts 41250 clocks after VSYNC begins (25 lines), 260 after HSYNC
   DC balance: largest running disparity per lane (blue, green, red): [8, 8, 8]
   framebuffer: 320 x 180 blocks of 4 x 4 pixels, 0 not of one colour
   the screen reads: Temperature | Humidity | Light; values 23.45 | 41.27 | 411.84; units °C | % RH | lux;
     status '#1  0:00:00                 sensors ok'
   PASS
   ```

   `doc/hdmi_screen.png` is that decoded frame (reading #1: the recording starts while #2 is being printed, before
   it is drawn).

   ```bash
   make -C hwsim YOWASP=1 build/hwsim
   ```

   ```bash
   HDMI_FRAMES=2.05 hwsim/build/hwsim fpga/icesugar_pro_micropython.bin 2000000000
   ```

   ```bash
   python3 tools/hdmi_decode.py hwsim/build/hdmi.dump screen.png
   ```

3. **The TMDS encoder** (from the HDMI project, same hardware) (`HdmiSpec`, **pass**): the Chisel encoder against a reference written from the DVI 1.0
   specification (its flow chart, step by step), 20,000 cycles of random pixels, runs of 0, 255, 0x55 and blanking
   with all four control codes: every 10-bit word equals the reference's, decodes back to the pixel (as a monitor
   decodes it), and the running disparity stays within ±8.

4. **The serializer** (`HdmiSpec`, **pass**): the 370 MHz part, without the ODDRX1Fs (the simulator cannot run them;
   the test reads the two bits that go into each): random words changing every 5th cycle with the pixel toggle, the
   pixel clock started at each of the 5 possible phases against the serializer's reset. The four bit streams, cut
   every 10 bits where the clock lane rises, give the words in order, the same pixel on every lane, the clock lane
   always 1111100000 (bit order as sent). **This found a fault**: the clock lane rotated freely from reset, so the words were
   8 bits off its edge (and the offset depended on the start). It now resynchronizes like the data lanes.

   ```bash
   sbt "testOnly rv32i.HdmiSpec"
   ```

5. **The hardware build** (the HDMI project's) (nextpnr-ecp5 timing analysis): **all three clocks pass** (seed 4): system 26.38 MHz (needs 25), pixel 97.28 MHz (needs 74), bit clock 407.17 MHz
   (needs 370). The first build failed the two video clocks (49.6 and 231.5 MHz): the pixel path went from the
   block RAM through the nibble select and the palette to the encoder in one cycle, and the serializer's one load
   signal crossed the chip. Now: registers between the RAM, the nibble and the palette, the encoder in 3 stages,
   one 5-cycle ring per lane next to its shift register, an output register beside each pin. The paths between the
   pixel and bit clocks are not analysed by nextpnr (it treats the clocks as unrelated); they are designed for 4
   bit-clock cycles (10.8 ns) of setup, as the serializer test checks logically.

6. The tests of the earlier MicroPython projects (the core with memory waits, the SDRAM controller and caches, the
   cycle-by-cycle system test) were not rerun: the hardware is the HDMI project's, unchanged.

**Not done / to know before trying it:**

- **Not yet tried on the board.** (The sensor code is that of the SHT40 + MAX44009 project.) The simulations check the logic up to the words that go into the output
  registers; what happens after (the ODDRX1Fs, the pins, the cable) cannot be simulated here.
- **740 Mbit/s on single-ended pins.** The board drives each HDMI pair with two LVCMOS33 outputs (it has no
  differential output buffers on those balls), as LiteX's board support does; LiteX shows 640 x 480 (250 Mbit/s) on
  this board. 720p needs 742.5 Mbit/s a lane, beyond what the LVCMOS33 datasheet figures promise. Others run 720p
  this way on ECP5 boards with the same wiring (the ULX3S), and many monitors accept it, but it is not guaranteed.
  **If the screen stays black or the picture flickers, build the 640 x 480 version** (section 5): same program,
  the picture smaller in the middle of the screen.
- The pixel clock is 74.0 MHz instead of 74.25 (59.8 Hz, 0.34 % slow): monitors normally accept such an offset (the
  usual tolerance is ±0.5 %), but a TV with a strict HDMI receiver may not.
- The HDMI is DVI (no audio, no InfoFrames): every HDMI monitor and TV accepts it.


## 9. Files

| Path | Contents |
|---|---|
| `micropython/app.py` | **the application**: the sensors, the screen, the loop |
| `micropython/modboard.c` | the `board` module: I2C (with `i2c_rd`, `i2c_speed`, `i2c_lines`), **`hdmi_*`**, LCD, UART1, time, LED |
| `micropython/` | the rest of the MicroPython port: `main.c` (start-up, `help()`), `mpconfigport.h`, `link.ld`, `Makefile`, `font8x16.h`, ... |
| `src/main/scala/rv32i/Hdmi.scala` | the video: timing, framebuffer RAM, palette, `TmdsEncoder`, `TmdsSerializer`, `HdmiPll` |
| `src/main/scala/rv32i/MpySoc.scala` | the MicroPython system (`MpySoC`, the video at 0x20000000), the top level (`MpyTop`), `EmitMpy` |
| `src/main/scala/rv32i/` | also the core, the SDRAM controller and caches, the FPU, the UARTs, the LCD, I2C and flash ports |
| `src/test/scala/rv32i/HdmiSpec.scala` | the TMDS encoder and the serializer |
| `boot/` | the boot ROM |
| `tools/mpy_check.py` | **the test of the whole system** in the instruction-level simulator: sensors, screen, REPL, boot errors |
| `tools/mpysim.py`, `tools/videomodel.py`, `tools/sht40model.py`, `tools/max44009model.py` | the simulator and its models (video, SHT40, MAX44009 on one I2C bus) |
| `tools/hdmi_decode.py` | the monitor for the RTL simulation: decodes the TMDS words, checks the 720p timing, writes the picture |
| `tools/headers.py`, `tools/mkimage.py` | the pin file, the flash image |
| `hwsim/` | **the whole system as hardware** (CXXRTL): `hwsim.cc` with SHT40 and MAX44009 models, the TMDS words recorded |
| `fpga/` | `Makefile`, `icesugar_pro.lpf`, **`icesugar_pro_micropython.bin`** (bitstream + MicroPython), `build/` |
| `doc/` | `hdmi_screen.png` (decoded from the RTL simulation), `sensors_sim.png` (from the instruction-level test) |
