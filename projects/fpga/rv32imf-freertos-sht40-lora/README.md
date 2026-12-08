# FreeRTOS on the RV32IMF core on the iCESugar-Pro: SHT40 readings sent by LoRa (SX1278)

The SHT40 station (`rv32imf-freertos-sht40-mqtt`) with the ESP32-C3 replaced by an **SX1278 LoRa modem**, driven
directly by the FPGA over **SPI**. Every 10 s the RV32IMF core (FreeRTOS) reads the SHT40 over I2C, converts T and
RH on its FPU, and shows them on the 0.96" LCD and the terminal. It also **transmits each reading by radio** as one
text line:

```
 SHT40 --I2C--> iCESugar-Pro (RV32IMF + FreeRTOS) --SPI--> SX1278 ~~~ LoRa 433 MHz ~~~> any LoRa receiver
  (P5)            T, RH on the FPU, LCD on P3       (P2)
```

```
HELLO SHT40                  at start
SHT 7 60 23.45 41.27         reading number, seconds since start, T (C), RH (%)
SHT 9 80 ERR no sensor       a failed reading
```

| Part | What changed from `rv32imf-freertos-sht40-mqtt` |
|---|---|
| System (`IceSugarPro.scala`, `Lora.scala`) | UART1 replaced by an **SPI master** (`SpiMaster`, mode 0, 3.125 MHz, full duplex) with **NSS**, **RESET** and **DIO0**: registers `LORA_DATA` 0x10000020, `LORA_STATUS` 0x10000024, `LORA_CTRL` 0x10000028 |
| Firmware (`firmware/main.c`) | an **SX1278 driver** (reset, version check, LoRa set-up, FIFO, TX, TxDone). The sensor task transmits each reading itself and sleeps while it is on the air |
| ESP32-C3 | not used |
| Room in the 32 KiB | to fit the driver: no LCD `search` command (the module stays at placement 4; `pos <k>` still works), one table of error texts, a shorter banner and help, 128 bytes less heap (the lowest measured free heap is 352 bytes) |

## 1. Wiring

**SX1278 module (8 pins) on P2, left part.** It is wired like a standard PMOD SPI port (seen as in Muse Lab's pin
map, HDMI socket at the top):

```
   P2 column:   1      2      3      4      5     6
   row A:      NSS    MOSI   MISO   SCK    GND   3V3
   row B:      DIO0   RST     -      -     GND   3V3
```

| SX1278 pin | iCESugar-Pro | FPGA ball |
|---|---|---|
| NSS | P2 column 1, row A | F2 |
| MOSI | P2 column 2, row A | D1 |
| MISO | P2 column 3, row A | C1 |
| SCK | P2 column 4, row A | B1 |
| DIO0 | P2 column 1, row B | E1 |
| RST | P2 column 2, row B | C2 |
| GND | P2 column 5 | |
| 3V3 | P2 column 6 | |

- **The SX1278 is a 3.3 V part:** never 5 V. Check GND and 3V3 on the silkscreen before powering.
- **Connect the antenna before transmitting.** Sending at +17 dBm without an antenna can damage the module's output
  stage. A 433 MHz spring or whip antenna, or a 17 cm wire (a quarter wavelength), on the ANT pad.
- The FPGA pulls MISO up (it floats while NSS is high) and DIO0 down. If DIO0 is not connected, the firmware still
  works: it then reads "TX done" from the modem's register over SPI.
- The SHT40 stays on P5 row A (3V3 col 1, GND col 2, SCL col 3, SDA col 4), and the LCD on P3 (placement 4).
- Power: at +17 dBm the SX1278 draws about 90–120 mA while it transmits (about 50 ms every 10 s). The board's 3.3 V
  supply handles that, but keep the module's wires short.

## 2. Radio settings

| Setting | Value | Register |
|---|---|---|
| Frequency | **433.0 MHz** (`0x6C4000`) | RegFrf 0x06–0x08 |
| Spreading factor | **7** | RegModemConfig2 0x1E = 0x74 |
| Bandwidth | **125 kHz** | RegModemConfig1 0x1D = 0x72 |
| Coding rate | **4/5** | RegModemConfig1 |
| Header | explicit (the receiver learns the length and the CRC setting from it) | RegModemConfig1 |
| CRC | **on** | RegModemConfig2 |
| Preamble | 8 symbols | RegPreamble 0x20, 0x21 |
| Sync word | **0x12** (private network; LoRaWAN uses 0x34) | RegSyncWord 0x39 |
| Output | **+17 dBm** on PA_BOOST | RegPaConfig 0x09 = 0x8F |
| DIO0 | TxDone | RegDioMapping1 0x40 = 0x40 |

These are the defaults of the widely used **Arduino "LoRa" library** (Sandeep Mistry), so a receiver built with it
needs only the frequency. For example, on an ESP32 or Arduino board with another SX1278 (or a 433 MHz LoRa32 board):

```cpp
#include <SPI.h>
#include <LoRa.h>
void setup() {
  Serial.begin(115200);
  // LoRa.setPins(ss, reset, dio0);   // the pins of your receiver board
  if (!LoRa.begin(433E6)) { Serial.println("LoRa: no module"); while (1); }
  // the library's defaults match: SF7, 125 kHz, 4/5, sync word 0x12, explicit header
}
void loop() {
  if (LoRa.parsePacket()) {
    String s;
    while (LoRa.available()) s += (char)LoRa.read();
    Serial.print(s); Serial.print("   RSSI "); Serial.println(LoRa.packetRssi());
  }
}
```

(The receiver is not part of this project and was not tested here.)

**Time on air:** 41 to 57 ms per packet (17 to 22 bytes). At one packet every 10 s that is about 0.6 % of the
time. **Check your local rules:** in Europe the 433.05–434.79 MHz band allows 10 mW (+10 dBm) ERP and, depending on
the country, a duty-cycle limit. To transmit less power, change `0x09, 0x8f` in `ucLoraSetup` (`firmware/main.c`):
the last digit is the power, `0x8C` = +14 dBm, `0x88` = +10 dBm, `0x82` = +4 dBm (minimum +2 dBm on PA_BOOST).

## 3. Quick start

1. Wire the SX1278 (with its antenna), the SHT40 and the LCD.
2. Copy `fpga/IceSugarProTop.bit` onto the iCELink drive (or `icesprog fpga/IceSugarProTop.bit`).
3. Terminal: `picocom -b 115200 /dev/ttyACM0`. Every 10 s a reading appears there, on the LCD, and on the air.
   `read` shows the details, including the radio:

   ```
   > read
   #3  0:00:14  T = 23.45 C  RH = 41.27 %
       (sensor words T 0x6422, RH 0x60cf; SHT40 at 0x44, serial 0x........; FPU 21 cycles)
       (LoRa: sent, TxDone after 60 ms; SX1278 version 0x12)
   ```

   Without the module, or with a wiring fault, the readings go on and each line ends with
   `(LoRa: no SX1278 found (check P2))`: the firmware checks RegVersion (0x12) at start.

## 4. The SX1278 driver (`firmware/main.c`, section "SX1278 LoRa")

| Function | What it does |
|---|---|
| `prvLoraXfer` | one byte both ways on the SPI: write `LORA_DATA`, wait for `LORA_STATUS` bit 0, read `LORA_DATA` |
| `prvLoraWrite`, `prvLoraRead` | one register: NSS low, address (bit 7 = 1 for a write), value, NSS high |
| `prvLoraStart` | RESET low (1 tick), 5 ms wait, RegVersion check, sleep → LoRa mode (only possible in sleep), then the settings above (`ucLoraSetup`), standby |
| `prvLoraSend` | standby, FIFO pointer to 0, the payload in one burst, RegPayloadLength, clear the IRQ flags, TX; then sleeps a tick at a time (`vTaskDelay`) until DIO0 (or RegIrqFlags bit 3) says TxDone, at most 2 s |

The **sensor task** calls them: it starts the modem at power-up and sends "HELLO SHT40", then transmits each reading
(also failed ones) right after measuring it, before handing it to the display task. While the packet is on the air,
the task sleeps, so the display and the terminal keep working.

**The SPI port in the FPGA** (`SpiMaster` in `src/main/scala/rv32i/Lora.scala`): mode 0 (SCK low when idle, MOSI
changed after the falling edge, both sides sample on the rising edge), MSB first, 25 MHz / 8 = 3.125 MHz (the SX1278
accepts up to 10 MHz). MISO goes through two flip-flops and is sampled at the end of each high phase of SCK. NSS and
RESET are bits of `LORA_CTRL` set by the firmware, so a burst (the FIFO) keeps NSS low across many bytes.

## 5. Commands (FPGA terminal)

`read` (measure and transmit now, with details), `period <s>` (2 to 3,600 s: how often readings are measured and
transmitted), `log on|off`, `pos <k>`, `turn`, `help`.

The typing limit of the earlier projects applies: while the display task draws on the LCD, the console does not
read the one-byte UART receiver. Typing by hand loses nothing; pasted text can.

## 6. The system

| Block | Details |
|---|---|
| Clock | 25 MHz |
| Core | RV32IMF 5-stage pipeline, FPU, machine timer interrupt |
| RAM | 32 KiB at 0x80000000 |
| UART | 115200 baud, USB (iCELink) |
| LCD | SPI on P3 |
| I2C | 0x1000001C, SCL D6, SDA D7 (P5 columns 3 and 4, row A), 4 mA, about 23 kHz |
| **LoRa** | **SPI master at 0x10000020–28; P2: NSS F2, MOSI D1, MISO C1, SCK B1, DIO0 E1, RST C2** |

Memory: image 26,604 bytes, `.bss` with the 4,352-byte heap and the buffers, interrupt stack 392 bytes:
**32,708 of the 32,768 bytes** (60 free). In the firmware test the heap never had less than 352 bytes free, and the
interrupt stack used 128 of its 392 bytes. There is no room left for more features without giving others up.

Last build (Yosys, nextpnr-ecp5 `--seed 6`, ecppack): 14,544 LUT4 (60 %), 3,933 flip-flops (16 %), 32 block RAMs
(the firmware), 4 multipliers, 30 I/O pins. Maximum frequency **27.20 MHz**, constraint 25 MHz: **pass**, margin 9 %.
Seeds 1, 2, 3, 5, 6 and 8 all passed: 26.09, 26.49, 26.33, 26.67, **27.20** and 26.30 MHz.

### 6b. The I2C bus, made tolerant of long or poor wiring (from the SHT21 version)

The first version clocked the bus at about 92 kHz, with 5 µs between edges, and changed SDA about 0.4 µs after
SCL fell. On the board it was very sensitive to the wiring, and 4.7 kΩ pull-ups did not help. This version:

| Change | Why |
|---|---|
| **about 23 kHz** (`I2C_HALF` 500 cycles = 20 µs) | every bit has 20 µs to settle before it is clocked or sampled (measured: SCL high ≥ 20.4 µs, low ≥ 22.7 µs, data setup ≥ 20.4 µs) |
| **2 µs hold** after each falling SCL edge before SDA changes (`I2C_HOLD`, in `prvSclLow`) | on long wires the sensor may still see SCL high for a moment: an SDA change then looks like a START or a STOP and breaks the transfer (measured: hold ≥ 2.36 µs) |
| **`SLEWRATE=SLOW DRIVE=4`** on SCL and SDA (`fpga/icesugar_pro.lpf`) | gentler falling edges, less ringing. Checked in the bitstream: the two I2C pads are the only pins at 4 mA (the others 8 mA), with their pull-ups on. Slow slew turned out to be the ECP5 default (no pin of either build has the fast setting), so the earlier build already had it; the new part is the lower drive |
| **up to 3 attempts** per reading, with a bus recovery in between | one disturbed bit (wrong CRC, missing acknowledge) no longer loses the reading. The terminal shows `(1 retry)` after the reading, so you can see when the wiring is marginal |

A reading takes about 30 ms: 8.3 ms of the sensor's own measuring, the rest the slow bus. While a transfer runs
(about 5 ms per reading in all), the sensor task keeps the processor, so keys typed during it can be lost only if
two arrive within those few milliseconds.

## 7. How it was checked

1. **The firmware** (`tools/sht_check.py`, **pass**): the real `freertos.hex` on the instruction-level simulator,
   with the SHT40 model on I2C, the **SX1278 model** on the LoRa SPI port (`tools/sx1278model.py`) and the LCD model.
   The sensor, LCD and terminal steps of the SHT40 project all pass. Then:
   - **What went on the air** (step 10): "HELLO SHT40", then one packet per reading (12), numbered without gaps.
     10 of them match the terminal (8 values, the errors "no sensor" and "CRC error"), and the 2 readings made while
     `log off` kept the terminal quiet were transmitted too.
   - **The radio settings of every packet**, read back from the model's registers: 433.0 MHz, SF7, 125 kHz, 4/5,
     explicit header, CRC on, preamble 8, sync word 0x12, PA_BOOST +17 dBm, LoRa mode. Time on air 41.2 to 56.6 ms.
     The modem is reset once, and the model saw no SPI misuse: no byte during reset, no LoRa-mode switch outside
     sleep.
   - `read` shows "LoRa: sent, TxDone after 70 ms; SX1278 version 0x12". That agrees with the time on air polled
     every 10 ms.
   - **No module on P2** (step 12): the readings go on, and each says `(LoRa: no SX1278 found (check P2))`.
   - **DIO0 not wired** (step 13): the firmware finds TxDone in RegIrqFlags, and the packets still go out.
   - Memory: the heap's lowest point is 352 bytes free, and the interrupt stack uses 128 of 392 bytes.

   ```bash
   python3 tools/sht_check.py
   ```

2. **The SPI port in the system** (`LoraSpiSocSpec`, **pass**). A program on the core:
   - pulses RESET;
   - reads RegVersion (0x42, then 0x00);
   - writes a 2-register burst (0x81 0x88 0xa5).

   An SPI slave in mode 0, written in the test, answers 0x12. The program receives 0x12 and DIO0 = 1 and sends them
   out on the UART. The frames on MOSI, grouped by NSS, are exactly `42 00 | 81 88 a5`. RESET goes low once, and SCK
   never moves while NSS is high. The first run of this test failed because of an error in **the test's slave
   model**: it advanced its MISO bit one clock early after loading the answer byte. The hardware was right.

   ```bash
   sbt "testOnly rv32i.LoraSpiSocSpec"
   ```

3. **The I2C port** (`I2cSocSpec`, **pass**, rerun with the new I/O map).

4. **The hardware build:** synthesis, placement and routing complete, the six LoRa pins on F2, D1, C1, B1, E1, C2,
   timing passes (27.20 MHz), ecppack produces the bitstream from the current firmware.

**Not done:**
- **Nothing here has run on real hardware**: not this bitstream, not a real SX1278, not a receiver. The SX1278
  model is mine, written from the datasheet. The settings are those of the Arduino LoRa library's defaults, so a
  standard receiver should match, but no packet has been received by one.
- The cycle-by-cycle whole-system test (`FpgaFreeRtosSpec`) was not run for this project. It does not model the
  radio, and the SHT40 version could not finish in the time available (see the SHT40 MQTT project).

## 8. Files

| Path | Contents |
|---|---|
| `src/main/scala/rv32i/Lora.scala` | **`SpiMaster`** (the SPI port) and `LoraPins` |
| `src/main/scala/rv32i/IceSugarPro.scala` | The system: the LoRa registers and pins, the I2C port, the LCD port |
| `firmware/main.c` | The application: **the SX1278 driver** (`prvLoraStart`, `prvLoraSend`), the SHT40 driver, the tasks |
| `src/test/scala/rv32i/LoraSpiSocSpec.scala` | The SPI port in the system against an SPI slave in mode 0 |
| `src/test/scala/rv32i/I2cSocSpec.scala`, `FpgaFreeRtosSpec.scala`, `Sht40Model.scala` | The I2C port; the whole system cycle by cycle with an SHT40 model |
| `tools/sht_check.py` | **The firmware test** (13 steps), with the SHT40, SX1278 and LCD models |
| `tools/sx1278model.py` | **The SX1278 at register level**: SPI, FIFO, modes, TX with Semtech's time-on-air formula, TxDone, DIO0, the packet log |
| `tools/rvsim.py`, `sht40model.py`, `lcdmodel.py` | The instruction-level simulator, the sensor and LCD models |
| `tools/headers.py` | Header tables and `fpga/icesugar_pro.lpf` (with the six LoRa pins) |
| `fpga/` | `Makefile` (seed), `icesugar_pro.lpf`, `IceSugarProTop.bit`, `build/` |
