# MicroPython for an ESP32-C3 board: the WiFi + MQTT side of the SHT40 station on the iCESugar-Pro.
#
# The FPGA (RV32IMF core, FreeRTOS) reads the SHT40 every 10 s and sends each reading as one text line on its UART1:
#
#     HELLO SHT40                    the FPGA has started
#     SHT 3 20 23.45 41.27           reading number, seconds since the FPGA started, T (degrees C), RH (%)
#     SHT 5 40 ERR no sensor         a failed reading
#
# This program receives those lines on the ESP32-C3's UART1, joins the WiFi network of the phone's access point and
# publishes each reading to the MQTT broker test.mosquitto.org (port 1883, no TLS, no password: a public test
# broker, so anybody can read what is sent there):
#
#     (all at QoS 1: the broker confirms each message; one not confirmed is sent again after a reconnection)
#     <TOPIC>/temperature   "23.45"                                 (retained: a new subscriber gets the last one)
#     <TOPIC>/humidity      "41.27"                                 (retained)
#     <TOPIC>/json          {"n": 3, "uptime": 20, "t": 23.45, "rh": 41.27}
#     <TOPIC>/status        "online" / "offline" (the broker sends it if this board disappears) / "error: no sensor"
#
# <TOPIC> is icesugar/sht40/ followed by this board's chip id, so that two boards do not mix. The program prints it,
# with the command to watch the data from a PC:
#
#     mosquitto_sub -h test.mosquitto.org -t "icesugar/sht40/<chip id>/#" -v
#
# Wiring (the ESP32-C3 has its own USB power):
#   iCESugar-Pro P2 column 1, row A (F2, FPGA UART1 TX)  ->  ESP32-C3 GPIO1 (UART1 RX)
#   iCESugar-Pro P2 column 5 (GND)                        --  ESP32-C3 GND
#   (GPIO0, UART1 TX, is not used: the FPGA does not listen)
#
# Use: copy this file to the board as main.py (Thonny: File > Save as > MicroPython device; or
#   mpremote cp main.py :main.py) and reset it. The REPL (USB) prints what happens.
#
# Nothing to install: the MQTT client (connect, publish, ping, last will) is in this file.

import json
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
import machine
import network

# ---- settings
WIFI_SSID = "PhoneAP"
WIFI_PASS = "smartcomputerlab"
TX_POWER = 8.5                            # dBm. Your ESP32-C3 board needs a lower power than the default (about
                                          # 20 dBm) for WiFi to work; 8.5, or even 5.0
MQTT_HOST = "test.mosquitto.org"
MQTT_PORT = 1883
KEEPALIVE = 60                            # seconds; a ping is sent when nothing else was sent for half of it
UART_TX_PIN = 0                           # GPIO0 (not connected: the FPGA does not listen)
UART_RX_PIN = 1                           # GPIO1 <- FPGA UART1 TX (P2 column 1)
BAUD = 115200                             # the FPGA's UART1 speed

CHIP_ID = "".join("%02x" % b for b in machine.unique_id())
CLIENT_ID = "icesugar-sht40-" + CHIP_ID
TOPIC = "icesugar/sht40/" + CHIP_ID


# --------------------------------------------------------------------------------------------------- MQTT 3.1.1

def _str(s):
    """an MQTT string: 2-byte length, then the UTF-8 bytes"""
    b = s.encode() if isinstance(s, str) else s
    return bytes((len(b) >> 8, len(b) & 0xff)) + b


def _packet(first, body):
    """fixed header (packet type and flags, remaining length in 7-bit groups) + body"""
    n = len(body)
    out = bytearray((first,))
    while True:
        d = n & 0x7f
        n >>= 7
        out.append(d | (0x80 if n else 0))
        if not n:
            break
    return bytes(out) + body


class Mqtt:
    """The few MQTT 3.1.1 packets this program needs: CONNECT (with a last will), PUBLISH at QoS 1 (the broker
    confirms each message with a PUBACK: a message is never lost silently, at worst sent twice), PINGREQ."""

    def __init__(self, host, port, client_id, keepalive, will_topic, will_msg):
        self.host, self.port, self.client_id = host, port, client_id
        self.keepalive, self.will_topic, self.will_msg = keepalive, will_topic, will_msg
        self.sock = None
        self.last_send = 0
        self.pid = 0                                      # the last packet identifier used
        self.rx = b""                                     # bytes received, not yet a whole packet

    def connect(self):
        addr = socket.getaddrinfo(self.host, self.port)[0][-1]
        s = socket.socket()
        s.settimeout(10)
        try:
            s.connect(addr)
            flags = 0x02 | 0x04 | 0x20                    # clean session, a will, the will retained (QoS 0)
            body = (_str("MQTT") + bytes((4, flags, self.keepalive >> 8, self.keepalive & 0xff)) +
                    _str(self.client_id) + _str(self.will_topic) + _str(self.will_msg))
            s.sendall(_packet(0x10, body))
            ack = b""
            while len(ack) < 4:
                d = s.recv(4 - len(ack))
                if not d:
                    raise OSError("connection closed by the broker")
                ack += d
            if ack[0] != 0x20 or ack[3] != 0:
                raise OSError("broker refused the connection (CONNACK %s)" % ack)
        except Exception:
            s.close()
            raise
        s.setblocking(False)
        self.sock = s
        self.rx = b""
        self.last_send = ticks_ms()

    def _send(self, data):
        self.sock.setblocking(True)
        self.sock.settimeout(10)
        try:
            self.sock.sendall(data)
        finally:
            self.sock.setblocking(False)
        self.last_send = ticks_ms()

    def _receive(self, wait):
        """Reads what the broker has sent into self.rx; wait: block up to 10 s for something. Raises OSError when the
        connection is gone (or, waiting, when nothing comes)."""
        try:
            if wait:
                self.sock.setblocking(True)
                self.sock.settimeout(10)
            d = self.sock.recv(256)
        except OSError as e:
            if not wait and e.args and e.args[0] in (11, 35):   # EAGAIN / EWOULDBLOCK: nothing to read
                return
            raise
        finally:
            if wait:
                self.sock.setblocking(False)
        if d == b"":
            raise OSError("connection closed by the broker")
        self.rx += d

    def _take(self):
        """One whole packet (first byte, body) from self.rx, or None."""
        n, mult, i = 0, 1, 1
        while True:
            if i >= len(self.rx):
                return None
            d = self.rx[i]
            n += (d & 0x7f) * mult
            mult *= 128
            i += 1
            if not d & 0x80:
                break
        if len(self.rx) < i + n:
            return None
        first, body = self.rx[0], self.rx[i:i + n]
        self.rx = self.rx[i + n:]
        return first, body

    def publish(self, topic, payload, retain=False):
        """Sends a message at QoS 1 and waits (up to 10 s) for the broker's PUBACK. Raises OSError otherwise: the
        caller keeps the message and sends it again on the next connection."""
        if not isinstance(payload, bytes):
            payload = str(payload).encode()
        self.pid = self.pid % 65535 + 1
        pid = self.pid
        self._send(_packet(0x32 | (1 if retain else 0), _str(topic) + bytes((pid >> 8, pid & 0xff)) + payload))
        while True:
            p = self._take()
            if p is None:
                self._receive(True)
                continue
            if p[0] == 0x40 and len(p[1]) == 2 and ((p[1][0] << 8) | p[1][1]) == pid:
                return                                    # PUBACK for this message
            # anything else (a PINGRESP): ignored

    def poll(self):
        """Sends a ping when needed; reads and ignores what the broker sends (PINGRESP). Raises OSError when the
        connection is gone."""
        if ticks_diff(ticks_ms(), self.last_send) > self.keepalive * 500:
            self._send(b"\xc0\x00")                       # PINGREQ
        self._receive(False)
        while self._take() is not None:
            pass

    def close(self):
        if self.sock:
            try:
                self.sock.sendall(b"\xe0\x00")             # DISCONNECT
            except Exception:
                pass
            self.sock.close()
            self.sock = None


# -------------------------------------------------------------------------------------------------- WiFi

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


# ---------------------------------------------------------------------------------------------- the FPGA side

def parse(line):
    """A line from the FPGA -> ("reading", n, secs, t, rh), ("error", n, secs, text), ("hello",) or None."""
    w = line.split()
    if line.startswith("HELLO"):
        return ("hello",)
    if len(w) >= 4 and w[0] == "SHT":
        try:
            n, secs = int(w[1]), int(w[2])
            if w[3] == "ERR":
                return ("error", n, secs, " ".join(w[4:]))
            if len(w) == 5:
                return ("reading", n, secs, float(w[3]), float(w[4]))
        except ValueError:
            pass
    return None


def publish_line(mq, msg, raw):
    """Publishes one parsed message; raw: the numbers exactly as the FPGA printed them."""
    if msg[0] == "hello":
        mq.publish(TOPIC + "/status", "online", retain=True)
    elif msg[0] == "reading":
        _, n, secs, t, rh = msg
        mq.publish(TOPIC + "/temperature", raw[3], retain=True)
        mq.publish(TOPIC + "/humidity", raw[4], retain=True)
        # the FPGA's own digits (raw), not a float printed again: exact, whatever the float precision here
        mq.publish(TOPIC + "/json", '{"n": %d, "uptime": %d, "t": %s, "rh": %s}' % (n, secs, raw[3], raw[4]))
        mq.publish(TOPIC + "/status", "online", retain=True)
    else:
        _, n, secs, text = msg
        mq.publish(TOPIC + "/status", "error: " + text, retain=True)
        mq.publish(TOPIC + "/json", json.dumps({"n": n, "uptime": secs, "error": text}))


def main():
    uart = UART(1, baudrate=BAUD, tx=Pin(UART_TX_PIN), rx=Pin(UART_RX_PIN), rxbuf=1024)
    print("SHT40 -> MQTT. Topics: %s/temperature, /humidity, /json, /status" % TOPIC)
    print('Watch from a PC: mosquitto_sub -h %s -t "%s/#" -v' % (MQTT_HOST, TOPIC))
    mq = Mqtt(MQTT_HOST, MQTT_PORT, CLIENT_ID, KEEPALIVE, TOPIC + "/status", "offline")
    pending = []                          # lines received while the broker was not reachable (the last 5 kept)
    rx = b""
    connected = False
    retry_at = ticks_ms()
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
                if msg:
                    pending.append((msg, line.split()))
                    pending = pending[-5:]
            if len(rx) > 200:                             # no line end for a long time: noise
                rx = b""
        # 2. WiFi and the broker
        if not connected and ticks_diff(ticks_ms(), retry_at) >= 0:
            try:
                wifi_connect()
                print("MQTT: connecting to %s:%d as %s ..." % (MQTT_HOST, MQTT_PORT, CLIENT_ID))
                mq.connect()
                mq.publish(TOPIC + "/status", "online", retain=True)
                connected = True
                print("MQTT: connected")
            except Exception as e:
                print("MQTT: no connection (%s); again in 10 s" % e)
                mq.close()
                retry_at = ticks_add(ticks_ms(), 10000)
        if connected:
            try:
                while pending:
                    msg, raw = pending[0]
                    publish_line(mq, msg, raw)
                    pending.pop(0)
                    if msg[0] == "reading":
                        print("MQTT: published #%d: %s C, %s %%" % (msg[1], raw[3], raw[4]))
                    elif msg[0] == "error":
                        print("MQTT: published the error of #%d: %s" % (msg[1], msg[3]))
                mq.poll()
            except Exception as e:
                print("MQTT: connection lost (%s)" % e)
                mq.close()
                connected = False
                retry_at = ticks_add(ticks_ms(), 2000 if wlan.isconnected() else 0)
        gc.collect()
        sleep_ms(50)


if __name__ == "__main__":
    main()
