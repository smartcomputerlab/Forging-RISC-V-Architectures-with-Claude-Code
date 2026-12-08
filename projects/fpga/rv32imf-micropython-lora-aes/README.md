# MicroPython on the RV32IMF core on the iCESugar-Pro: an SHT40 + MAX44009 LoRa station with AES-128 encrypted packets

The RV32IMF 5-stage pipelined core (Chisel, single-precision FPU) runs **MicroPython 1.24.1** on the iCESugar-Pro,
from the board's 32 MB SDRAM. Every 10 s the application (`micropython/app.py`) reads the **SHT40** (temperature,
humidity) and the **MAX44009** on a **GY-49** module (light), both on the I2C bus (P5), shows them on the
**PMOD-LCD 0.96"** (P3) and the terminal, and sends them through the **SX1278 LoRa modem** (P2) as **one binary packet
of 32 bytes, encrypted with AES-128**:

```
 plain  = struct.pack("<i16s3f", n, b"smartcomputerlab", lux, t, rh)     i: int32, 16s: 16 bytes, 3f: 3 x float32
 packet = cryptolib.aes(KEY, 1).encrypt(plain)                           AES-128, ECB: 2 blocks of 16 bytes = 32 bytes
```

```
 SHT40    --+                                                                    +-->  ESP32 + SX127x receiver
            +--I2C--> iCESugar-Pro (RV32IMF + MicroPython) --SPI--> SX1278 ~~~~~~~+     (receiver/main.py: decrypts,
 MAX44009 --+  (P5)    app.py: struct + AES-128 (cryptolib)   (P2)    433 MHz, SF7       unpacks, prints)
```

This is the MicroPython LoRa project with the light sensor of the ThingSpeak project and a new packet. **The
hardware and the bitstream are the LoRa project's**, unchanged: the struct packing and the encryption are software
(MicroPython's `struct`, and a small AES-128 in C added to the port, `cryptolib`, with the API of MicroPython's own
module, so the same Python code decrypts on an ESP32). A receiver program for an ESP32 with an SX127x is included
(`receiver/main.py`), and a decoder for the PC (`tools/lora_decode.py`).

## 1. Wiring

Only what the earlier projects used:

| Module | Where |
|---|---|
| SHT40 | **P5 row A**: column 1 3V3, column 2 GND, column 3 SCL (D6), column 4 SDA (D7) |
| **GY-49 (MAX44009)** | **in parallel with the SHT40**: VIN to 3V3, GND, SCL, SDA on the same P5 pins; **A0 to GND** (address 0x4A; 3V3: 0x4B); INT not connected |
| PMOD-LCD 0.96 | **P3**, right half, the module's signal row on row B (placement 4) |
| **SX1278 LoRa module** | **P2, left part**, as in the FreeRTOS LoRa project (below) |
| USB-C | the iCELink: power, programming, the terminal |

**The SX1278 (8 pins) on P2**, wired like a standard PMOD SPI port (Muse Lab's pin map, HDMI socket at the top):

```
   P2 column:   1      2      3      4      5     6
   row A:      NSS    MOSI   MISO   SCK    GND   3V3
   row B:      DIO0   RST     -      -     GND   3V3
```

| SX1278 pin | P2 | FPGA ball |
|---|---|---|
| NSS | column 1, row A | F2 |
| MOSI | column 2, row A | D1 |
| MISO | column 3, row A | C1 (pull-up on) |
| SCK | column 4, row A | B1 |
| DIO0 | column 1, row B | E1 (pull-down on) |
| RST | column 2, row B | C2 |
| GND | column 5 | |
| 3V3 | column 6 | |

- **The SX1278 is a 3.3 V part:** never 5 V.
- **Connect the antenna before transmitting:** +17 dBm without an antenna can damage the module's output stage.
- DIO0 is optional: without it, the driver reads TxDone from the modem's IRQ register.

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

The file is 1.2 MB instead of the usual 0.4 MB (the LoRa version needs a new bitstream too: program this file, not
the one of the previous MicroPython project). If your iCELink refuses a file larger than the bitstream, tell me:
the image can also be written on its own at offset 0x100000 with a flash tool that supports offsets.

## 3. What you see

Terminal at **115200 baud** (`picocom -b 115200 /dev/ttyACM0`):

```
SHT40 + MAX44009 every 10 s on the LCD, here and by LoRa (32-byte packets, AES-128); Ctrl-C for the REPL
LoRa: SX1278 found, 433.0 MHz SF7 125 kHz CR 4/5 sync 0x12 +17 dBm; packets "<i16s3f" (n, smartcomputerlab, lux, T, RH), AES-128 ECB
#1  0:00:00  T = 23.45 C  RH = 41.27 %  L = 321.12 lx
    LoRa: 8bd7dd00d1f2f407d56846052162a9eacfcbe0454e507b147df42ad56240458e  (sent in 74 ms)
#2  0:00:10  T = 23.45 C  RH = 41.27 %  L = 321.12 lx
    LoRa: 94ae9d8e84656cfd5e3ce2a04b09f05dcfcbe0454e507b147df42ad56240458e  (sent in 74 ms)
```

The second line of each reading is **the packet as it went on the air** (the 32 encrypted bytes in hex): handy to
check a receiver, or to decode on a PC:

```bash
python3 tools/lora_decode.py 8bd7dd00d1f2f407d56846052162a9eacfcbe0454e507b147df42ad56240458e
```

```
8bd7dd00...458e  ->  #1 smartcomputerlab: light 321.12 lx, T 23.45 C, RH 41.27 %
```

![the LCD](doc/lcd_lora_aes.png)

The status line ends with **LoRa AES** when the packet went out, **no LoRa** when it did not. A sensor that does not
answer: `--` on the terminal and the LCD (in red: `no SHT40`, `no light`), and **NaN** for its values in the packet;
the other sensor's values still go out. The LoRa module missing: the readings go on, `(no SX1278 found (check P2))`;
plugged in later, it is found at the next reading.

## 4. The packet and its encryption

**The 32 bytes before encryption** (`struct "<i16s3f"`, little-endian, no padding):

| Bytes | Format | Field |
|---|---|---|
| 0–3 | `i` int32 | the packet number: 1, 2, 3, ... (from 1 again after a restart) |
| 4–19 | `16s` | the station's name, `NAME = b"smartcomputerlab"` in `app.py` (zero bytes after a shorter name) |
| 20–23 | `f` float32 | luminosity, lux (NaN: the MAX44009 did not answer) |
| 24–27 | `f` float32 | temperature, °C (NaN: the SHT40 did not answer) |
| 28–31 | `f` float32 | relative humidity, % (NaN: the SHT40 did not answer) |

The order of the three floats is the one you asked for: luminosity, temperature, humidity. `"i16s3f"` without `<`
gives the same 32 bytes on the ESP32 and on this core (both little-endian, the int and the floats on 4-byte
boundaries); in C it is `struct __attribute__((packed)) { int32_t n; char name[16]; float lux, t, rh; }`.

**Encryption: AES-128 in ECB mode** (`cryptolib` mode 1), with the 16-byte key `KEY` in `app.py`. The 32 bytes are
exactly two AES blocks, so the packet stays 32 bytes, and it is what `cryptolib.aes(KEY, 1)` decrypts on an ESP32
(MicroPython) or `mbedtls_aes_crypt_ecb` in C.

**The key** of this project was made at random for you: `a452ad0e65374823df28ad30e75d6f31` (hex). It is in
`micropython/app.py` (`KEY = b"\xa4\x52..."`) and in `receiver/main.py`; both must have the same. **To use your own
key**, make one (`python3 -c "import secrets; print(secrets.token_bytes(16))"`), put it in both files, and rebuild the
MicroPython image (section 7). Anyone with the project files has the key: keep them private if the data matters.

**What ECB does and does not do.** Without the key nobody can read the values. But ECB encrypts each 16-byte block on
its own: **equal blocks give equal ciphertext**. The second block holds the end of the name and the three floats, so
two packets with the same readings end with the same 16 bytes (in the terminal output above, packets #1 and #2 both
end with `cfcbe045...`): an eavesdropper sees *that* the values did not change, not *what* they are. The first block
holds the packet number, so it is new in every packet, until the station restarts (packet #1 again: its first block
repeats). Also, AES alone does not stop **replay** (a recorded packet sent again later): the receiver flags a repeated
or old packet number. If either matters, a stronger variant costs a few bytes: AES-CTR or CBC with a fresh nonce/IV
sent along (36 to 48 bytes), and a message authentication code; the board's `cryptolib` already has CBC
(`cryptolib.aes(KEY, 2, iv)`).

**The radio settings** are those of the LoRa projects: 433.0 MHz, SF7, 125 kHz, CR 4/5, explicit header, CRC on,
preamble 8, sync word 0x12, +17 dBm. A 32-byte packet takes about 72 ms on the air.

## 4b. The receiver (ESP32 + SX127x, MicroPython)

`receiver/main.py`: copy it to an ESP32 (or ESP32-C3) board with an SX1276/77/78 and MicroPython
(`mpremote cp receiver/main.py :main.py`, reset). Set the pins at the top for your board (the defaults are the
TTGO LoRa32's: SCK 5, MISO 19, MOSI 27, NSS 18, RST 14, DIO0 26). It sets the modem up with the station's settings,
listens all the time, and for each packet with a good CRC and 32 bytes decrypts and unpacks it:

```
listening: 433.0 MHz, SF7, 125 kHz, sync 0x12; packets <i16s3f, AES-128 ECB
#1 smartcomputerlab: T 23.45 C, RH 41.27 %, light 321.12 lx   RSSI -60 dBm, SNR 9.5 dB
#3 smartcomputerlab: T -5.50 C, RH 100.00 %, light 54321.00 lx   RSSI -60 dBm, SNR 9.5 dB  (1 missed)
#3 smartcomputerlab: T -5.50 C, RH 100.00 %, light 54321.00 lx   RSSI -60 dBm, SNR 9.5 dB  (the same packet again)
packet dropped: CRC error
a 32-byte packet that does not decrypt to the station's format (another key?)
```

(Output of the test, section 9: the receiver program run on a PC against a model of the modem.) It uses MicroPython's
own `cryptolib` and `struct` on the ESP32: nothing to install.

**With a receiver of your own** (Arduino, a gateway, ...): take the 32 bytes of a packet, decrypt them with AES-128
ECB and the key, and read them as the table above. Packets of another length are not from this station.

## 5. The REPL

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
>>> app.read_lux()                       # the MAX44009
321.12
>>> import cryptolib, struct
>>> struct.calcsize("<i16s3f")
32
>>> p = app.packet(1234, 77.5, -12.25, 99.5)    # a packet: n, lux, T, RH (None: NaN)
>>> app.unpack(p)                                 # decrypted and unpacked, as a receiver does
(1234, b'smartcomputerlab', 77.5, -12.25, 99.5)
>>> lora.send(p)                                  # send it; returns the ms until TxDone
72
>>> hex(lora.read(0x42))                 # RegVersion
'0x12'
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
- There is no file system: the application is built into the image (section 7).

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
| `board.lora_xfer(data)` | NSS low, the bytes out on the SPI to the SX1278 (3.125 MHz, mode 0), NSS high; returns the bytes read |
| `board.lora_reset(on)` | `True` holds the modem's RESET low, `False` releases it |
| `board.lora_dio0()` | the level of DIO0 (TxDone) |

**The `cryptolib` module** (`micropython/modaes.c`, new): AES-128 with the API of MicroPython's own `cryptolib`.
`cryptolib.aes(key, 1)` (ECB) or `cryptolib.aes(key, 2, iv)` (CBC); `.encrypt(data)`, `.decrypt(data)`, data a
multiple of 16 bytes. A plain implementation of FIPS-197 (MicroPython's own module needs the mbedTLS or axTLS
library, not in this port's build). Checked against the FIPS-197 and NIST SP 800-38A test vectors and against an
independent AES (section 9). Only 128-bit keys. Not hardened against timing attacks on the board itself (table
lookups): fine for radio packets.

**`struct`** is now in the build (`MICROPY_PY_STRUCT`); and `board.i2c_rd`, `board.i2c_speed`, `board.i2c_lines`
(the MAX44009's repeated-START reads, long wires) are in `board`, as in the ThingSpeak project.

**The `lora` module** (`micropython/lora.py`, the SX1278 driver in Python, register by register as in the FreeRTOS
project):

| Function | |
|---|---|
| `lora.begin(freq_khz=433000)` | reset, RegVersion check, sleep, LoRa mode (only in sleep), frequency and the settings, standby; `True` if found |
| `lora.send(data)` | str or bytes, at most 64 bytes: standby, FIFO, length, TX, wait for TxDone (DIO0 or RegIrqFlags) up to 2 s; returns the ms; `OSError` if no modem or no TxDone |
| `lora.read(reg)`, `lora.write(reg, v)` | one register |
| `lora.version` | RegVersion as last read (0x12 when the modem is there) |

The I2C is the slow, tolerant version of the SHT40 projects (about 23 kHz, 2 µs hold, 4 mA pins). **The SHT40 logic
itself is in Python** (`app.py`): the address search (0x44 to 0x46), the 0xFD measurement, the CRC-8 check, the
formulas, the screen layout, the 10 s loop.

## 6. The hardware (what is new)

| Part | File | What |
|---|---|---|
| **Core: memory waits** | `Core.scala` | fetch and data ports have `ready` and `nextAddr`. Fetch not ready: a bubble goes into ID. A load/store not ready: MEM holds, WB gets bubbles, IF/ID/EX freeze (EX commits, traps and redirects nothing meanwhile, and its operands are refreshed from the forwarding paths) |
| **SDRAM controller** | `Sdram.scala` (`SdramCtrl`) | IS42S16160B at 25 MHz: CAS latency 2, 16-byte line reads (burst 8), word writes (2 halfwords with byte masks), auto-precharge on every access, a refresh every 160 cycles (6.4 µs), the power-up sequence (200 µs, precharge, 8 refreshes, mode 0x223) |
| **Caches** | `Sdram.scala` (`LineCache`, `SdramArbiter`) | 8 KiB instruction cache and 8 KiB write-through data cache, direct-mapped, 16-byte lines, read at the core's next address, so a hit costs no extra cycle; a miss about 13 cycles, a store about 6 |
| **SDRAM clock** | `MpySoc.scala` (`MpyTop`) | the system clock inverted by an `ODDRX1F`: the SDRAM samples in the middle of our cycle (20 ns margins at 40 ns) |
| **Boot ROM** | `boot/boot.c`, `MpySoc.scala` | 4 KiB of block RAM in the bitstream at 0x00000000 (reset address) |
| **SPI flash port** | `MpySoc.scala` | `SpiMaster` on registers 0x10000020–28; the clock through `USRMCLK` (the configuration clock pin), CS# on N8, MOSI T8, MISO T7 (balls from LiteX's board file) |
| **UART receive FIFO** | `Uart.scala` | 256 bytes, so text pasted into the REPL is kept |
| **LoRa SPI port** | `MpySoc.scala`, `Lora.scala` | **new here:** the FreeRTOS project's `SpiMaster` (mode 0, 3.125 MHz) on registers 0x1000002C (LORA_DATA), 0x10000030 (LORA_STATUS: bit 0 done, bit 1 DIO0) and 0x10000034 (LORA_CTRL: bit 0 NSS, bit 1 RESET); 0x20–0x28 are taken by the flash here. Pins on P2 as in section 1 |

Memory map: 0x00000000 boot ROM, 0x02000000 CLINT, 0x10000000 I/O (LED, UART, LCD, I2C, flash, LoRa), 0x80000000 SDRAM.
MicroPython: code and data from 0x80000000, then 1 MiB heap and 64 KiB stack (`micropython/link.ld`).

**Last build** (Yosys, nextpnr-ecp5 `--seed 2`, ecppack):

| Resource | Used | Of |
|---|---|---|
| LUT4 | 15,572 (64 %) | 24,288 |
| Flip-flops | 4,347 (18 %) | 24,288 |
| DP16KD block RAM | 13 (both caches, the boot ROM twice) | 56 |
| MULT18X18D | 4 | 28 |
| I/O pins | 72 (39 for the SDRAM, 3 for the flash, 6 for the LoRa module) | 197 |

Maximum frequency **26.15 MHz**, constraint 25 MHz: **pass** (4.6 %). Eight seeds tried: 2, 6, 7 pass (26.15, 25.57,
25.32 MHz); 1, 3, 4, 5, 8 fail (23.86 to 24.65 MHz). The margin depends on the placement: if a change makes the
build fail timing, try other seeds (`make -C fpga SEED=6`).
The flash file: bitstream 370,050 bytes, MicroPython image 188,116 bytes at 0x100000, 1,236,692 bytes in all.

**Fixed after the first try on the board:** the first bitstream stopped at the boot ROM with
`boot: address test at 0x80000000: 0x0001a5a5, expected 0xa5a50000`: every SDRAM read came one halfword late (the
low half read was the high half written, the high half was the next halfword). The controller waited 4 cycles for
read data instead of 3: I had taken CAS latency 2 to mean data after the *second* clock edge following the READ,
while the SDRAM drives it after the *first* and it is sampled at the second. My SDRAM model had the same mistake,
so the simulation could not see it. Both are fixed (`ReadLatency` = 3). With the old controller, the corrected
model now fails exactly as the board did (low half read = high half expected), and the fixed controller passes.

**Fixed after the second try on the board:** the boot ROM then passed its tests and started MicroPython, but the
boot message came again and again, with nothing from MicroPython. The new hardware simulation (`hwsim/`, section 9)
showed it: half a second after the start, the core trapped (store address misaligned, address 0x70f) at 0x800211cc,
the trap vector is 0, so the boot ROM started again. The instruction executed at 0x800211cc was not the `auipc`
that is there but `sh a1, 0x710(a0)` from 0x800002dc. **The instruction cache had filled a line with the wrong
code:** a fetch missed at 0x800002d0, the refill started, the next cycle a `ret` sent the fetch to 0x800211cc, and
the cache wrote the line read for 0x800002d0 under the address it was now asked for (it used the requester's
current address during the whole refill). The cache now latches the line address when a refill starts
(`refillLine`) and fills that line under its own tag. `SdramSpec` now also jumps to another address while a fetch
waits: the old cache fails it at cycle 134, the fixed one passes.

## 7. Changing the application

Edit `micropython/app.py` (or `lora.py`), then rebuild the image and the flash file (the bitstream does not change):

```bash
make -C micropython MICROPY_TOP=/path/to/micropython
```

```bash
python3 tools/mkimage.py --combine fpga/build/MpyTop.bit micropython/build/mpy.img fpga/icesugar_pro_micropython.bin
```

MicroPython's source: `git clone --depth 1 --branch v1.24.1 https://github.com/micropython/micropython`.
Toolchain: clang and ld.lld with the RISC-V target (no C library needed: `micropython/include` has the few headers,
`libextra.c` the few runtime helpers). For a quick try, functions can also be typed at the prompt.

## 8. Building everything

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

## 9. How it was checked

1. **The whole station, instruction by instruction** (`tools/mpy_check.py`, **pass**). `tools/mpysim.py` runs the
   RV32IMF from the boot ROM on (the SDRAM test, the copy of the image from the flash model), then MicroPython and
   `app.py`, with the LCD model, the SHT40 and MAX44009 models on one I2C bus, and the SX1278 model (registers,
   FIFO, time on air; every packet recorded with its settings). **Every packet on the air is decrypted by the test
   with an AES independent of the board's** (Python's `cryptography` package) and the key read from `app.py`, and
   unpacked with `struct "<i16s3f"`. Result:
   - 10 packets: each 32 bytes, with the receiver's settings (433.0 MHz, SF7, 125 kHz, CR 4/5, CRC on, sync word
     0x12, +17 dBm); each decrypts to its reading's number, `smartcomputerlab`, and the light, temperature and
     humidity the terminal shows and the sensor models give (e.g. `8bd7dd00...458e` -> `(1, b'smartcomputerlab',
     321.12, 23.45, 41.27)`); no two packets are the same; the hex on the terminal is the packet on the air;
   - a negative temperature, humidity above 100 % (100.0), a bright light (54190.08 lx);
   - **the SHT40 unplugged:** NaN for T and RH in the packet, the light still there; **the MAX44009 unplugged:**
     NaN for the light; each back at the next reading;
   - the LoRa module unplugged (no packet, the readings go on), plugged in again, DIO0 not wired (still sent);
   - **at the prompt, AES on the board:** the FIPS-197 C.1 example and two NIST SP 800-38A F.1.1 blocks, both
     directions; CBC on 48 random bytes against `cryptography`, both directions; `struct.calcsize("<i16s3f")` = 32;
     `app.packet(1234, 77.5, -12.25, 99.5)` decrypted by the test gives those values back; `app.unpack` with NaN;
   - Ctrl-C, Ctrl-D (packet numbers from 1 again), the REPL, the boot errors, no byte lost.

   ```bash
   python3 tools/mpy_check.py boot/boot.hex <flash file>
   ```

1b. **The AES itself** (`tools/aes_check.py`, **pass**): the key schedule, the cipher and the inverse cipher of
   `micropython/modaes.c`, compiled for the PC as they are: the 5 standard vectors (FIPS-197 C.1, SP 800-38A F.1.1)
   and 2,000 random keys and blocks against `cryptography`, both directions. (It first failed on one vector: my copy
   of the fourth NIST ciphertext had a typo; the AES was right, and `cryptography` confirmed the official value.)

   ```bash
   python3 tools/aes_check.py
   ```

1c. **The receiver** (`tools/receiver_check.py`, **pass**): `receiver/main.py` run unchanged on the PC, with
   stand-ins for `machine` (SPI, Pin), `cryptolib` (from `cryptography`) and an SX127x in receive mode at the register
   level. Given: good packets, one with a CRC error, one of 20 bytes, one encrypted with another key, a repeat, gaps,
   a restart, and a real packet from the simulated station. Every line of the output as expected (decoded values
   with RSSI and SNR, "1 missed", "the same packet again", "the station restarted", the refusals), and the modem
   set-up it writes is the station's radio setting with DIO0 = RxDone and continuous receive. This checks the
   program's logic and its use of the SX127x registers as the datasheet describes them; it has not run on a real
   ESP32 here.

   ```bash
   python3 tools/receiver_check.py 8bd7dd00d1f2f407d56846052162a9eacfcbe0454e507b147df42ad56240458e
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
     data one cycle too late: see section 6.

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
   UART decoder, **an SX1278 model at its pins** (SPI mode 0 slave, RESET, DIO0, registers, FIFO, time on air) and
   **an SHT40 model on the open-drain I2C lines** (23.45 °C, 41.27 %). It runs everything the board runs: the boot
   ROM's full 64 KiB SDRAM test, the flash copy, MicroPython, the application. **This is the test that found the cache bug of section 6**, which the board showed and the
   other simulations could not reach (the instruction-level one has no cache; `MpySocSpec`'s program is too short).
   **The LoRa version, in 45 million cycles (1.8 s of board time):** the boot messages, the banner, the SX1278
   found through the hardware SPI port (RegVersion 0x12, then the settings, 190 SPI bytes in all), the packet
   `HELLO SHT40`, the SHT40 read through the hardware I2C port (`T = 23.45 C  RH = 41.27 %`), and the packet
   `Temp=23.45, RH=41.3`, both sent with 433.000 MHz, SF7, 125 kHz, CR 4/5, CRC on, sync word 0x12, PA 0x8f
   (51.5 ms on the air); no trap, no SDRAM timing error. `NO_LORA=1` / `NO_SHT40=1` leave the models out.

   ```bash
   make -C hwsim run          # or YOWASP=1 CXXRTL_INC=<yosys share>/include/backends/cxxrtl/runtime
   ```

6. **The hardware build:** synthesis, placement and routing complete; 26.15 MHz at 25 MHz; the bitstream carries
   the current boot ROM, the read-latency fix, the cache fix and the LoRa port.

The tests of the previous MicroPython project (`SdramSpec`, the core tests with memory waits, the zero-wait
regression) were not rerun here: the LoRa port is the only hardware change, a separate I/O block on new registers.

**Not done:**
- **On the board so far:** the MicroPython LoRa project works (this bitstream), and the GY-49 works on the
  ThingSpeak version. This version's MicroPython image (struct, AES, the packet) and the receiver program are new and
  not yet tried on the hardware. The
  parts a simulation cannot fully vouch for:
  - **the SDRAM's real timing** with the inverted clock on this board's wiring (analysed for 40 ns cycles, checked
    only against my model);
  - **the flash pins and `USRMCLK`** (balls from LiteX's board file);
  - **writing a 1.2 MB file through the iCELink.**

  The boot ROM's messages are there to tell which part fails, if one does.
- MicroPython's speed on the real core is not measured. The simulator counts instructions, not cycles: cache
  misses and SDRAM writes make the real core slower than one instruction per clock.

## 10. Files

| Path | Contents |
|---|---|
| `src/main/scala/rv32i/Core.scala` | the RV32IMF core, now with memory waits |
| `src/main/scala/rv32i/Sdram.scala` | **SDRAM controller, caches, arbiter** |
| `src/main/scala/rv32i/MpySoc.scala` | **the MicroPython system** (`MpySoC`), the top level (`MpyTop`), `EmitMpy` |
| `src/main/scala/rv32i/` | also the FPU, the LCD port, `SpiMaster`, the UART, `IceSugarPro.scala` (the FreeRTOS-generation system, used by the I2C and LCD tests) |
| `boot/` | **the boot ROM** (`boot.c`), `boot.hex` (in the bitstream), `boot_sim.hex` (1 KiB data test, for `MpySocSpec`) |
| `micropython/` | **the MicroPython port**: `mpconfigport.h`, `main.c`, `modboard.c` (the `board` module), `uart_core.c`, `app.py` (**the application**), `lora.py` (**the SX1278 driver**, the module `lora`), `link.ld`, `Makefile`, `include/`, `libextra.c`, `font8x16.h` |
| `src/test/scala/rv32i/SdramSpec.scala`, `SdramModel.scala` | the controller and caches against an SDRAM model that checks the datasheet timing |
| `src/test/scala/rv32i/MpySocSpec.scala` | the whole system cycle by cycle: boot ROM, flash, SDRAM, caches, a program run from the SDRAM |
| `src/test/scala/rv32i/CoreSim.scala` | the core tests' harness, with random memory waits (`MEM_WAITS=0.3`) |
| `micropython/modaes.c` | **AES-128** (`cryptolib`: ECB, CBC), FIPS-197 |
| `receiver/main.py` | **the receiver**: ESP32 + SX127x, MicroPython: decrypts and unpacks the packets |
| `tools/lora_decode.py` | decrypts packets (hex) on a PC |
| `tools/aes_check.py`, `tools/receiver_check.py` | the AES against the standard vectors and `cryptography`; the receiver against a modem model |
| `tools/max44009model.py` | the MAX44009 model and the two-device I2C bus |
| `tools/mpysim.py`, `tools/mpy_check.py` | the instruction-level simulator of the system, and **the MicroPython test** |
| `tools/sx1278model.py` | the SX1278 model (from the FreeRTOS LoRa project) |
| `tools/mkimage.py` | the image header and the combined flash file |
| `hwsim/` | **the whole system as hardware** (CXXRTL): `hwsim.cc` (SDRAM, flash, UART, SX1278 and SHT40 models, trap report, signal trace), `Makefile`; the Verilog comes from `EmitSocSim` in `MpySoc.scala` |
| `fpga/` | `Makefile`, `icesugar_pro.lpf` (generated by `tools/headers.py`), **`icesugar_pro_micropython.bin`** (bitstream + MicroPython, for the flash), `build/` (`MpyTop.bit`, `MpyTop.v`, logs) |
| `program.hex`, `data.hex` | Stage 10 test program and data, for `MemorySpec` |
