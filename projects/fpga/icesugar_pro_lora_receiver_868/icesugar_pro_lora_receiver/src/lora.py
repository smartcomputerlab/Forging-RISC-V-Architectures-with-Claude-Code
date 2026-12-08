# SX127x LoRa modem on P2 (SPI), in MicroPython: the receiver's driver. The sender's settings: FREQ, SF7, 125 kHz,
# CR 4/5, explicit header, CRC on, preamble 8, sync 0x12. Continuous RX: a packet raises RxDone (DIO0, RegIrqFlags).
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
FREQ = 433000                    # kHz, as the sender. 433000: SX1278 (Ra-02); 868000: SX1276 (RFM95W-868, Ra-01H)
off = 164                        # RSSI offset: 164 below 779 MHz (LF port), 157 above (HF port)


def write(reg, v):
    board.lora_xfer(bytes((reg | 0x80, v)))          # address bit 7 = 1: write


def read(reg):
    return board.lora_xfer(bytes((reg & 0x7F, 0)))[1]


def begin(freq_khz=FREQ):
    """reset the modem, set it up and start receiving; True if an SX127x answers"""
    global version, off
    board.lora_reset(True)                              # RESET low >= 100 us
    board.sleep_ms(1)
    board.lora_reset(False)
    board.sleep_ms(5)
    version = read(0x42)
    if version != 0x12:
        return False
    lf = 0x08 if freq_khz < 779000 else 0               # LowFrequencyModeOn
    off = 164 if lf else 157
    write(0x01, lf)                                     # sleep (FSK)
    write(0x01, 0x80 | lf)                              # sleep, LoRa mode: only changeable in sleep
    frf = freq_khz // 125 * 2048 + freq_khz % 125 * 2048 // 125     # f * 2^19 / 32 MHz, < 2^30 (868.0: 0xD90000)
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
    if read(0x01) != 0x85:                              # not receiving (reset, brown-out): set up again
        return begin()
    return True


def receive():
    if not board.lora_dio0() and not read(0x12) & 0x40:         # RxDone: DIO0, or RegIrqFlags bit 6
        return None
    f = read(0x12)
    write(0x12, 0xFF)
    if f == 0xFF and not alive():
        raise OSError("no SX1278 found (check P2)")
    if f & 0x20:                                        # PayloadCrcError
        raise ValueError("CRC error")
    if not f & 0x40:
        return None
    n = read(0x13)                                      # RegRxNbBytes
    write(0x0D, read(0x10))                             # RegFifoAddrPtr = RegFifoRxCurrentAddr: its start
    data = board.lora_xfer(bytes(n + 1))[1:]            # FIFO (0x00), n bytes
    snr = read(0x19)                                    # RegPktSnrValue: signed, in 1/4 dB
    snr = (snr - 256 if snr > 127 else snr) / 4
    rssi = read(0x1A) - off                             # RegPktRssiValue
    if snr < 0:
        rssi += snr                                     # below the noise (datasheet)
    return data, rssi, snr

