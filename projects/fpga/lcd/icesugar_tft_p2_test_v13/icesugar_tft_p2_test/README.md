# iCESugar-Pro P2 / PMOD-TFTLCD v1.1 diagnostic (experimental)

**This package contains source and a build script, NOT a validated bitstream.**

## Physical connections — MUST verify before power/programming

TFT schematic J2: 1 CS, 2 MOSI, 3 NC, 4 CLK, 5 GND, 6 3V3, 7 3V3, 8 GND, 9 NC, 10 NC, 11 RS, 12 NC.

Extension board P2 leftmost 6 columns (as viewed in supplied pinout):

| Column | Upper | Lower |
|---|---|---|
|1|E2|E1|
|2|D1|D2|
|3|C1|B2|
|4|B1|A2|
|5|GND|GND|
|6|3V3|3V3|

**Conditional orientation:** J2 pins 1..6 top row from left to right, J2 pins 12..7 bottom row from left to right. Then CS=E2, MOSI=D1, CLK=B1, RS=D2. If the display is flipped, these GPIO assignments are wrong. Check connector pin-1 marks and power/GND alignment using the hardware documentation and a multimeter with power disconnected. White backlight is NOT proof of safe wiring.

## LCD controller unknown

The supplied PMOD-TFTLCD v1.1 PDF specifies the TFT SPI nets but does **not** identify the TFT controller IC. The provided Verilog uses common MIPI-DCS commands (software reset, sleep out, RGB565, address window, display on, memory write) to attempt to paint the first 240x320 region red. **It may not work** for controllers needing a vendor-specific initialization sequence, differing geometry, or reset timing. A white screen after programming is not conclusive evidence of wrong wiring.

The touch controller J3 (XPT2046) is independent and is not used.

## Clock/device parameters

The test design assumes an external **25 MHz** FPGA clock. The uploaded iCESugar-Pro v1.3 schematic confirms LFE5U-25F-6BG256C (nextpnr device `25k`, package `CABGA256`) and CLK_25MHz on ECP5 pin `P6`. `build.sh` now uses these as defaults.

## Build on Ubuntu

Install `yosys`, `nextpnr-ecp5`, and `ecppack` (Project Trellis), then:

```bash
cd icesugar_tft_p2_test
./build.sh
```

Produces `tft_spi_test.bit` if tools and constraints are valid. Program it using the **board's documented programmer command**. Do not assume a programming command or use an unverified bitstream.

## Test sequence

1. Disconnect power; check J2 pin-1 orientation and 3V3/GND against P2.
2. The FPGA device, package, and clock pin are verified from the iCESugar-Pro v1.3 schematic. Inspect `.lpf` and verify the physical TFT connector orientation.
3. Build; program using official board method.
4. Power-cycle to reset TFT (J2 has no reset control).
5. Allow >0.5s; if controller understands the generic sequence, the screen should turn red.
6. If still white, check SPI CS/SCLK/MOSI/RS on the P2 pins with a logic analyzer and identify the TFT controller before modifying initialization.

## Technical note

SPI mode 0, 25 MHz / 16 = 1.5625 MHz; 150ms power-up delay, 120ms sleep-out delay. The driver continuously streams 240x320 RGB565 red pixels once, then stops.

## Updated against iCESugar-Pro v1.3 schematic

- ECP5: LFE5U-25F-6BG256C
- nextpnr: `--25k --package CABGA256`
- oscillator: 25 MHz, FPGA package pin P6
- The TFT GPIO pinout is still CONDITIONAL on the J2 orientation and has not been electrically verified.
- Tools to generate a compiled bitstream are not installed in the preparation environment.
