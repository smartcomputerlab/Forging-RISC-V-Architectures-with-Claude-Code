# LoRa AES receiver: iCESugar-Pro, RV32IMF, MicroPython, SX1278, LCD

The receiving side of the SHT40 + MAX44009 LoRa station. A second iCESugar-Pro with an SX1278 modem listens on
the sender's channel and decrypts each 32-byte AES-128 packet. It checks the packet, then shows the
**temperature, humidity and luminosity** on the 0.96-inch PMOD-LCD, together with the packet number, RSSI, SNR,
the time since the last packet and the lost-packet count.

![receiver LCD (simulated)](test/lcd_receiver.png)

## Files

| file | what it is |
|---|---|
| `icesugar_pro_lora_receiver.bin` | **the flash file, 433.0 MHz** (SX1278): bitstream + MicroPython firmware + receiver application |
| `icesugar_pro_lora_receiver_868.bin` | **the flash file, 868.0 MHz** (SX1276): the same with `FREQ = 868000` |
| `src/app.py` | the receiver application (embedded, started at boot) |
| `src/lora.py` | SX1278 driver: continuous receive, FIFO read, RSSI/SNR, CRC check, modem watchdog |
| `src/help.txt` | the text of `help()` |
| `tools/patch.py` | builds the flash file from the sender's flash file and the three files above |
| `tools/rvsim.c` | two-board simulator (RV32IMF + UART, LCD, I2C sensors, SX1278 and the air between them) |
| `tools/run_tests.sh`, `tools/mkpkt.py` | the test scenario below |
| `test/` | log and LCD snapshots of that scenario |

## How it was made

The flash file is the sender's own `icesugar_pro_micropython.bin` with only the embedded Python replaced. The
FPGA bitstream (RV32IMF Chisel core, SDRAM, UART, SPI to the LCD and the modem, I2C) is unchanged, and so is
the MicroPython 1.24.1 firmware, including `board` and `cryptolib`.

The firmware keeps `help`, `lora.py` and `app.py` as NUL-terminated strings in fixed slots and compiles them at
boot. `patch.py` writes the new texts into those slots and pads them with NULs. It then recomputes the image
checksum in the header at 0x100000 (`'MPY1'`, length, checksum = rotate-left-1 then XOR over the 32-bit words,
load address 0x80000000).

```bash
python3 tools/patch.py sender.bin src/help.txt src/lora.py src/app.py icesugar_pro_lora_receiver.bin
```

Slots: help 975 of 981 bytes, lora.py 4001 of 4044, app.py 8034 of 9020.

## Hardware

Exactly the same board, modules and wiring as the sender (same bitstream, so same pins):

- **SX1278** (Ra-01/Ra-02 or similar, 433 MHz) **or SX1276** (RFM95W-868, Ra-01H or similar, 868 MHz) on **P2**:
  SPI, RESET, DIO0. DIO0 is optional, because the driver also polls RegIrqFlags. Both chips have the same pins,
  registers and version (0x12). The SX1278 only covers 137 to 525 MHz, so 868 MHz needs an SX1276.
- **PMOD-LCD 0.96"** (ST7735, 160 × 80) on **P3**, right half, placement 4 (`board.lcd_init(3)`).
- I2C sensors on P5: **not needed** on the receiver.
- An **antenna** on the modem. Never run it without one.

## Flashing

Flash it the same way as the sender: copy `icesugar_pro_lora_receiver.bin` to the iCELink USB drive of the
iCESugar-Pro, or run

```bash
icesprog icesugar_pro_lora_receiver.bin
```

Open the USB serial port, as for the sender, to see the terminal output.

## What it does

The radio settings match the sender: 433.0 MHz (or 868.0 MHz), SF7, 125 kHz, CR 4/5, explicit header, CRC on, preamble 8,
sync word 0x12. The modem stays in **continuous RX**. DIO0 is mapped to RxDone, and the packet is read from the
FIFO from `RegFifoRxCurrentAddr`. Packets with a bad LoRa CRC are dropped.

Each packet is decoded exactly as the sender builds it:

```python
n, name, lux, t, rh = struct.unpack("<i16s3f", cryptolib.aes(KEY, 1).decrypt(packet))   # AES-128 ECB
```

The packet is **refused** (red message on the LCD, line on the terminal, red LED) if:

- it is not 32 bytes;
- the name field is not `smartcomputerlab`: a wrong key (or another station) decrypts to noise there;
- its number is not larger than the last one accepted: an old or repeated packet (a replay).
  Number 1 is accepted as "sender restarted".

Gaps in the numbers are counted as **lost**. A NaN value (that sensor did not answer at the sender) is shown as
`--.--` in grey.

**LCD** (160 × 80):

```
 23.45°C temp          temperature, orange (scale 2)
 RH        56.70  %    humidity, cyan
 light    311.04  lx   luminosity, yellow
 #12 -71dBm 9dB   3s   packet no., RSSI, SNR (or "lost N"), seconds since it came: green just after a packet
```

The bottom line turns into a red message for problems: `CRC error`, `wrong key`, `old #4`, `12 bytes, not 32`,
`no packet for 37 s` (after 3 sender periods; the values then turn grey), `no SX1278 (P2)`.

**Terminal:**

```
#12  T = 23.45 C  RH = 56.70 %  L = 311.04 lx  RSSI -71 dBm  SNR 9.3 dB
LoRa: refused, wrong key (32 bytes, RSSI -71 dBm  SNR 9.3 dB): 0c05b30a...
```

**LED:** blue while waiting, green after a good packet, red after a problem.

The modem is checked every 2 s. If it is unplugged, the receiver says so. When it is plugged back in (or after a
brown-out), it is set up again and listening resumes.

**REPL** (Ctrl-C stops the application, Ctrl-D restarts it):

```python
app.got, app.lost, app.bad, app.last   # counters
app.unpack(packet)                     # -> (n, lux, t, rh) or ValueError
lora.receive()                         # None or (packet, rssi, snr)
app.run()                              # start again
```

**Changing the frequency:** set `FREQ` (in kHz) at the top of `src/lora.py`, set the same frequency in the sender
(e.g. `'frequency': 868E6`), and rebuild with `patch.py`. `begin()` derives the rest:
- RegFrf = f × 2¹⁹ / 32 MHz (868.0 MHz: `0xD90000`), computed in two parts to stay below 2³⁰;
- LowFrequencyModeOn is on below 779 MHz and off above;
- the RSSI offset is −164 below 779 MHz (LF port) and −157 above (HF port).

The ready-made `icesugar_pro_lora_receiver_868.bin` is this build with `FREQ = 868000`. In Europe, 868.0 to
868.6 MHz allows 25 mW and a 1 % duty cycle. One packet every 10 s (72 ms on air) uses 0.7 %.

If you change the key, change `KEY` in `src/app.py` **and** in the sender, and rebuild both with `patch.py`.
The sender's own source is in its flash file; the same tool works for it with its slot offsets.

## Tests

Everything was tested in `tools/rvsim.c`. It runs the **real firmware of both boards** instruction by
instruction (RV32IMF), with:

- models of the UART;
- the ST7735 LCD (snapshots as images);
- the I2C bus with an SHT40 and a MAX44009 for the sender;
- two SX1278 modems: registers, FIFO, TX/RX, IRQ flags, DIO0, time on air, and a check that both use the same
  frequency, SF, BW and sync word.

The sender is the unchanged flash file you sent. It measures 23.45 °C / 56.7 % / 311 lx and transmits every 10 s.

```bash
sh tools/run_tests.sh path/to/sender_icesugar_pro_micropython.bin
```

| case | result |
|---|---|
| sender → receiver, every 10 s | all packets decrypted, values equal to the sender's |
| packet with another key | refused, `wrong key` |
| LoRa CRC error | `CRC error`, packet dropped |
| replay of an old packet | refused (`old #4`); a replay of #1 is taken as a restart, see below |
| 12-byte packet | refused, `12 bytes, not 32` |
| T = NaN, jump to #10 | `--.--`, `6 lost` |
| sender stopped (Ctrl-C) | after 30 s `no packet for 30 s`, old values grey |
| sender restarted (Ctrl-D) | `#1 … (sender restarted)` |
| sender without sensors | all values `--.--` |
| weak signal (SNR −7.5 dB) | RSSI corrected: −128 dBm |
| SX1278 unplugged / plugged in again | `no SX1278 (P2)` / set up again, receiving |
| `help()`, Ctrl-C, Ctrl-D | work |
| 868.0 MHz sender → 868 MHz receiver | all packets received, RSSI with the HF offset |
| 868.0 MHz sender → 433 MHz receiver | nothing received (frequency differs), as expected |

The test also found a real bug, now fixed. This MicroPython build has no big integers, so a packet decrypted with
the wrong key could crash `struct.unpack` with `OverflowError: small int overflow`. The name is now checked
before the number is unpacked, and no packet can stop the receiver. The same limit broke 868 MHz:
`868000 * 2048` overflows, so RegFrf is now computed in two parts. The iCESugar sender's `lora.py` has the
same line; it only matters if that sender is moved to 868 MHz.

![test scenario](test/lcd_scenario.png)

These tests run in a simulator, not on the board. The timing and the radio are modelled, not measured.

## Security limits of this packet format

These come from the sender's format; the receiver cannot fix them alone:

- **ECB:** each 16-byte block is encrypted separately. The second block (end of the name + lux, T, RH) gives
  the same ciphertext whenever the values are the same, and an observer can see that.
- **No authentication tag:** the name check makes forged packets very unlikely, but it is not a real MAC.
- **Replays:** the growing packet number stops replays of old packets, except packet #1. That one cannot be
  told apart from a restarted sender. The counter also restarts when the receiver reboots.
- **Better:** AES-CCM/GCM or CBC + CMAC with a nonce, and a boot counter kept in flash by the sender. Both
  sides would need to change.
