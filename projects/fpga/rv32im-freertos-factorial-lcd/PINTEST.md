# Full header test: all 97 signal pins of P2 to P6

`fpga/AllPinTest.bit` is a test design for the iCESugar-Pro with no processor. It drives the **97 signal pins of the
extension headers P2, P3, P4, P5 and P6**: all HIGH (3.3 V), all LOW (0 V), or one at a time HIGH with all the others
LOW. The terminal says which pin is HIGH and where it is on the board. Ball R8 on P4 is not driven, because it is the
configuration flash's chip-select line. P1 carries no FPGA signals (all NC).

## Running it

1. Open the terminal **at 115200 baud**:

   ```bash
   picocom -b 115200 /dev/ttyACM0
   ```

2. Copy `fpga/AllPinTest.bit` onto the iCELink drive, or run:

   ```bash
   icesprog fpga/AllPinTest.bit
   ```

The terminal prints a short help text, then steps through the pins, 1 s each:

```
pin  1 of 97: F2  HIGH   P2 column 1 from the left, row A
pin  2 of 97: D1  HIGH   P2 column 2 from the left, row A
...
```

The first characters after programming may come out garbled: the board's USB serial bridge is still switching back
from programming. That is harmless; press `?` to see the help again.

| Key | Effect | RGB LED |
|---|---|---|
| `h` | **all 97 pins HIGH** (3.3 V) | white |
| `0` | all 97 pins LOW (0 V) | red |
| space | one pin HIGH at a time, 1 s each, in the order of the table below | blinks green |
| `n` / `p` | next / previous pin, held HIGH (the others LOW) | blue |
| `?` | the help text | |

To go back to the factorial design, load `fpga/IceSugarProTop.bit` again.

## Where the pins are

The board is seen as in Muse Lab's pin map, with the HDMI socket at the top. For P2, P3, P5 and P6, positions are
columns counted from the left, and row A is the row the map lists first. P4 stands vertically: positions are rows
counted from the top, and A/B are its left and right columns. Positions that hold GND, 3V3 or 5V are not listed.

```
P2 (top right)    col:  1   2   3   4   5    6    7   8   9   10  11  12  13  14   15
                  A:    F2  D1  C1  B1  GND  3V3  B3  GND B4  B5  B6  B7  B8  GND  3V3
                  B:    E1  C2  B2  A2  GND  3V3  A3  5V  A4  A5  A6  A7  A8  GND  3V3
P3 (top left)     A:    P7  R6  T4  T3  GND  3V3  T2  GND R1  P1  N1  M1  K1  GND  3V3
                  B:    T6  R5  R4  R3  GND  3V3  R2  5V  P2  N3  M2  L2  G2  GND  3V3
P5 (bottom left)  A:    3V3 GND D6  D7  D8   D9   D10 5V  D11 3V3 GND D12 D13 E12  E14
                  B:    3V3 GND C5  C6  C7   C8   C9  GND C10 3V3 GND C11 C12 C13  E13
P6 (bottom right) A:    3V3 GND F14 G14 H14  J14  K14 5V  L14 3V3 GND M12 N13 N12  P11
                  B:    3V3 GND F13 G13 H13  J13  K13 GND L13 3V3 GND M13 P14 P13  P12
P4 (left side)    row:  1   2   3   4   5    6    7   8   9   10  11  12  13  14   15
                  A:    3V3 GND R7  D5  D4   E4   F4  GND G4  3V3 GND K4  H3  K3   NC
                  B:    3V3 GND R8* C4  C3   E3   F3  5V  G3  3V3 GND J4  J3  J2   NC
```

`*` R8: flash chip select, not driven.

## Test 1: does every pin work? (module unplugged)

1. Press `h`: all 97 pins go to 3.3 V.
2. Multimeter on DC volts, black probe on any **GND** pin of the same header. First touch a **3V3** pin with the red
   probe: about 3.3 V (this checks the meter and the probes).
3. Touch the signal pins one after the other: each should read about **3.3 V**. Note any that reads 0 V.
4. Press `0`: all of them should read about 0 V.

If some pins stay at 0 V after `h`, write down which (header, row and column): those pins do not reach the header
on your board.

## Test 2: where does the LCD module sit? (module plugged in)

The module's TFT header J2 carries CS on pin 1, MOSI on pin 2, SCK on pin 4, RS on pin 11 (opposite pin 2), GND on
pins 5 and 8, 3V3 on pins 6 and 7.

1. Press `h`. Black probe on **J2 pin 5 (GND)**, red probe on **J2 pin 1 (CS)**, on the module, at the J2 solder
   joint. It should read 3.3 V. If it reads 0 V, the module's CS pin does not touch any driven pin: check the module
   is pushed fully onto the header.
2. Press `0` (CS goes to 0 V), then press `n` repeatedly: each press holds the next pin HIGH and the terminal names
   it. Stop when J2 pin 1 reads 3.3 V, and **note the line the terminal shows**: that is where the module's pin 1 is.
3. Do the same for J2 pins 2, 4 and 11 (`p` goes back one pin).

Send me the four lines (for J2 pins 1, 2, 4, 11). With them I can set the factorial design to exactly those pins.

## Without a multimeter

The factorial bitstream `fpga/IceSugarProTop.bit` now tries the LCD at all 17 possible placements on P2 to P6
(9 PMOD-shaped spots, each in two orientations). Each placement draws its own number on the welcome screen, so
**whatever the screen shows tells you the placement**, with no measuring. The start-up takes about 5 s, because
everything is drawn 17 times; then type `pos <number>` to drive only that placement.
