# MicroPython for an ESP32 (or ESP32-C3) with an SX1276/77/78 LoRa modem: the receiver of the iCESugar-Pro station's
# encrypted packets (rv32imf-micropython-lora-aes).
#
# Each packet is 32 bytes: struct "<i16s3f" (packet number, 16-byte name, light lux, temperature C, humidity %),
# encrypted with AES-128 in ECB mode with KEY. This program sets the modem up with the station's radio settings
# (433.0 MHz, SF7, 125 kHz, CR 4/5, explicit header, CRC on, sync word 0x12), listens all the time, and for each
# packet with a good CRC and 32 bytes: decrypts it, unpacks it, prints the values with RSSI and SNR, and notes
# packets that were missed (a gap in the numbers) or came twice.
#
# Pins: set them below for your board. The defaults are those of the TTGO LoRa32 (and many "ESP32 + SX1278"
# boards): SCK 5, MISO 19, MOSI 27, NSS 18, RST 14 (or 23), DIO0 26. Heltec WiFi LoRa 32 (V2): the same, RST 14.
#
# Use: copy to the ESP32 as main.py (mpremote cp receiver/main.py :main.py), reset, watch the REPL.

import struct
import cryptolib
from machine import Pin, SPI
try:
    from time import sleep_ms, ticks_ms
except ImportError:                                    # CPython (tests)
    import time
    def sleep_ms(ms):
        time.sleep(ms / 1000)
    def ticks_ms():
        return int(time.monotonic() * 1000)

# ---- settings
KEY = b"\xa4\x52\xad\x0e\x65\x37\x48\x23\xdf\x28\xad\x30\xe7\x5d\x6f\x31"   # the station's AES-128 key (micropython/app.py, KEY)
FORMAT = "<i16s3f"
PIN_SCK, PIN_MISO, PIN_MOSI, PIN_NSS, PIN_RST, PIN_DIO0 = 5, 19, 27, 18, 14, 26
FREQ_KHZ = 433000

# ---- SX127x registers (LoRa mode)
REG_FIFO, REG_OP_MODE, REG_FIFO_ADDR_PTR, REG_FIFO_RX_BASE = 0x00, 0x01, 0x0D, 0x0F
REG_FIFO_RX_CURRENT, REG_IRQ_FLAGS, REG_RX_NB_BYTES = 0x10, 0x12, 0x13
REG_PKT_SNR, REG_PKT_RSSI, REG_VERSION = 0x19, 0x1A, 0x42
IRQ_RX_DONE, IRQ_CRC_ERROR = 0x40, 0x20
SETUP = (
    0x0F, 0x00,                  # RegFifoRxBaseAddr: the whole FIFO for receiving
    0x0C, 0x23,                  # RegLna: maximum gain, boost on (HF/LF as the chip allows)
    0x1D, 0x72,                  # RegModemConfig1: bandwidth 125 kHz, coding rate 4/5, explicit header
    0x1E, 0x74,                  # RegModemConfig2: spreading factor 7, CRC on
    0x26, 0x04,                  # RegModemConfig3: AGC on
    0x1F, 0xFF,                  # RegSymbTimeoutLsb (not used in continuous receive)
    0x20, 0x00, 0x21, 0x08,      # RegPreamble: 8 symbols
    0x39, 0x12,                  # RegSyncWord: 0x12, as the station
    0x40, 0x00,                  # RegDioMapping1: DIO0 = RxDone
)

spi = nss = None


def write(reg, v):
    nss.value(0)
    spi.write(bytes((reg | 0x80, v)))
    nss.value(1)


def read(reg):
    nss.value(0)
    spi.write(bytes((reg & 0x7F,)))
    v = spi.read(1)[0]
    nss.value(1)
    return v


def read_fifo(n):
    nss.value(0)
    spi.write(bytes((REG_FIFO,)))
    data = spi.read(n)
    nss.value(1)
    return data


def begin():
    """reset, check, LoRa mode, the settings, continuous receive"""
    global spi, nss
    spi = SPI(1, baudrate=2000000, polarity=0, phase=0, sck=Pin(PIN_SCK), mosi=Pin(PIN_MOSI), miso=Pin(PIN_MISO))
    nss = Pin(PIN_NSS, Pin.OUT, value=1)
    rst = Pin(PIN_RST, Pin.OUT, value=0)
    sleep_ms(1)
    rst.value(1)
    sleep_ms(5)
    v = read(REG_VERSION)
    if v != 0x12:
        raise OSError("no SX127x found (RegVersion 0x%02x): check the pins" % v)
    write(REG_OP_MODE, 0x08)                    # sleep (FSK), low-frequency band
    write(REG_OP_MODE, 0x88)                    # sleep, LoRa mode
    frf = FREQ_KHZ * 2048 // 125                # f * 2^19 / 32 MHz
    write(0x06, frf >> 16)
    write(0x07, (frf >> 8) & 0xFF)
    write(0x08, frf & 0xFF)
    for i in range(0, len(SETUP), 2):
        write(SETUP[i], SETUP[i + 1])
    write(REG_OP_MODE, 0x85)                    # LoRa, receive continuous


def decode(pkt):
    """(n, name, lux, t, rh) from a 32-byte packet"""
    n, name, lux, t, rh = struct.unpack(FORMAT, cryptolib.aes(KEY, 1).decrypt(pkt))
    return n, name.rstrip(b"\x00"), lux, t, rh


def poll():
    """a received packet: (data, rssi, snr) or (None, reason, None) for a bad one, or None if nothing came"""
    flags = read(REG_IRQ_FLAGS)
    if not flags & IRQ_RX_DONE:
        return None
    write(REG_IRQ_FLAGS, 0xFF)                  # clear
    if flags & IRQ_CRC_ERROR:
        return None, "CRC error", None
    n = read(REG_RX_NB_BYTES)
    write(REG_FIFO_ADDR_PTR, read(REG_FIFO_RX_CURRENT))
    data = read_fifo(n)
    snr = (read(REG_PKT_SNR) ^ 0x80) - 0x80     # signed, in 0.25 dB
    rssi = read(REG_PKT_RSSI) - 164             # dBm, low-frequency port (433 MHz)
    return data, rssi, snr / 4


def show(n, name, lux, t, rh):
    f = lambda v, u: "--" if v != v else ("%.2f %s" % (v, u))      # NaN: the sensor did not answer
    return "#%d %s: T %s, RH %s, light %s" % (n, name.decode(), f(t, "C"), f(rh, "%"), f(lux, "lx"))


def main():
    begin()
    print("listening: %.1f MHz, SF7, 125 kHz, sync 0x12; packets %s, AES-128 ECB" % (FREQ_KHZ / 1000, FORMAT))
    last = None
    while True:
        got = poll()
        if got is None:
            sleep_ms(10)
            continue
        data, rssi, snr = got
        if data is None:
            print("packet dropped:", rssi)
            continue
        if len(data) != 32:
            print("packet of %d bytes: not from the station" % len(data))
            continue
        n, name, lux, t, rh = decode(data)
        if not all(32 <= c < 127 for c in name):      # a wrong key gives random bytes, not a name
            print("a 32-byte packet that does not decrypt to the station's format (another key?)")
            continue
        note = ""
        if last is not None:
            if n == last:
                note = "  (the same packet again)"
            elif n > last + 1:
                note = "  (%d missed)" % (n - last - 1)
            elif n < last:
                note = "  (the station restarted)"
        last = n
        print("%s   RSSI %d dBm, SNR %.1f dB%s" % (show(n, name, lux, t, rh), rssi, snr, note))


if __name__ == "__main__":
    main()
