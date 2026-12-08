# SX1278 LoRa modem on P2 (SPI), in MicroPython: the receiver's driver, register by register.
# The sender's settings: 433.0 MHz, SF7, 125 kHz, CR 4/5, explicit header, CRC on, preamble 8, sync word 0x12.
# The modem listens all the time (continuous RX); a packet lands in its FIFO and raises RxDone (DIO0, RegIrqFlags
# bit 6).
#   lora.begin()        reset, check the chip (RegVersion 0x12), LoRa mode, the settings, receive; True if found
#   lora.receive()      None, or (packet, RSSI in dBm, SNR in dB); ValueError on a CRC error, OSError if gone
#   lora.alive()        the modem still answers (False if not); back to receiving if it left the RX mode
#   lora.read(reg), lora.write(reg, value)   one register
import board

SETUP = (
    0x0E, 0x00, 0x0F, 0x00,      # RegFifoTxBaseAddr, RegFifoRxBaseAddr: both from address 0
    0x1D, 0x72,                  # RegModemConfig1: 125 kHz, CR 4/5, explicit header
    0x1E, 0x74,                  # RegModemConfig2: SF7, CRC on
    0x26, 0x04,                  # RegModemConfig3: AGC on
    0x20, 0x00, 0x21, 0x08,      # RegPreamble: 8 symbols
    0x39, 0x12,                  # RegSyncWord: 0x12
    0x40, 0x00,                  # RegDioMapping1: DIO0 = RxDone
    0x01, 0x85,                  # RegOpMode: LoRa, continuous receive
)
version = 0                      # RegVersion read by begin(): 0x12 for the SX1276/77/78/79


def write(reg, v):
    board.lora_xfer(bytes((reg | 0x80, v)))          # address bit 7 = 1: write


def read(reg):
    return board.lora_xfer(bytes((reg & 0x7F, 0)))[1]


def begin(freq_khz=433000):
    """reset the modem, set it up and start receiving; True if an SX127x answers"""
    global version
    board.lora_reset(True)                              # RESET low for at least 100 us
    board.sleep_ms(1)
    board.lora_reset(False)
    board.sleep_ms(5)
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
    write(0x12, 0xFF)                                   # RegIrqFlags: clear
    return True


def alive():
    global version
    version = read(0x42)                                # unplugged: MISO reads 0xFF
    if version != 0x12:
        return False
    if read(0x01) != 0x85:                              # not receiving (a reset, a brown-out): set up again
        return begin()
    return True


def receive():
    if not board.lora_dio0() and not read(0x12) & 0x40:         # RxDone: DIO0, or RegIrqFlags bit 6
        return None
    f = read(0x12)
    write(0x12, 0xFF)
    if f == 0xFF and not alive():
        raise OSError("no SX1278 found (check P2)")
    if f & 0x20:                                        # PayloadCrcError: the packet is lost
        raise ValueError("CRC error")
    if not f & 0x40:
        return None
    n = read(0x13)                                      # RegRxNbBytes
    write(0x0D, read(0x10))                             # RegFifoAddrPtr = RegFifoRxCurrentAddr: its start
    data = board.lora_xfer(bytes(n + 1))[1:]            # address 0x00 (FIFO) and n bytes, one burst
    snr = read(0x19)                                    # RegPktSnrValue: signed, in 1/4 dB
    snr = (snr - 256 if snr > 127 else snr) / 4
    rssi = read(0x1A) - 164                             # RegPktRssiValue, 433 MHz band
    if snr < 0:
        rssi += snr                                     # below the noise: the datasheet's correction
    return data, rssi, snr

