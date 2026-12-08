# MicroPython on the RV32IMF core on the iCESugar-Pro: SHT40 + MAX44009 (GY-49) readings to ThingSpeak over an ESP32-C3

The RV32IMF 5-stage pipelined core (Chisel, single-precision FPU) runs **MicroPython 1.24.1** on the iCESugar-Pro.
MicroPython lives in the board's **32 MB SDRAM**. The application is a **Python script** (`micropython/app.py`): every
10 s it reads **two sensors on the same I2C bus** (header P5): the **SHT40** (temperature, humidity) and the
**MAX44009** on a **GY-49** module (ambient light, 0.045 to 188,000 lux). It shows the values on the **PMOD-LCD
0.96"** (P3) and on the terminal, and **sends each reading as one text line on UART1 to an ESP32-C3**, which sends it
over **WiFi** to the **ThingSpeak channel 1538804**: **field 1 the temperature, field 2 the humidity, field 3 the
light**. **Ctrl-C** gives you the MicroPython prompt (`>>>`).

This is the MicroPython ThingSpeak project with the light sensor added. **The hardware and the bitstream are the
same**: I2C is made in software, so a second device on the bus needs only Python code (and one new `board`
function for the MAX44009's way of reading, section 4b). The MicroPython image and the ESP32-C3 program are new.

```
 SHT40    --+
            +--I2C--> iCESugar-Pro (RV32IMF + MicroPython) --UART1--> ESP32-C3 --WiFi "PhoneAP"--> api.thingspeak.com
 MAX44009 --+  (P5)     app.py: T, RH, lux, LCD on P3        (P2 col 1)  MicroPython            (HTTP, fields 1, 2, 3)
```

```
 power-up / reset
   boot ROM (4 KiB, in the FPGA) --tests--> SDRAM 32 MiB          (prints the result on the terminal)
   boot ROM --reads--> SPI flash at 1 MiB: MicroPython image (187 KB, checksum) --copies--> SDRAM 0x80000000
   jumps to MicroPython (in the SDRAM, through 8 KiB instruction + 8 KiB data caches)
     -> app.py: SHT40 every 10 s -> LCD + terminal + UART1 to the ESP32-C3 -> ThingSpeak     Ctrl-C -> >>> REPL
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
| **GY-49 (MAX44009)** | **in parallel with the SHT40**: VIN to 3V3, GND to GND, SCL to SCL, SDA to SDA (the same P5 pins); **A0 to GND** (address 0x4A; A0 to 3V3 gives 0x4B: both are looked for); INT not connected |
| PMOD-LCD 0.96 | **P3**, right half, the module's signal row on row B (placement 4) |
| FPGA UART1 TX: **P2 column 1, row A (F2)** | **ESP32-C3 GPIO1** (its UART1 RX) |
| **P2 column 5 (GND)** | **ESP32-C3 GND** (a common ground is needed for the serial line) |
| USB-C | the iCELink: power, programming, the terminal |

As in the FreeRTOS MQTT project: the ESP32-C3 takes its power from its own USB cable; its GPIO0 (UART1 TX) stays
unconnected (the FPGA does not listen); both boards run at 3.3 V, so the wire goes straight across.

**Two sensors on one bus:** every I2C device has its own address (SHT40 0x44, MAX44009 0x4A), so they share the two
wires. Join the two modules' VIN, GND, SCL and SDA (e.g. with a small breadboard, or two wires on each P5 pin) and run
one cable to P5. Both modules usually carry pull-up resistors on SCL and SDA; two sets in parallel (about 5 kΩ) are
fine. Power the GY-49 with **3.3 V** (the MAX44009 takes 1.7 to 3.6 V). Long wires: section 4c.

Check at the prompt (Ctrl-C): `[hex(a) for a in range(8, 0x78) if board.i2c_write(a, b"")]` must give
`['0x44', '0x4a']`.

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

The file is 1.2 MB instead of the usual 0.4 MB. This version has a new bitstream (UART1): program this file, not
the one of the previous MicroPython projects. If your iCELink refuses a file larger than the bitstream, tell me:
the image can also be written on its own at offset 0x100000 with a flash tool that supports offsets.

## 2b. The ESP32-C3, the phone and ThingSpeak

1. **Phone:** turn on its access point, named **PhoneAP**, password **smartcomputerlab**, with internet access
   (mobile data), as for the MQTT project.
2. **ESP32-C3** (MicroPython on it): copy the program and reset the board. **This program is new** (the MQTT one
   does not talk to ThingSpeak).

   ```bash
   mpremote cp esp32c3_micropython/main.py :main.py
   ```

   ```bash
   mpremote reset
   ```

   Its REPL (`mpremote` or Thonny) shows:

   ```
   SHT40 + MAX44009 -> ThingSpeak channel 1538804 (field 1 temperature, field 2 humidity, field 3 light), at most one update every 16 s
   Watch: https://thingspeak.com/channels/1538804
   FPGA: HELLO SHT40 MAX44009
   FPGA: ENV 1 0 23.45 41.27 321.12
   WiFi: connecting to PhoneAP (txpower 8.5 dBm) ...
   WiFi: connected, address 192.168.43.20
   ThingSpeak: reading #1 (field1=23.45, field2=41.27, field3=321.12) is entry 1 (1 updates sent)
   FPGA: ENV 2 10 23.45 41.27 321.12
   FPGA: ENV 3 20 23.45 41.27 321.12
     (reading #2 not sent: replaced by #3, ThingSpeak's interval)
   ThingSpeak: reading #3 (field1=23.45, field2=41.27, field3=321.12) is entry 2 (2 updates sent)
   ```

   (The entry numbers are ThingSpeak's: they continue from what the channel already holds.)

3. **Enable Field 3 in the channel** (once): on thingspeak.com, the channel, **Channel Settings**, tick **Field 3**,
   name it (e.g. "Light (lux)"), **Save Channel**. Without it ThingSpeak accepts the updates but drops field 3.
4. **Watch the data:** open the channel's page, **https://thingspeak.com/channels/1538804** (Private View if you are
   logged in, Public View if you made the channel public), with the charts of Fields 1, 2 and 3.

**How the updates are sent:**

| | |
|---|---|
| Request | `GET http://api.thingspeak.com/update?api_key=YOX31M0EDKO0JATK&field1=23.45&field2=41.27&field3=321.12` (HTTP/1.0, port 80) |
| Values | the board's own digits, as the station printed them (2 decimals) |
| Answer | the number of the new entry, or `0` if ThingSpeak refused the update |
| Pacing | **a free ThingSpeak channel takes at most one update every 15 s**, and the station measures every 10 s: the ESP32-C3 sends at most one update every 16 s, always the newest reading. At a reading every 10 s that is **one point every 20 s** on the charts; the readings in between are on the terminal and the LCD |
| Failures | no WiFi, no answer, an HTTP error or the answer `0`: printed, and tried again 16 s later with the newest reading. Nothing is lost but intermediate points |
| A sensor failed | its values come as `-` (`ENV 9 80 - - 321.12`) and are left out of the update: here only field 3 is sent, and ThingSpeak leaves fields 1 and 2 empty in that entry. If both failed, nothing is sent |

Settings at the top of `main.py`: `WIFI_SSID`, `WIFI_PASS`, `TX_POWER` (8.5 dBm, as your board needs),
`TS_WRITE_KEY`, `TS_CHANNEL`, `MIN_INTERVAL_MS` (16000; a paid ThingSpeak licence allows 1 s: then the station's 10 s
would be the limit).

**The write key:** it is in `main.py` and goes over plain HTTP (ThingSpeak accepts both HTTP and HTTPS; plain HTTP
keeps the ESP32-C3 program simple). Anybody who gets the key can write into the channel, not read it or change its
settings. If the project files are shared, ThingSpeak can give a new key: Channel, API Keys, Generate New Write API
Key, then put it into `main.py`.

## 3. What you see

Terminal at **115200 baud** (`picocom -b 115200 /dev/ttyACM0`):

```
iCESugar-Pro RV32IMF boot ROM: SDRAM ok (32 MiB address lines, 64 KiB data); flash 186652 bytes, checksum ok; starting MicroPython

MicroPython 1.24.1 on the iCESugar-Pro (RV32IMF (Chisel, 5-stage pipeline, FPU)), heap 1024 KiB in the SDRAM
SHT40 + MAX44009 every 10 s on the LCD, here and to the ESP32-C3 (ThingSpeak); Ctrl-C for the REPL
#1  0:00:00  T = 23.45 C  RH = 41.27 %  L = 321.12 lx
#2  0:00:10  T = 23.45 C  RH = 41.27 %  L = 321.12 lx
```

If a sensor does not answer, the others still work; the line says which and why, its values show as `--`, and the
LCD's status line names it in red (`no SHT40`, `no light`):

```
#4  0:00:30  T = -- C  RH = -- %  L = 321.12 lx  (SHT40: SHT40 did not answer)
#6  0:00:50  T = 21.00 C  RH = 55.50 %  L = -- lx  (MAX44009: no MAX44009 (GY-49) on P5)
```

![the LCD](doc/lcd_sht40_max44009.png)

The LCD: the temperature large, the humidity (%) and the light (lx) below. The status line ends with **cloud** after a
good reading (the line went to the ESP32-C3; the FPGA cannot see whether
the ESP32-C3 sent it on: its REPL and the channel's page tell).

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
>>> app.read_lux()                      # the MAX44009: lux
321.12
>>> app.esp('ENV 99 0 12.34 56.78 9.99')    # a line of your own to the ESP32-C3: sent to ThingSpeak as reading #99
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
| `board.i2c_rd(addr, wdata, n, stop=True)` | **new:** START, address, wdata (e.g. a register number), repeated START, n bytes read, STOP (or none with `stop=False`); the bytes, or `None` |
| `board.i2c_speed(khz)` | the I2C clock, about khz kHz (1 to 100; default 25, about 23 kHz); returns the half period in µs |
| `board.i2c_lines()` | (SCL level, SDA level, SCL rise time ns, SDA rise time ns), both lines released: for long wires |
| `board.lcd_init(place=3, turn=0)` | start the LCD (placement 4) |
| `board.lcd_fill(x, y, w, h, colour)` | a rectangle, RGB565 |
| `board.lcd_text(x, y, text, scale=1, fg=0xffff, bg=0)` | 8 x 16 font, scale 1 to 4; `'\x7f'` is the degree sign |
| `board.esp_send(data)` | the bytes out on UART1 to the ESP32-C3 (115200 baud); `app.esp(text)` adds the line end |

The I2C is the slow, tolerant version of the SHT40 projects (about 23 kHz, 2 µs hold, 4 mA pins). **The SHT40 logic
itself is in Python** (`app.py`): the address search (0x44 to 0x46), the 0xFD measurement, the CRC-8 check, the
formulas, the screen layout, the 10 s loop.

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
give 10275.84 or 308.16 lux (depending on the order), the high byte of one with the low byte of the other
(section 8).

At the prompt: `app.read_lux()`; `board.i2c_rd(0x4a, b"\x02", 1)` reads the configuration register (0x03 after power-up).

## 4c. The sensors on longer wires

If the sensor works plugged into P5 but not on wires, check in this order (at the prompt, after Ctrl-C):

1. **Power at the sensor:** a steady 3.3 V between its VIN and GND pins. 0 V or an unsteady value: a wire or contact
   does not connect (Dupont wires and crimps often fail), or it is on another pin. Any 3V3 / GND pin of the board
   will do, e.g. P2 column 6 (3V3) and column 5 (GND).
2. **The scan:** `[hex(a) for a in range(8, 0x78) if board.i2c_write(a, b"")]` must give `['0x44']`. `[]`: SCL and SDA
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
| **UART1 to the ESP32-C3** | `MpySoc.scala` | **new here:** the FreeRTOS MQTT project's transmit-only UART1 (`UartTx`, 115200 baud) on registers 0x1000002C (UART1_TX) and 0x10000030 (UART1_STATUS, bit 0 ready); 0x20–0x28 are taken by the flash here. Pin `esp_tx` on P2 column 1, row A (F2) |

Memory map: 0x00000000 boot ROM, 0x02000000 CLINT, 0x10000000 I/O (LED, UART, LCD, I2C, flash, UART1), 0x80000000 SDRAM.
MicroPython: code and data from 0x80000000, then 1 MiB heap and 64 KiB stack (`micropython/link.ld`).

**Last build** (Yosys, nextpnr-ecp5 `--seed 4`, ecppack):

| Resource | Used | Of |
|---|---|---|
| LUT4 | 15,623 (64 %) | 24,288 |
| Flip-flops | 4,339 (18 %) | 24,288 |
| DP16KD block RAM | 13 (both caches, the boot ROM twice) | 56 |
| MULT18X18D | 4 | 28 |
| I/O pins | 67 (39 for the SDRAM, 3 for the flash, 1 for UART1) | 197 |

Maximum frequency **25.52 MHz**, constraint 25 MHz: **pass** (2.1 %, a thin margin: nextpnr's worst-case
estimate; the FreeRTOS MQTT build had 3.6 %). Eight seeds tried: 4 and 3 pass (25.52, 25.44 MHz); 1, 2, 5, 6, 7, 8
fail (23.41 to 24.98 MHz). The margin depends on the placement: if a change makes the build fail timing, try other
seeds (`make -C fpga SEED=3`).
The flash file: bitstream 369,760 bytes, MicroPython image 183,044 bytes at 0x100000, 1,231,620 bytes in all.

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

1. **MicroPython on the whole system, instruction by instruction** (`tools/mpy_check.py`, **pass**).
   `tools/mpysim.py` simulates the RV32IMF instruction by instruction with the system's memory map:
   - the boot ROM (`boot.hex`);
   - 32 MiB of SDRAM;
   - a model of the SPI flash holding the combined file;
   - the UART with its FIFO;
   - the LCD model, and **the SHT40 and MAX44009 models on the same I2C bus** (`tools/sht40model.py`,
     `tools/max44009model.py`: each follows the two lines bit by bit; the bus joins them as open drain does);
   - UART1, whose bytes are collected.

   It starts at the boot ROM, exactly like the board:
   - **boot:** the SDRAM test, the image read from the flash, checksum ok, MicroPython's banner (1 MiB heap), the
     application starting by itself, `HELLO SHT40 MAX44009` on UART1;
   - **readings every 10 s:** T, RH and the light on the terminal match the models (the SHT40 formulas; the
     MAX44009's lux = 2^e × m × 0.045), the LCD (read back from the model's pixels) shows the same digits, and UART1
     carries `ENV 1 0 23.45 41.27 321.12`; a negative temperature, humidity above 100 % shown as 100.00;
   - **the SHT40 unplugged:** `T = -- C  RH = -- %  L = 321.12 lx  (SHT40: SHT40 did not answer)`, `--.--` and a red
     "no SHT40" on the LCD, the light still shown, red LED, `ENV 4 30 - - 321.12` on UART1; plugged in again: back;
   - **the MAX44009 unplugged:** `L = -- lx  (MAX44009: MAX44009 did not answer)`, "no light", `ENV 6 51 21.00 55.50 -`;
     plugged in again with a bright light: `L = 54190.08 lx`;
   - **Ctrl-C:** `KeyboardInterrupt`, then the `>>>` prompt;
   - **the MAX44009 read the datasheet's way:** with the model taking a new measurement at every STOP, alternating
     between 321.12 and 9861.12 lux, eight `app.read_lux()` give only those two values, while the same two registers
     read with a STOP in between give 308.16 (or 10275.84), a torn value (so the trap works, and the app does not fall into it);
   - **the REPL:** `app.read()`, `app.read_lux()`, integer and float arithmetic, `math`, a list comprehension, `help()`, drawing on
     the LCD with `board.lcd_text`, `gc.mem_free()`, `board.i2c_lines()` and a reading at 2 kHz with `board.i2c_speed(2)`, a recursive function typed at the prompt (`f(12)` =
     479001600);
   - **Ctrl-D:** soft reset, and the application starts again with the new values (a second `HELLO SHT40 MAX44009`);
   - `app.esp()` at the prompt: its line on UART1;
   - **boot errors:** a flash with no image, an image with one flipped bit (checksum), and an SDRAM with an address
     line stuck at 0. Each is reported by the boot ROM, the red LED blinks, and MicroPython does not start;
   - no byte typed on the terminal was lost.

   **This test found a real bug in the boot ROM.** Its SDRAM address test wrote `0xa5a50000 | k` at word `k`. For
   some powers of two that bit was already set in 0xa5a5…, so the value equalled word 0's, and the test could not
   see a broken address line there (it reported "SDRAM ok" with address bit 20 stuck). Now `0xa5a50000 ^ k`. A
   stuck-at-0 fault on each of the 23 address bits (byte address bits 2 to 24) was then tried one by one: every
   one is reported.

   ```bash
   python3 tools/mpy_check.py boot/boot.hex <flash file>
   ```

1b. **The whole chain to ThingSpeak** (`tools/thingspeak_check.py`, **pass**): the boot ROM and the flash file run in
   `tools/mpysim.py`; the UART1 output goes to **the ESP32-C3 program, unchanged**, run on the PC (stand-ins replace
   only the board modules `machine` and `network`); the name `api.thingspeak.com` leads to a **strict local stand-in
   for ThingSpeak** written in the test, which checks every request and answers `0` to an update that comes too soon,
   as ThingSpeak does. **Nothing is sent to the real ThingSpeak.** The station measures every 10 s of board time,
   about 80 s of the simulator's time, so the test's minimum interval is 130 s (the program's 131 s), as ThingSpeak's
   15 s (16 s) is to 10 s: readings must be skipped. Result:
   - WiFi: txpower 8.5 dBm, then `PhoneAP` / `smartcomputerlab`;
   - every request: `GET /update?api_key=YOX31M0EDKO0JATK&field1=..&field2=..&field3=..` (the fields the reading
     has, nothing else), with
     `Host: api.thingspeak.com`; the only name looked up is api.thingspeak.com, port 80;
   - 9 readings from the station in 12 minutes, 7 requests, **4 updates accepted** (#1, #6, #8 and #9, the last
     one `-3.07` / `87.50` / `12349.44`), **5 readings skipped** because a newer one came before the next allowed
     update;
   - three failures injected by the stand-in, one after the other: an HTTP 500, the answer `0`, a connection
     closed without an answer. Each time the program said so, waited the interval and tried again with the newest
     reading; the next update was accepted;
   - **the SHT40 unplugged in the model:** `ENV 8 71 - - 321.12` was sent as `field3=321.12` alone, and accepted;
   - no update came sooner than the interval after the last one; every accepted update carried the newest reading
     the station had sent by then, with its exact digits (also `-3.07`, `87.50`), in order, none twice.

   ```bash
   python3 tools/thingspeak_check.py boot/boot.hex <flash file>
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
   UART decoder, **an SHT40 model on the open-drain I2C lines** (23.45 °C, 41.27 %) and **a decoder on the UART1
   pin** that prints each line the ESP32-C3 would get. It runs everything the board runs: the boot ROM's full 64 KiB
   SDRAM test, the flash copy, MicroPython, the application. **This is the test that found the cache bug of section 5**, which the board showed and the
   other simulations could not reach (the instruction-level one has no cache; `MpySocSpec`'s program is too short).
   (Run for the MQTT project, whose hardware and lines this project shares; the bitstream is the same.)
   **The MQTT version, in 45 million cycles (1.8 s of board time):** the boot messages, the banner, then on the
   UART1 pin `HELLO SHT40` and `SHT 1 0 23.45 41.27` (the SHT40 read through the hardware I2C port), and the
   terminal line `#1  0:00:00  T = 23.45 C  RH = 41.27 %`; no trap, no SDRAM timing error.

   ```bash
   make -C hwsim run          # or YOWASP=1 CXXRTL_INC=<yosys share>/include/backends/cxxrtl/runtime
   ```

6. **The hardware build:** synthesis, placement and routing complete; 25.52 MHz at 25 MHz; the bitstream carries
   the current boot ROM, the read-latency fix, the cache fix and UART1.

The tests of the previous MicroPython project (`SdramSpec`, the core tests with memory waits, the zero-wait
regression) were not rerun here: UART1 is the only hardware change, a separate transmitter on new registers.

**Not done:**
- **On the board so far:** the MicroPython SHT40 project (also on long wires), its LoRa and MQTT versions, and the
  throw and loan projects work. This ThingSpeak version uses the MQTT version's bitstream and UART1 line; its
  ESP32-C3 program is new, and it has not talked to the real ThingSpeak yet. The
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
| `micropython/` | **the MicroPython port**: `mpconfigport.h`, `main.c`, `modboard.c` (the `board` module), `uart_core.c`, `app.py` (**the application**: SHT40, MAX44009, LCD, the lines for the ESP32-C3), `link.ld`, `Makefile`, `include/`, `libextra.c`, `font8x16.h` |
| `src/test/scala/rv32i/SdramSpec.scala`, `SdramModel.scala` | the controller and caches against an SDRAM model that checks the datasheet timing |
| `src/test/scala/rv32i/MpySocSpec.scala` | the whole system cycle by cycle: boot ROM, flash, SDRAM, caches, a program run from the SDRAM |
| `src/test/scala/rv32i/CoreSim.scala` | the core tests' harness, with random memory waits (`MEM_WAITS=0.3`) |
| `tools/mpysim.py`, `tools/mpy_check.py` | the instruction-level simulator of the system, and **the MicroPython test** |
| `tools/mkimage.py` | the image header and the combined flash file |
| `tools/thingspeak_check.py` | **the chain test**: the system, the ESP32-C3 program and a strict ThingSpeak stand-in |
| `tools/max44009model.py` | the MAX44009 model (registers, repeated START, the torn-read trap) and `I2cBus`, two devices on one bus |
| `esp32c3_micropython/main.py` | **the ESP32-C3 program**: WiFi (PhoneAP), the ThingSpeak updates (channel 1538804, field 1 T, field 2 RH, field 3 light, at most one every 16 s) |
| `hwsim/` | **the whole system as hardware** (CXXRTL): `hwsim.cc` (SDRAM, flash, UART, UART1 and SHT40 models, trap report, signal trace), `Makefile`; the Verilog comes from `EmitSocSim` in `MpySoc.scala` |
| `fpga/` | `Makefile`, `icesugar_pro.lpf` (generated by `tools/headers.py`), **`icesugar_pro_micropython.bin`** (bitstream + MicroPython, for the flash), `build/` (`MpyTop.bit`, `MpyTop.v`, logs) |
| `program.hex`, `data.hex` | Stage 10 test program and data, for `MemorySpec` |
