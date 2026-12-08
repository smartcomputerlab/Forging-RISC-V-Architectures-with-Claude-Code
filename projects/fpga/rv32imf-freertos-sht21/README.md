# FreeRTOS on the RV32IMF core on the iCESugar-Pro: SHT21 temperature and humidity on the LCD

The **RV32IMF** 5-stage pipelined core (written in Chisel, with a sequential IEEE 754 single-precision FPU and the
machine timer interrupt) on the **iCESugar-Pro v1.3** board (Lattice ECP5 LFE5U-25F), running **FreeRTOS V11.1.0**.
Every **10 seconds** a FreeRTOS task reads the **SHT21** sensor (Sensirion, I2C). The firmware converts its readings
on the FPU:

| Quantity | Formula (SHT21 datasheet) |
|---|---|
| temperature | T = −46.85 + 175.72 · S_T / 2¹⁶ °C |
| relative humidity | RH = −6 + 125 · S_RH / 2¹⁶ %, limited to 0 … 100 % |

The results appear on the **PMOD-LCD 0.96 inch** (ST7735S, 160 × 80) on header **P3**, and on the terminal.

![a reading](doc/lcd_reading.png)

(These pictures come from the LCD model in the simulator, `tools/lcdmodel.py`, not from a photograph of the board.)

This project is the working **RV32IMF throw project** (`rv32imf-freertos-throw`) with two changes:

| Part | What changed |
|---|---|
| Core, FPU, timer interrupt, RAM, UART, LCD port | unchanged |
| System (`IceSugarPro.scala`) | **an I2C port**: register `I2C` at 0x1000001C drives two **open-drain** lines (SCL, SDA) through the ECP5 `BB` pad buffers and reads their levels back |
| Firmware (`firmware/main.c`) | **a new application**: an I2C master in software (bit by bit, about 92 kHz), the SHT21 driver with its CRC check, three FreeRTOS tasks |

A ready-made bitstream is included: `fpga/IceSugarProTop.bit`.

## 1. Wiring

```
 iCESugar-Pro header P5, left part (seen as in Muse Lab's pin map, HDMI socket at the top)

   column:   1     2     3     4     5     6
   row A:   3V3   GND   SCL   SDA    -     -        <- the sensor's 4 wires go here, side by side
   row B:   3V3   GND    -     -     -     -

   SHT21 board        iCESugar-Pro
   VIN / VCC   ---->  P5 column 1, row A   (3V3)
   GND         ---->  P5 column 2, row A   (GND)
   SCL         ---->  P5 column 3, row A   (ball D6)
   SDA         ---->  P5 column 4, row A   (ball D7)
```

- **P2 stays completely free**, so the ESP32-C3 of the WiFi project (UART on P2 columns 1 and 2, GND on column 5)
  can stay connected.
- **Check GND and 3V3 on your board's silkscreen** before you power it. Each PMOD-shaped spot has 4 signals, then
  GND, then 3V3. On P5's left part the spot is mirrored: signals on columns 3–6, GND on column 2, 3V3 on column 1.
  This is the same pattern as P2 (columns 1–4, GND 5, 3V3 6) and as P3's right part, where your LCD works.
- The SHT21 is a **3.3 V** part. Typical boards (GY-21, HTU21D, Si7021 breakouts) take 3.3 V on VIN and carry
  **10 kΩ pull-ups** on SCL and SDA. The FPGA also turns on its internal pull-ups on both pins, which are weak
  (tens of kΩ). If your board has no pull-ups, add 4.7–10 kΩ from SCL and from SDA to 3V3.
- HTU21D and Si7021 boards use the same address (0x40) and the same commands, so they work too.
- The **LCD** stays where it worked in the throw project: header **P3**, right half, the module's signal row on
  row B (placement 4).

## 2. Quick start

1. Wire the sensor (above), plug in the LCD, connect the board with a USB-C cable.
2. Copy `fpga/IceSugarProTop.bit` onto the iCELink drive, or run:

   ```bash
   icesprog fpga/IceSugarProTop.bit
   ```

3. Open a terminal **at 115200 baud** (the default 9600 gives garbage):

   ```bash
   picocom -b 115200 /dev/ttyACM0
   ```

4. The LCD shows the first reading within a quarter of a second, then a new one every 10 s. The terminal shows the
   same readings:

   ```
   FreeRTOS V11.1.0 on RV32IMF (5-stage pipeline, FPU, Chisel) on iCESugar-Pro: SHT21 temperature and humidity
   Sensor on P5 (SCL column 3, SDA column 4, row A), LCD on P3 (placement 4). A reading every 10 s; help for more.
   #1  0:00:00  T = 23.44 C  RH = 41.26 %
   #2  0:00:10  T = 23.46 C  RH = 41.30 %
   > read
   #3  0:00:14  T = 23.46 C  RH = 41.31 %
       (sensor words T 0x6668, RH 0x60ce; converted on the FPU in 23 clock cycles)
   >
   ```

   The LCD shows the temperature large in orange and the humidity in cyan. Its bottom line shows the reading
   number, the time since start and the period.

   ![no sensor](doc/lcd_no_sensor.png)

   Without the sensor, or with a wiring fault, the values become `--.--`. The status line turns red and names
   the problem ("no sensor", "I2C bus stuck", "CRC error", "timeout"). The terminal gives the full message, and the
   firmware keeps trying every period, so it recovers once the sensor is connected.

The RGB LED is green after a good reading and red after a failed one. If all three colours **blink fast together**,
the firmware has stopped on a fault.

## 3. Commands

| You type | Effect |
|---|---|
| `read` | a reading at once, with the sensor's raw 16-bit words and the FPU time; the 10 s schedule does not move |
| `period 30` | a reading every 30 s (2 to 3,600 s), starting now; `period` alone shows the period |
| `log off` / `log on` | the periodic readings only on the LCD, or also on the terminal (default) |
| `pos <k>`, `pos` | use LCD placement k (1 to 4) / show the placement in use |
| `search` | try the LCD placements in turn, 3 s each, if the module was moved |
| `turn` | turn the LCD picture by 180° |
| `help` or `?` | the list |

A reading can arrive while you type a command. The firmware then clears the line, prints the reading, and puts the
prompt and your half-typed text back, so you can go on typing.

The minimum period is 2 s. The SHT21 heats itself if it measures more than about 10 % of the time, and each
reading takes 0.12 s.

## 4. The firmware: three tasks

```
 sensor task (priority 3)                 display task (priority 2)               console task (priority 1)
 every PERIOD s, or on "read":            waits on xEventQueue:                   polls the UART all the time:
   I2C: start T measurement                 EV_MEASURE -> LCD + report text  ---->  sends text (xReplyQueue)
   vTaskDelay(90 ms) ............ sleeps    EV_LINE    -> command                   echo, line editing
   I2C: read T + CRC                        (read / period: notifies the             finished line -> EV_LINE
   I2C: start RH measurement                 sensor task)                                     |
   vTaskDelay(40 ms) ............ sleeps          ^                                           |
   I2C: read RH + CRC                             |                                           |
   T, RH on the FPU                               |                                           |
   EV_MEASURE ------------------> xEventQueue <---+-------------------------------------------+
```

- **sensor** (`vSensorTask`): soft-resets the sensor at start, then measures. It runs one period after the
  previous periodic reading, or at once when the display task notifies it (`xTaskNotify`: `read`, or a new
  `period`). The I2C transfers take about 0.4 ms each. While the sensor measures (85 ms for T, 29 ms for RH), the
  task **sleeps** in `vTaskDelay`, so the other tasks run. The sensor is used in "no hold master" mode: it does not
  acknowledge its read address until it is done. If that ever happens, the task sleeps 10 ms more and asks again,
  up to 10 times. Each result goes into the event queue as one `Event_t`: number, time, status, raw words, T, RH
  and the FPU time.
- **display** (`vDisplayTask`): the only task that touches the LCD. It waits on **one queue** for whatever comes
  first, a reading from the sensor task or a command line from the console. It draws the readings: the labels
  once, then only the numbers, so the screen does not flicker. It formats the report and executes the commands.
- **console** (`vConsoleTask`): as in the throw project. It owns the UART, echoes and edits the line, and sends the
  display task's text.

**The I2C master in software.** The FPGA has no I2C controller, only the register:

| Register `I2C` (0x1000001C) | Write | Read |
|---|---|---|
| bit 0 | SCL: 1 = released (pulled up), 0 = driven low | as written |
| bit 1 | SDA: 1 = released, 0 = driven low | as written |
| bit 2 | | the level on the SCL pin |
| bit 3 | | the level on the SDA pin |

The firmware makes START, STOP, 8 data bits and the acknowledge bit by writing this register. It waits 125 clock
cycles (5 µs) between edges, timed with `mcycle`. Releasing SCL waits until the pin is really high, so a device
that stretches the clock is followed. At start, `prvI2cRecover` clocks out a sensor left in the middle of a byte
(for example after you reprogram the FPGA during a transfer).

**Checks on every reading:** the address and command acknowledges, the measurement time, the **CRC-8** of each
word (polynomial x⁸ + x⁵ + x⁴ + 1), and the status bits (bit 1 = 0 for T, 1 for RH). A failed check gives an error
reading (`--.--`) instead of a wrong number.

**Floating point:** the conversion is 3 single-precision operations per value on the FPU, about 23 clock cycles for
both. Each task switch saves and restores f0–f31 and fcsr, as in the throw project. The values are printed with 2
decimals, rounded on the FPU. The SHT21 resolves 0.01 °C and 0.04 % RH; its accuracy is ±0.3 °C and ±2 % RH.

## 5. The system

| Block | Details |
|---|---|
| Clock | 25 MHz oscillator (P6), used directly |
| Core | RV32IMF 5-stage pipeline, sequential FPU, machine timer interrupt; reset pc 0x80000000 |
| RAM | 32 KiB at 0x80000000: instructions and data, loaded with the firmware by the bitstream |
| CLINT | mtimecmp at 0x02004000, mtime at 0x0200BFF8, 1 MHz; FreeRTOS tick 10 ms |
| LED | 0x10000000: bits 2:0 = {blue, green, red} |
| UART | 115200 baud 8N1 on the iCELink serial port (B9 TX, A9 RX) |
| LCD | SPI + RESET on P3 (0x10000010–18), as in the throw project |
| **I2C** | **0x1000001C**, SCL on D6 and SDA on D7 (P5 columns 3 and 4, row A), open drain with pull-ups |

Memory: the image is 24,972 bytes (code, the font, the text). `.bss` holds the 5 KiB FreeRTOS heap (three task
stacks, the event queue), the line and echo buffers, and the 1 KiB interrupt stack. Total **32,556 of the 32,768
bytes**, which leaves little room for bigger additions.

Last build (Yosys, nextpnr-ecp5 with `--seed 2`, ecppack):

| Resource | Used | Of |
|---|---|---|
| LUT4 | 14,554 (60 %) | 24,288 |
| Flip-flops | 3,904 (16 %) | 24,288 |
| DP16KD block RAM | 32 (they carry the firmware image) | 56 |
| MULT18X18D | 4 | 28 |
| I/O pins | 24 (the throw project's 22 + SCL, SDA) | 197 |

Maximum frequency **26.97 MHz**, constraint 25 MHz: **pass**, margin 8 %. The critical path is inside the FPU, as
in the throw project; the I2C port adds a register and two synchronising flip-flops. The margin depends on the
placement seed: seeds 1, 2 and 3 gave 25.86, 26.97 and 26.38 MHz. A first trial with the default placement gave
24.03 MHz, which fails, so if you rebuild, check the "Max frequency" line in `fpga/build/nextpnr.log` (or run
`make report`) and try another `SEED=` if it fails.

## 6. Building it yourself

Tools: clang and ld.lld with the RISC-V target (or a GNU RISC-V toolchain, `make GCC=1`), Python 3, Java 11+ and
sbt, Yosys, nextpnr-ecp5 and ecppack (or `make YOWASP=1`). In the `fpga` folder:

```bash
make
```

This builds the firmware, generates the Verilog with the firmware in the RAM, and runs Yosys, nextpnr-ecp5 and
ecppack. The pin constraints (`fpga/icesugar_pro.lpf`) are generated by `python3 tools/headers.py`.

## 7. How it was checked

1. **The firmware against a simulated sensor** (`tools/sht_check.py`). The real `freertos.hex` runs on the
   instruction-level simulator (`tools/rvsim.py`). A bit-level SHT21 model (`tools/sht21model.py`) sits on the
   I2C register, and the ST7735S model on placement 4. Over 30 s of board time it runs 9 steps:
   - start-up: soft reset first, reading #1 at 0:00:00;
   - reading #2 arriving by itself 10 s later, with new values (−5.50 °C, and humidity above 100 % shown as
     100.00);
   - `read`, with the raw words checked, and the periodic schedule kept (#4 at 0:00:20);
   - the sensor unplugged (`--.--`, "no sensor" in red, red LED);
   - a wrong CRC;
   - `period 2` (readings 2 s apart);
   - `log off` (the LCD keeps counting, the terminal stays quiet);
   - a reading arriving while a command is half typed (the prompt and the text come back; finishing the line
     works);
   - `help`, `pos`, an unknown command, periods out of range.

   Every number is compared with the firmware's formula computed in binary32. The LCD is read back from the
   model's pixels after each reading: digits, degree sign, labels, status line and colours.

   **Pass**: 19 sensor results, no read too early, no lost byte, 3,028 timer interrupts. The model also measures
   the bus timing at board speed: SCL high ≥ 5.44 µs, low ≥ 5.40 µs (I2C standard mode needs 4.0 and 4.7 µs), about
   92 kHz. This check found one inefficiency, now fixed: `pdMS_TO_TICKS(85)` rounds down, so the firmware asked
   about one tick too early, and the sensor refused once per measurement (the retry hid it). The firmware now waits
   at least the full measurement time.

   ```bash
   python3 tools/sht_check.py --png /tmp/lcd
   ```

2. **The I2C port in the system** (`I2cSocSpec`, **pass**): a program on the core drives the open-drain outputs and
   reads the pin levels back through the two synchronising flip-flops. Both lines are released after reset.

3. **The whole system, cycle by cycle, with the sensor on the I2C pins** (`FpgaFreeRtosSpec`, "read the SHT21").
   The generated hardware (core, FPU, timer interrupt, RAM, CLINT, UART, I2C port) runs the firmware built without
   LCD drawing and with a 5 times shorter I2C bit (`freertos_nolcd.hex`). A Scala SHT21 model (`Sht21Model`) is on
   the I2C pins. Run (100,126 cycles, 81 minutes):
   - the banner;
   - the soft reset;
   - the temperature word `66 68` and the humidity word `60 ce`, each with its CRC `0d`;
   - "`#1  0:00:00  T = 23.44 C  RH = 41.26 %`" on the UART, equal to the Scala binary32 model;
   - no read before the measurement time.

   Every functional check passed. The run then reported a failure on the **test's own** timing threshold, which
   was wrong: it expected each SCL phase to last two `I2C_HALF` waits (≥ 45 cycles). The firmware waits one per
   phase, and the measured 41 cycles high and 37 low are correct (the board build gives the 5.4 µs above). The
   threshold is corrected to one `I2C_HALF`. **The test has not been run again since that correction** (81
   minutes).

   This run was made before the sensor moved from P2 to P5. The move changes only the pin constraints and the
   banner and error texts, not the system this test simulates. `sht_check.py` (item 1) was rerun after the move:
   **pass**.

   ```bash
   sbt "testOnly rv32i.FpgaFreeRtosSpec -- -z SHT21"
   ```

4. **The hardware build:** synthesis, placement and routing complete; the I2C pins become `BB` buffers on D6 and D7;
   timing passes at 25 MHz (26.97 MHz, seed 2); ecppack produces the bitstream.

**Not done:**
- **This bitstream has not been run on a board, and no real SHT21 has been connected.** The core, the LCD and the
  terminal are those of the throw project, which works on your board. The new parts (the I2C pins, the driver,
  the tasks) are checked only in simulation, against models written from the datasheet.
- The core and FPU regression tests of the earlier projects were not rerun: the core is unchanged.
- The LCD start-up part of `FpgaFreeRtosSpec` (about 70 minutes before this project; the firmware's start screen is
  the same) was not rerun.

## 8. Files

| Path | Contents |
|---|---|
| `firmware/main.c` | **The application**: the I2C master (`prvI2c...`), the SHT21 driver (`prvShtMeasure`, `prvCrc8`), the FPU conversion (`prvConvert`), the tasks `sensor`, `display` and `console`, the screens, the commands |
| `firmware/` | Also `FreeRTOSConfig.h`, `start.S`, `link.ld`, `lib.c`, `Makefile`, `placements.h`, `font8x16.h`, FreeRTOS V11.1.0 (with the FP context extension), the built `freertos.elf` / `.hex` / `.lst` and `freertos_nolcd.hex` (for the system test) |
| `src/main/scala/rv32i/IceSugarPro.scala` | **The system with the I2C port** (`I2cPins`, the `BB` pad buffers in `IceSugarProTop`) |
| `src/main/scala/rv32i/` | Also the core (`Core.scala`, `CsrFile.scala`), the F extension, the LCD port, the UART, the header tables |
| `src/test/scala/rv32i/I2cSocSpec.scala` | The I2C register and pins in the system |
| `src/test/scala/rv32i/FpgaFreeRtosSpec.scala`, `Sht21Model.scala` | The real firmware on the whole system, cycle by cycle, with a bit-level SHT21 model |
| `src/test/scala/rv32i/` | Also the core, FPU, interrupt and LCD tests of the earlier projects |
| `tools/sht_check.py` | **The firmware test**: a 9-step session on the simulator with the sensor and LCD models |
| `tools/sht21model.py` | The SHT21 on the I2C bus, bit by bit, with a timing check |
| `tools/rvsim.py`, `tools/lcdmodel.py` | The instruction-level simulator (now with the I2C register) and the LCD model |
| `tools/headers.py`, `tools/mkfont.py` | The header tables and pin constraints, the font |
| `fpga/` | `Makefile`, `icesugar_pro.lpf` (with `i2c_scl`, `i2c_sda`), `IceSugarProTop.bit`, `AllPinTest.bit`, `build/` |
| `doc/` | LCD pictures from the model |
| `DESIGN_NOTES.md`, `PINTEST.md` | The core's design notes; the header pin test |
