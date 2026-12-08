# MicroPython for an ESP32-C3 board: the time source of the iCESugar-Pro clock (rv32imf-micropython-ntp-clock).
#
# The ESP32-C3 joins the WiFi network of the phone's access point, asks an NTP server for the time (SNTP, UDP port
# 123; again every RESYNC_S seconds), keeps the time between two requests with its own clock, converts it to local
# time (CET/CEST by default, with the EU summer-time rule) and sends it on its UART1 to the FPGA, one line at the start
# of every second:
#
#     TIME 2026-12-05 09:31:07 5 CET +60 12
#          date       time     weekday (0 Monday .. 6 Sunday), zone name, offset from UTC in minutes,
#                              minutes since the last successful NTP request
#     NOTIME waiting for NTP (WiFi PhoneAP)          until the first answer (every 2 s)
#
# It also prints what the FPGA sends (its start: "HELLO CLOCK").
#
# Wiring (iCESugar-Pro header P2, left PMOD spot, row A; the ESP32-C3 has its own USB power), as in the throw project:
#   ESP32-C3 GPIO0 (UART1 TX)  ->  P2 column 2 (D1, FPGA UART1 RX)      the time
#   ESP32-C3 GPIO1 (UART1 RX)  <-  P2 column 1 (F2, FPGA UART1 TX)      (only the FPGA's HELLO; may stay unconnected)
#   GND                        --  P2 column 5 (GND)
#
# Use: copy this file to the board as main.py (mpremote cp main.py :main.py), reset it. The REPL (USB) prints what
# happens. Nothing to install: the SNTP client, the calendar and the summer-time rule are in this file.

import struct
import gc

try:
    from time import ticks_ms, ticks_diff, sleep_ms
except ImportError:                       # CPython (only for the tests on a PC)
    import time
    def ticks_ms():
        return int(time.monotonic() * 1000)
    def ticks_diff(a, b):
        return a - b
    def sleep_ms(ms):
        time.sleep(ms / 1000)

import socket
from machine import UART, Pin
import network

# ---- settings
WIFI_SSID = "PhoneAP"
WIFI_PASS = "smartcomputerlab"
TX_POWER = 8.5                            # dBm. Your ESP32-C3 board needs a lower power than the default for WiFi
NTP_HOST = "pool.ntp.org"
NTP_PORT = 123
RESYNC_S = 3600                           # a new NTP request every hour (the ESP32-C3's clock drifts a little)
RETRY_S = 30                              # after a failed request
# the time zone: standard offset (minutes from UTC), names, and the EU summer-time rule (last Sunday of March 01:00
# UTC to last Sunday of October 01:00 UTC, one hour more: the rule since 1996). For a fixed offset: EU_DST = False.
TZ_OFFSET_MIN = 60
TZ_NAME, TZ_DST_NAME = "CET", "CEST"
EU_DST = True
UART_TX_PIN = 0                           # GPIO0 -> FPGA RX (P2 column 2)
UART_RX_PIN = 1                           # GPIO1 <- FPGA TX (P2 column 1)
BAUD = 115200

NTP_DELTA = 2208988800                    # seconds from 1900-01-01 (NTP) to 1970-01-01 (Unix)
wlan = None


def wifi_connect():
    """Joins WIFI_SSID (the phone's access point); returns when connected."""
    global wlan
    if wlan is None:
        network.WLAN(network.AP_IF).active(False)        # no access point of our own
        wlan = network.WLAN(network.STA_IF)
        wlan.active(True)
        try:
            wlan.config(txpower=TX_POWER)
        except Exception as e:
            print("could not set txpower:", e)
    if wlan.isconnected():
        return
    while not wlan.isconnected():
        print("WiFi: connecting to %s (txpower %s dBm) ..." % (WIFI_SSID, TX_POWER))
        try:
            wlan.connect(WIFI_SSID, WIFI_PASS)
        except OSError as e:
            print("WiFi:", e)
        t0 = ticks_ms()
        while not wlan.isconnected() and ticks_diff(ticks_ms(), t0) < 15000:
            sleep_ms(200)
        if not wlan.isconnected():
            print("WiFi: not connected yet (is the phone's access point on? if it never works, lower TX_POWER)")
            try:
                wlan.disconnect()
            except OSError:
                pass
            sleep_ms(2000)
    print("WiFi: connected, address", wlan.ifconfig()[0])


# ---------------------------------------------------------------------------------------------------- SNTP

def ntp_ms():
    """One SNTP request: the time in milliseconds since 1970-01-01 UTC at the moment this returns, corrected by half
    the round trip. Raises OSError on no answer or a bad one."""
    addr = socket.getaddrinfo(NTP_HOST, NTP_PORT)[0][-1]
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.settimeout(3)
        q = bytearray(48)
        q[0] = 0x23                                       # LI 0, version 4, mode 3 (client)
        t0 = ticks_ms()
        s.sendto(q, addr)
        d = s.recv(48)
        rtt = ticks_diff(ticks_ms(), t0)
    finally:
        s.close()
    if len(d) < 48 or d[0] & 7 != 4 or not 1 <= d[1] <= 15:
        raise OSError("bad NTP answer (mode %d, stratum %d)" % (d[0] & 7 if d else -1, d[1] if len(d) > 1 else -1))
    sec, frac = struct.unpack("!II", d[40:48])           # the server's transmit time
    if sec == 0:
        raise OSError("NTP answer without a time")
    return (sec - NTP_DELTA) * 1000 + (frac * 1000 >> 32) + rtt // 2


# ------------------------------------------------------------------------------------------ calendar, time zone

def civil(days):
    """(year, month, day) of a day number (days since 1970-01-01), proleptic Gregorian (H. Hinnant's algorithm)"""
    z = days + 719468
    era = z // 146097
    doe = z - era * 146097
    yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    y = yoe + era * 400
    doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    mp = (5 * doy + 2) // 153
    d = doy - (153 * mp + 2) // 5 + 1
    m = mp + 3 if mp < 10 else mp - 9
    return (y + 1 if m <= 2 else y), m, d


def days_from_civil(y, m, d):
    y -= m <= 2
    era = y // 400
    yoe = y - era * 400
    doy = (153 * (m + (-3 if m > 2 else 9)) + 2) // 5 + d - 1
    doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    return era * 146097 + doe - 719468


def last_sunday_utc(y, m):
    """seconds since 1970 of 01:00 UTC on the last Sunday of month m (31 days: March, October)"""
    day = days_from_civil(y, m, 31)
    day -= ((day + 3) % 7 + 1) % 7                    # back to Sunday (weekday of a day number: (day + 3) % 7, 0 = Monday)
    return day * 86400 + 3600


def zone(t):
    """(offset in minutes, name) at t seconds since 1970 UTC"""
    if EU_DST:
        y = civil(t // 86400)[0]
        if last_sunday_utc(y, 3) <= t < last_sunday_utc(y, 10):
            return TZ_OFFSET_MIN + 60, TZ_DST_NAME
    return TZ_OFFSET_MIN, TZ_NAME


def time_line(t, synced_min):
    """the line for the FPGA, for t seconds since 1970 UTC"""
    off, name = zone(t)
    lt = t + off * 60
    days, sod = lt // 86400, lt % 86400
    y, m, d = civil(days)
    return "TIME %04d-%02d-%02d %02d:%02d:%02d %d %s %+d %d" % (
        y, m, d, sod // 3600, sod // 60 % 60, sod % 60, (days + 3) % 7, name, off, synced_min)


# ---------------------------------------------------------------------------------------------------- main

def main():
    uart = UART(1, baudrate=BAUD, tx=Pin(UART_TX_PIN), rx=Pin(UART_RX_PIN), rxbuf=256)
    print("NTP clock: %s over WiFi %s, every %d s; local time %s/%s; one TIME line a second to the FPGA"
          % (NTP_HOST, WIFI_SSID, RESYNC_S, TZ_NAME, TZ_DST_NAME if EU_DST else "-"))
    base_ms = base_ticks = None           # the time (ms since 1970 UTC) at base_ticks, from the last NTP answer
    synced_at = None                      # ticks of that answer
    next_sync = ticks_ms()
    last_sec = None
    last_wait = ticks_ms() - 2000
    rx = b""
    while True:
        # the FPGA's lines (only its HELLO)
        d = uart.read()
        if d:
            rx += d
            while b"\n" in rx:
                raw, rx = rx.split(b"\n", 1)
                try:
                    print("FPGA:", raw.decode().strip())
                except UnicodeError:
                    pass
            rx = rx[-100:]
        # NTP: at start, then every RESYNC_S (RETRY_S after a failure)
        if ticks_diff(ticks_ms(), next_sync) >= 0:
            try:
                wifi_connect()
                ms = ntp_ms()
                now = ticks_ms()
                if base_ms is not None:
                    drift = ms - (base_ms + ticks_diff(now, base_ticks))
                    print("NTP: %s, corrected by %d ms" % (time_line(ms // 1000, 0)[5:24], drift))
                else:
                    print("NTP: %s, the first answer" % time_line(ms // 1000, 0)[5:24])
                base_ms, base_ticks, synced_at = ms, now, now
                next_sync = now + RESYNC_S * 1000
            except Exception as e:
                print("NTP: no time (%s); again in %d s" % (e, RETRY_S))
                next_sync = ticks_ms() + RETRY_S * 1000
        # the time, at the start of each second
        if base_ms is None:
            if ticks_diff(ticks_ms(), last_wait) >= 2000:
                last_wait = ticks_ms()
                uart.write("NOTIME waiting for NTP (WiFi %s)\n" % WIFI_SSID)
        else:
            now_ms = base_ms + ticks_diff(ticks_ms(), base_ticks)
            sec = now_ms // 1000
            if last_sec is None or sec > last_sec:                # (never a second twice after a correction)
                uart.write(time_line(sec, ticks_diff(ticks_ms(), synced_at) // 60000) + "\n")
                last_sec = sec
        gc.collect()
        sleep_ms(10)


if __name__ == "__main__":
    main()
