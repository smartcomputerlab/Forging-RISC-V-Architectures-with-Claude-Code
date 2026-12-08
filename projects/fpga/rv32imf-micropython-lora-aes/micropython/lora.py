# SX1278 LoRa modem on P2 (SPI), in MicroPython: the driver of the FreeRTOS LoRa project, register by register.
# Settings: 433.0 MHz, spreading factor 7, bandwidth 125 kHz, coding rate 4/5, explicit header, CRC on, preamble 8,
# sync word 0x12, +17 dBm on PA_BOOST: the defaults of the usual Arduino "LoRa" library, so a standard receiver
# gets the packets.
#   lora.begin()            reset, check the chip (RegVersion 0x12), LoRa mode, the settings; True if found
#   lora.send("text")       one packet (at most 64 bytes); returns the time until TxDone in ms; OSError on a problem
#   lora.read(reg), lora.write(reg, value)   one register
import board

MAX = 64                         # the longest packet sent (the receiver's limit)
SETUP = (
    0x09, 0x8F,                  # RegPaConfig: PA_BOOST pin, +17 dBm
    0x0E, 0x00,                  # RegFifoTxBaseAddr: the whole FIFO for sending
    0x1D, 0x72,                  # RegModemConfig1: bandwidth 125 kHz, coding rate 4/5, explicit header
    0x1E, 0x74,                  # RegModemConfig2: spreading factor 7, CRC on
    0x26, 0x04,                  # RegModemConfig3: AGC on
    0x20, 0x00, 0x21, 0x08,      # RegPreamble: 8 symbols
    0x39, 0x12,                  # RegSyncWord: 0x12, private networks
    0x40, 0x40,                  # RegDioMapping1: DIO0 = TxDone
    0x01, 0x89,                  # RegOpMode: LoRa, standby
)
version = 0                      # RegVersion read by begin(): 0x12 for the SX1276/77/78/79


def write(reg, v):
    board.lora_xfer(bytes((reg | 0x80, v)))          # address bit 7 = 1: write


def read(reg):
    return board.lora_xfer(bytes((reg & 0x7F, 0)))[1]


def begin(freq_khz=433000):
    """reset the modem and set it up; True if an SX127x answers"""
    global version
    board.lora_reset(True)                              # RESET low for at least 100 us
    board.sleep_ms(1)
    board.lora_reset(False)
    board.sleep_ms(5)                                   # 5 ms before the chip is ready
    version = read(0x42)
    if version != 0x12:
        return False
    write(0x01, 0x08)                                   # sleep (FSK), low-frequency band
    write(0x01, 0x88)                                   # sleep, LoRa mode: only changeable in sleep
    frf = freq_khz * 2048 // 125                        # RegFrf = f * 2^19 / 32 MHz (433.0 MHz: 0x6C4000)
    write(0x06, frf >> 16)
    write(0x07, (frf >> 8) & 0xFF)
    write(0x08, frf & 0xFF)
    for i in range(0, len(SETUP), 2):
        write(SETUP[i], SETUP[i + 1])
    return True


def send(data):
    """one packet; returns the ms until TxDone; OSError if there is no modem or TxDone does not come in 2 s"""
    if isinstance(data, str):
        data = bytes(data, "ascii")
    global version
    if version == 0x12:
        version = read(0x42)                            # still there? (unplugged, MISO reads 0xFF: every flag
    if version != 0x12:                                 # would look set, and a packet would seem sent)
        version = 0
        raise OSError("no SX1278 found (check P2)")
    data = data[:MAX]                                   # never more than MAX bytes on the air
    write(0x01, 0x89)                                   # standby
    write(0x0D, 0x00)                                   # RegFifoAddrPtr: the start of the TX area
    board.lora_xfer(b"\x80" + data)                     # the payload into the FIFO, one burst
    write(0x22, len(data))                              # RegPayloadLength
    write(0x12, 0xFF)                                   # RegIrqFlags: clear
    t0 = board.ticks_ms()
    write(0x01, 0x8B)                                   # TX; the modem returns to standby by itself
    while not board.lora_dio0() and not read(0x12) & 0x08:      # TxDone: DIO0, or RegIrqFlags bit 3
        if (board.ticks_ms() - t0) & 0x3FFFFFFF > 2000:
            write(0x01, 0x89)
            raise OSError("TX not done in 2 s")
        board.sleep_ms(1)
    write(0x12, 0xFF)
    return (board.ticks_ms() - t0) & 0x3FFFFFFF
