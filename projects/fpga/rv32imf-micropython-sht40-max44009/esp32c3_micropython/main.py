# MicroPython for an ESP32-C3 board: the WiFi + ThingSpeak side of the SHT40 + MAX44009 station on the iCESugar-Pro.
#
# The FPGA (RV32IMF core, MicroPython) reads the SHT40 (temperature, humidity) and the MAX44009 (GY-49, ambient
# light) every 10 s and sends each reading as one text line on its UART1:
#
#     HELLO SHT40 MAX44009           the station has started
#     ENV 3 20 23.45 41.27 1234.56   reading number, seconds since the start, T (degrees C), RH (%), light (lux)
#     ENV 5 40 - - 1234.56           a sensor that failed gives "-" for its values (here the SHT40)
#
# This program receives those lines on the ESP32-C3's UART1, joins the WiFi network of the phone's access point and
# sends the readings to a ThingSpeak channel, with one HTTP request per update:
#
#     GET http://api.thingspeak.com/update?api_key=<WRITE KEY>&field1=23.45&field2=41.27&field3=1234.56
#         field1: temperature (degrees C), field2: relative humidity (%), field3: light (lux), the FPGA's digits as
#         they are; a value the FPGA gave as "-" is left out (ThingSpeak leaves that field empty in the entry)
#     answer: the number of the new entry, or 0 if ThingSpeak refused the update
#
# Field 3 must be enabled in the channel (ThingSpeak: Channel Settings, tick "Field 3", Save Channel), or ThingSpeak
# ignores it.
#
# A free ThingSpeak channel takes at most one update every 15 s, and the station measures every 10 s. So the
# program sends at most one update every MIN_INTERVAL_MS (16 s: 15 s and a margin), always the newest reading it has
# received; older ones that were not sent yet are skipped (at a reading every 10 s: one update every 20 s). A failed
# update (no WiFi, no answer, an HTTP error, the answer 0) is tried again with the newest reading after the
# interval. A reading where both sensors failed is not sent.
#
# Wiring (the ESP32-C3 has its own USB power), as in the MQTT project:
#   iCESugar-Pro P2 column 1, row A (F2, FPGA UART1 TX)  ->  ESP32-C3 GPIO1 (UART1 RX)
#   iCESugar-Pro P2 column 5 (GND)                        --  ESP32-C3 GND
#   (GPIO0, UART1 TX, is not used: the FPGA does not listen)
#
# Use: copy this file to the board as main.py (Thonny: File > Save as > MicroPython device; or
#   mpremote cp main.py :main.py) and reset it. The REPL (USB) prints what happens. Nothing to install.
#
# Note: the request goes over plain HTTP (port 80), as ThingSpeak allows: the write key travels unencrypted over the
# phone's WiFi and the internet. Anybody who has the key can write into the channel; it cannot be used to read or
# change the channel's settings. (ThingSpeak can give a new key: Channel, API Keys, Generate New Write API Key.)

import gc

try:
    from time import ticks_ms, ticks_diff, ticks_add, sleep_ms
except ImportError:                       # CPython (only for the tests on a PC)
    import time
    def ticks_ms():
        return int(time.monotonic() * 1000)
    def ticks_diff(a, b):
        return a - b
    def ticks_add(a, b):
        return a + b
    def sleep_ms(ms):
        time.sleep(ms / 1000)

import socket
from machine import UART, Pin
import network

# ---- settings
WIFI_SSID = "PhoneAP"
WIFI_PASS = "smartcomputerlab"
TX_POWER = 8.5                            # dBm. Your ESP32-C3 board needs a lower power than the default (about
                                          # 20 dBm) for WiFi to work; 8.5, or even 5.0
TS_HOST = "api.thingspeak.com"
TS_PORT = 80
TS_CHANNEL = 1538804                      # (only for the messages: the write key selects the channel)
TS_WRITE_KEY = "YOX31M0EDKO0JATK"
MIN_INTERVAL_MS = 16000                   # ThingSpeak free channels: at most one update every 15 s
HTTP_TIMEOUT_S = 10
UART_TX_PIN = 0                           # GPIO0 (not connected: the FPGA does not listen)
UART_RX_PIN = 1                           # GPIO1 <- FPGA UART1 TX (P2 column 1)
BAUD = 115200                             # the FPGA's UART1 speed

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


# ---------------------------------------------------------------------------------------------- ThingSpeak

def thingspeak_update(fields):
    """One update: fields = {1: "23.45", 2: "41.27", 3: "1234.56"} (texts, the FPGA's digits; only the fields
    given). Returns the new entry number (> 0); raises OSError if there is no answer or ThingSpeak refuses (HTTP
    error, or the answer 0)."""
    path = "/update?api_key=%s" % TS_WRITE_KEY + "".join("&field%d=%s" % (k, fields[k]) for k in sorted(fields))
    addr = socket.getaddrinfo(TS_HOST, TS_PORT)[0][-1]
    s = socket.socket()
    try:
        s.settimeout(HTTP_TIMEOUT_S)
        s.connect(addr)
        # HTTP/1.0: the answer comes whole and the server closes the connection (no chunked encoding to undo)
        s.send(("GET %s HTTP/1.0\r\nHost: %s\r\nUser-Agent: icesugar-sht40\r\n\r\n" % (path, TS_HOST)).encode())
        data = b""
        while len(data) < 4096:
            chunk = s.recv(512)
            if not chunk:
                break
            data += chunk
    finally:
        s.close()
    try:
        text = data.decode()
    except UnicodeError:
        raise OSError("unreadable answer")
    parts = text.split("\r\n\r\n", 1)
    status = parts[0].split("\r\n", 1)[0].split()
    if len(status) < 2 or status[1] != "200":
        raise OSError("HTTP answer %r" % (" ".join(status[1:]) if status else "none"))
    body = parts[1].strip() if len(parts) > 1 else ""
    if not body or not body.isdigit():
        raise OSError("unexpected answer %r" % body[:40])
    entry = int(body)
    if entry == 0:
        raise OSError("ThingSpeak refused the update (answer 0: too soon after the last one, or a wrong key)")
    return entry


# ---------------------------------------------------------------------------------------------- the FPGA side

def parse(line):
    """A line from the FPGA -> ("reading", n, secs, {field: text}), ("hello",) or None. Field 1 T, 2 RH, 3 light;
    the values stay texts (the FPGA's digits are sent as they are); "-" (a sensor that failed) is left out."""
    w = line.split()
    if line.startswith("HELLO"):
        return ("hello",)
    if len(w) == 6 and w[0] == "ENV":
        try:
            n, secs = int(w[1]), int(w[2])
            fields = {}
            for k in (1, 2, 3):
                if w[2 + k] != "-":
                    float(w[2 + k])                       # (a number? else not understood)
                    fields[k] = w[2 + k]
            return ("reading", n, secs, fields)
        except ValueError:
            pass
    return None


def main():
    uart = UART(1, baudrate=BAUD, tx=Pin(UART_TX_PIN), rx=Pin(UART_RX_PIN), rxbuf=1024)
    print("SHT40 + MAX44009 -> ThingSpeak channel %d (field 1 temperature, field 2 humidity, field 3 light), "
          "at most one update every %d s" % (TS_CHANNEL, MIN_INTERVAL_MS // 1000))
    print("Watch: https://thingspeak.com/channels/%d" % TS_CHANNEL)
    latest = None                         # the newest reading not sent yet: (n, secs, {field: text})
    rx = b""
    next_send = ticks_ms()                # no update before this time (ThingSpeak's interval, or a retry)
    sent = 0
    while True:
        # 1. the FPGA's lines (the UART keeps 1 KiB while we are busy elsewhere)
        d = uart.read()
        if d:
            rx += d
            while b"\n" in rx:
                raw, rx = rx.split(b"\n", 1)
                try:
                    line = raw.decode().strip()
                except UnicodeError:
                    continue
                msg = parse(line)
                print("FPGA:", line, "" if msg else "(not understood, ignored)")
                if msg and msg[0] == "reading":
                    if not msg[3]:
                        print("  (both sensors failed: nothing to send)")
                        continue
                    if latest is not None:
                        print("  (reading #%d not sent: replaced by #%d, ThingSpeak's interval)" % (latest[0], msg[1]))
                    latest = msg[1:]
            if len(rx) > 200:                             # no line end for a long time: noise
                rx = b""
        # 2. an update when there is a new reading and the interval has passed
        if latest is not None and ticks_diff(ticks_ms(), next_send) >= 0:
            n, secs, fields = latest
            next_send = ticks_add(ticks_ms(), MIN_INTERVAL_MS)
            try:
                wifi_connect()
                entry = thingspeak_update(fields)
                sent += 1
                print("ThingSpeak: reading #%d (%s) is entry %d (%d updates sent)"
                      % (n, ", ".join("field%d=%s" % (k, fields[k]) for k in sorted(fields)), entry, sent))
                latest = None
            except Exception as e:
                print("ThingSpeak: update of reading #%d failed (%s); again in %d s with the newest reading"
                      % (n, e, MIN_INTERVAL_MS // 1000))
        gc.collect()
        sleep_ms(50)


if __name__ == "__main__":
    main()
