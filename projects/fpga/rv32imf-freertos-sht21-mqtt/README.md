# FreeRTOS on the RV32IMF core on the iCESugar-Pro: SHT21 readings to an MQTT broker over an ESP32-C3

The SHT21 station (`rv32imf-freertos-sht21`, which works on your board) now also sends each reading to an
**ESP32-C3**. The ESP32-C3 publishes it over **WiFi** to the MQTT broker **test.mosquitto.org**:

```
 SHT21 --I2C--> iCESugar-Pro (RV32IMF + FreeRTOS) --UART1, 115200--> ESP32-C3 --WiFi "PhoneAP"--> test.mosquitto.org
  (P5)            T, RH on the FPU, LCD on P3        (P2 column 1)    MicroPython                 (MQTT, port 1883)
```

| Part | What changed from `rv32imf-freertos-sht21` |
|---|---|
| System (`IceSugarPro.scala`) | **UART1**, transmit only: registers `UART1_TX` 0x10000020 and `UART1_STATUS` 0x10000024; pin `esp_tx` on **P2 column 1, row A (F2)**. The I/O area grows from 32 to 64 bytes |
| Firmware (`firmware/main.c`) | each reading also goes out on UART1 as one text line. The display task queues the line, and the console task sends it one byte at a time while it polls (nobody waits for the slow line) |
| Memory | FreeRTOS heap 5,120 → 4,480 bytes and interrupt stack 1,024 → 384 bytes, sizes measured in the simulator, to make room |
| ESP32-C3 | **new**: `esp32c3_micropython/main.py`: WiFi client of `PhoneAP`, MQTT 3.1.1 client (in the file: nothing to install), publishes to test.mosquitto.org |

The sensor, the LCD, the terminal and their commands are unchanged.

## 1. Wiring

| From | To |
|---|---|
| SHT21 VIN, GND, SCL, SDA | **P5 row A**: column 1 (3V3), column 2 (GND), column 3 (SCL, D6), column 4 (SDA, D7), as before |
| PMOD-LCD 0.96 | **P3**, right half, signal row on row B (placement 4), as before |
| FPGA UART1 TX: **P2 column 1, row A (F2)** | **ESP32-C3 GPIO1** (UART1 RX) |
| **P2 column 5 (GND)** | **ESP32-C3 GND** (a common ground is needed for the serial line) |

The ESP32-C3 takes its power from its own USB cable. GPIO0 (its UART1 TX) stays unconnected: the FPGA does not
listen. Both boards run at 3.3 V, so the wire can go straight across.

## 2. Quick start

1. **FPGA:** copy `fpga/IceSugarProTop.bit` onto the iCELink drive (or run `icesprog fpga/IceSugarProTop.bit`).
   The terminal (`picocom -b 115200 /dev/ttyACM0`) and the LCD work as before.
2. **Phone:** turn on its access point, named **PhoneAP**, password **smartcomputerlab**, and give it internet
   access (mobile data).
3. **ESP32-C3:** copy the program and reset the board:

   ```bash
   mpremote cp esp32c3_micropython/main.py :main.py
   ```

   ```bash
   mpremote reset
   ```

   Its REPL (`mpremote` or Thonny) shows:

   ```
   SHT21 -> MQTT. Topics: icesugar/sht21/<chip id>/temperature, /humidity, /json, /status
   Watch from a PC: mosquitto_sub -h test.mosquitto.org -t "icesugar/sht21/<chip id>/#" -v
   WiFi: connecting to PhoneAP (txpower 8.5 dBm) ...
   WiFi: connected, address 192.168.43.20
   MQTT: connecting to test.mosquitto.org:1883 as icesugar-sht21-<chip id> ...
   MQTT: connected
   FPGA: SHT 7 60 23.44 41.26
   MQTT: published #7: 23.44 C, 41.26 %
   ```

4. **Watch the data:** copy the `mosquitto_sub` line the program printed. On a PC with the Mosquitto clients
   installed (Ubuntu: `sudo apt install mosquitto-clients`):

   ```bash
   mosquitto_sub -h test.mosquitto.org -t "icesugar/sht21/<chip id>/#" -v
   ```

   ```
   icesugar/sht21/<chip id>/temperature 23.44
   icesugar/sht21/<chip id>/humidity 41.26
   icesugar/sht21/<chip id>/json {"n": 7, "uptime": 60, "t": 23.44, "rh": 41.26}
   icesugar/sht21/<chip id>/status online
   ```

   A phone MQTT app (e.g. "MQTT Explorer" on a PC, or any MQTT dashboard app) works the same way: broker
   test.mosquitto.org, port 1883, the topic above.

**WiFi power:** `TX_POWER = 8.5` dBm at the top of `main.py`, as your board needed for the access point. If the
board never joins PhoneAP, try `5.0`.

**A public broker:** test.mosquitto.org is open to everyone and does not encrypt (port 1883). Anybody who knows
the topic can read the readings, and anybody can publish on it. That suits a demonstration of temperature and
humidity. Don't send anything private this way.

## 3. MQTT topics

`<chip id>` is the ESP32-C3's unique id in hex, so two boards never mix their data.

| Topic | Payload | Retained |
|---|---|---|
| `icesugar/sht21/<chip id>/temperature` | `23.44` (°C, the FPGA's digits) | yes: a new subscriber gets the last value at once |
| `icesugar/sht21/<chip id>/humidity` | `41.26` (% RH) | yes |
| `icesugar/sht21/<chip id>/json` | `{"n": 7, "uptime": 60, "t": 23.44, "rh": 41.26}`, or `{"n": 9, "uptime": 80, "error": "no sensor"}` | no |
| `icesugar/sht21/<chip id>/status` | `online`; `error: no sensor` (also `I2C bus stuck`, `CRC error`, `timeout`); `offline` | yes |

`offline` is the **last will**: the ESP32-C3 gives it to the broker when it connects, and the broker publishes it
by itself if the board disappears (power cut, WiFi lost) for more than 1.5 × the keep-alive (60 s).

## 4. The link FPGA → ESP32-C3

UART1, 115200 baud 8N1, one ASCII line per message, LF at the end:

```
HELLO SHT21                  the FPGA has started (the ESP32-C3 then publishes status "online")
SHT 7 60 23.44 41.26         reading number, seconds since the FPGA started, T (C), RH (%)
SHT 9 80 ERR no sensor       a failed reading
```

Every reading goes out, also those made while `log off` keeps the terminal quiet. The `period` command (2 to
3,600 s) sets how often readings are published.

**In the FPGA firmware**, the display task writes each line into a 128-byte ring buffer (`prvEspSend`). The console
task, which loops all the time over the UARTs, sends one byte from it whenever UART1 is ready. So no task ever waits
for the 115200-baud line. If the buffer is full (more than about four lines waiting, which does not happen at one
line per 2 s or more), a whole line is dropped, never part of one.

**In the ESP32-C3**, the UART keeps 1 KiB while the program is busy. If the broker or the WiFi is not reachable,
the program keeps the last 5 readings and publishes them once it has connected again (every 10 s it tries). It
sends an MQTT ping when nothing was sent for half the keep-alive, and reconnects when the connection breaks.

## 5. Commands (FPGA terminal, unchanged)

`read`, `period <s>`, `log on|off`, `pos <k>`, `search`, `turn`, `help`. See `help` on the terminal.

**Typing limit (as in the earlier projects):** the FPGA's UART receiver holds one byte, and while the display task
draws on the LCD, the console task does not read it. The first screen takes about 65 ms, a new reading about
7–16 ms. Typing by hand (a key every 100 ms or more) loses nothing. Text **pasted** into the terminal can lose
characters if it arrives during a redraw.

## 6. The system

| Block | Details |
|---|---|
| Clock | 25 MHz |
| Core | RV32IMF 5-stage pipeline, FPU, machine timer interrupt |
| RAM | 32 KiB at 0x80000000 |
| UART0 | 115200 baud, USB (iCELink) |
| **UART1** | **115200 baud, transmit only, 0x10000020 / 0x10000024, P2 column 1 row A (F2)** |
| LCD | SPI on P3 |
| I2C | 0x1000001C, SCL D6, SDA D7 (P5 columns 3 and 4, row A), slow slew rate, 4 mA, about 23 kHz (section 6b) |

Memory: image 26,024 bytes, `.bss` with the 4,480-byte heap and the buffers, interrupt stack 392 bytes:
**32,472 of the 32,768 bytes** (296 free). In the full firmware test (item 1 below), the heap never had less than
480 bytes free, and the interrupt stack used 128 of its 392 bytes.

### 6b. The I2C bus, made tolerant of long or poor wiring

The first version clocked the bus at about 92 kHz, with 5 µs between edges, and changed SDA about 0.4 µs after
SCL fell. On the board it was very sensitive to the wiring, and 4.7 kΩ pull-ups did not help. This version:

| Change | Why |
|---|---|
| **about 23 kHz** (`I2C_HALF` 500 cycles = 20 µs) | every bit has 20 µs to settle before it is clocked or sampled (measured: SCL high ≥ 20.4 µs, low ≥ 22.7 µs, data setup ≥ 20.4 µs) |
| **2 µs hold** after each falling SCL edge before SDA changes (`I2C_HOLD`, in `prvSclLow`) | on long wires the sensor may still see SCL high for a moment: an SDA change then looks like a START or a STOP and breaks the transfer (measured: hold ≥ 2.36 µs) |
| **`SLEWRATE=SLOW DRIVE=4`** on SCL and SDA (`fpga/icesugar_pro.lpf`) | gentler falling edges, less ringing. Checked in the bitstream: the two I2C pads are the only pins at 4 mA (the others 8 mA), with their pull-ups on. Slow slew turned out to be the ECP5 default (no pin of either build has the fast setting), so the earlier build already had it; the new part is the lower drive |
| **up to 3 attempts** per reading, with a bus recovery in between | one disturbed bit (wrong CRC, missing acknowledge) no longer loses the reading. The terminal shows `(1 retry)` after the reading, so you can see when the wiring is marginal |

A reading still takes about 0.13 s, almost all of it the sensor's own measuring time. While a transfer runs
(about 7 ms per reading in all), the sensor task keeps the processor, so keys typed during it can be lost only if
two arrive within those few milliseconds.

Last build (Yosys, nextpnr-ecp5 `--seed 2`, ecppack): 14,265 LUT4 (58 %), 3,925 flip-flops (16 %), 32 block RAMs
(the firmware), 4 multipliers, 25 I/O pins. Maximum frequency **26.21 MHz**, constraint 25 MHz: **pass**, margin 5 %.
The margin depends on the placement seed. For this build, seeds 1, 2, 3, 5, 6 and 8 gave 23.82 (fails), **26.21**,
25.45, 24.59 (fails), 25.22 and 25.08 MHz. If you rebuild, check the "Max frequency" line (`make report`) and change
`SEED` in `fpga/Makefile` if it fails.

## 7. How it was checked

1. **The FPGA firmware** (`tools/sht_check.py`, **pass**): the real `freertos.hex` in the instruction-level simulator
   with the SHT21 and LCD models. The 9 steps of the SHT21 project all pass, step 5 now with the retries: one wrong
   CRC is retried and the reading comes out right with `(1 retry)`, and three in a row are reported as "CRC error". A 10th
   step checks UART1: "HELLO SHT21", then 12 lines, one per reading, numbered without gaps. 10 of them match the
   terminal (8 values, the 2 errors "no sensor" and "CRC error"). The 2 readings made while `log off` kept the
   terminal quiet were sent too. Memory margins: the heap's lowest point is 480 bytes free, and the interrupt stack
   uses 128 of its 392 bytes. Bus timing measured by the sensor model: see section 6b.

2. **The whole chain** (`tools/mqtt_check.py`, **pass**):
   - The firmware runs in the simulator (sensor model on its I2C pins, `period 2` typed on its terminal).
   - Its UART1 output feeds `esp32c3_micropython/main.py`, **run unchanged** on the PC. Stand-ins replace only
     `machine.UART`, `Pin`, `unique_id` and `network.WLAN`.
   - The program connects over TCP to a local broker written from the MQTT 3.1.1 specification, which checks every
     packet byte by byte.

   Checked:
   - WiFi: txpower 8.5 set after `active(True)`, then `connect("PhoneAP", "smartcomputerlab")`.
   - CONNECT: "MQTT" level 4, clean session, keep-alive, client id with the chip id, last will
     `<topic>/status` = "offline" retained; no user name or password.
   - Every reading published with the FPGA's exact digits: temperature and humidity retained, valid JSON, status.
     This includes new values (−3.07 °C, 87.50 %) and a sensor unplugged in the model ("error: no sensor").
   - The broker **dropping the connection**: the program connects again and publishes what came meanwhile.
   - Pings when idle; only PUBLISH QoS 0, PINGREQ and DISCONNECT; no byte typed on the terminal lost.

   The first run found an issue in **the test**, not the firmware: it typed `period 2` while the first LCD screen
   was being drawn, and the keys were lost (see the typing limit in section 5). The test now types after the
   drawing and fails on any lost byte.

   ```bash
   python3 tools/mqtt_check.py
   ```

3. **UART1 and I2C in the system** (`Uart1SocSpec`, `I2cSocSpec`, **pass**): a program on the core sends a line on
   UART1 and another on UART0. The test decodes both pins: each gets only its own text, and UART1 reports
   "ready". The I2C register still works at its address in the larger I/O area.

4. **The hardware build:** synthesis, placement and routing complete, `esp_tx` on F2, timing passes (26.21 MHz),
   ecppack produces the bitstream from the current firmware.

**Not done:**
- **Nothing here has run on real hardware**: not this bitstream, not `main.py` on an ESP32-C3, and not
  test.mosquitto.org. The test broker is mine, written from the specification. A real broker
  could not be installed here (installing one was refused), and the test environment has no internet.
  `main.py` uses only standard MicroPython modules (`socket`, `network`, `machine`, `json`, `gc`, `time`). The
  one board-specific setting, the transmit power, is the one your board needed.
- The cycle-by-cycle system test (`FpgaFreeRtosSpec`) and the core regression tests were not rerun: the core is
  unchanged, and UART1 is checked by `Uart1SocSpec`.

## 8. Files

| Path | Contents |
|---|---|
| `esp32c3_micropython/main.py` | **The ESP32-C3 program**: UART1 lines from the FPGA, WiFi to PhoneAP (txpower 8.5 dBm), the MQTT client (CONNECT with last will, PUBLISH, PINGREQ), the topics |
| `firmware/main.c` | The FPGA application: sensor, display and console tasks, **`prvEspSend`** and the UART1 output in the console loop |
| `firmware/FreeRTOSConfig.h`, `firmware/link.ld` | The heap (4,480 bytes) and the interrupt stack (384 bytes) |
| `src/main/scala/rv32i/IceSugarPro.scala` | **The system with UART1** (`esp_tx`), the I2C port, the LCD port |
| `src/test/scala/rv32i/Uart1SocSpec.scala`, `I2cSocSpec.scala` | The UART1 and I2C ports in the system |
| `src/test/scala/rv32i/FpgaFreeRtosSpec.scala`, `Sht21Model.scala` | The whole system cycle by cycle with the sensor model (from the SHT21 project) |
| `tools/mqtt_check.py` | **The chain test**: firmware in the simulator → `main.py` → a strict local MQTT broker |
| `tools/sht_check.py` | The firmware test (10 steps, now also the UART1 lines and the memory margins) |
| `tools/rvsim.py`, `sht21model.py`, `lcdmodel.py` | The simulator (with UART1), the sensor and LCD models |
| `tools/headers.py` | Header tables and `fpga/icesugar_pro.lpf` (with `esp_tx`) |
| `fpga/` | `Makefile` (seed), `icesugar_pro.lpf`, `IceSugarProTop.bit`, `build/` |
| `doc/` | LCD pictures from the model |
