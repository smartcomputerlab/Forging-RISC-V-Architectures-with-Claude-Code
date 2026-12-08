#!/usr/bin/env python3
"""Checks the whole chain without hardware: the real FPGA firmware (firmware/freertos.hex) runs in the
instruction-level simulator (tools/rvsim.py) with the SHT40 model on its I2C pins; its UART1 output goes to the
ESP32-C3 program (esp32c3_micropython/main.py, run unchanged on the PC: stand-ins replace only the board modules
`machine` and `network`); the program connects over TCP to a local MQTT broker written here from the MQTT 3.1.1
specification, which checks every packet it receives byte by byte and records the publications.

    python3 tools/mqtt_check.py [firmware/freertos.hex]

Checked:
  - CONNECT: protocol "MQTT" level 4, clean session, the last will "<topic>/status" = "offline" (retained, QoS 0),
    the keep-alive, the client id with the chip id; no user name or password
  - every reading the FPGA sends (numbered without gaps) is published: <topic>/temperature and /humidity with the
    FPGA's exact digits, retained; /json valid JSON with the same numbers; /status "online", retained
  - a sensor fault (the sensor unplugged in the model): /status "error: no sensor" and the error in /json
  - the broker drops the connection right after a PUBLISH, before its PUBACK: the program connects again and sends
    that message again (QoS 1: at least once), then the readings received meanwhile
  - pings when nothing is sent for half the keep-alive (shortened to 2 s for the test)
  - only PUBLISH at QoS 1 (packet identifier not 0), PINGREQ, DISCONNECT after CONNECT: nothing else, no malformed
    packet
"""
import json
import os
import socket
import sys
import threading
import time
import types

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import rvsim          # noqa: E402
import sht40model     # noqa: E402

LOCK = threading.Lock()
CHIP = bytes([0x34, 0x85, 0x18, 0x12, 0xab, 0xcd])


# ------------------------------------------------------------------------------------------- a strict broker

class Broker:
    def __init__(self):
        self.srv = socket.socket()
        self.srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        self.srv.bind(("127.0.0.1", 0))
        self.srv.listen(4)
        self.port = self.srv.getsockname()[1]
        self.connects = []          # CONNECT contents
        self.pubs = []              # (connection number, topic, payload, retain)
        self.pings = 0
        self.errors = []
        self.conn = None
        self.n_conn = 0
        self.drop_at_next_publish = False   # test: close the connection on the next PUBLISH, without a PUBACK
        self.dropped = None                  # (topic, payload) of the message whose PUBACK never came
        threading.Thread(target=self.serve, daemon=True).start()

    def drop(self):
        """closes the current connection (as a broker restart or a network failure would)"""
        if self.conn:
            self.conn.close()

    def serve(self):
        while True:
            c, _ = self.srv.accept()
            self.n_conn += 1
            self.conn = c
            threading.Thread(target=self.session, args=(c, self.n_conn), daemon=True).start()

    @staticmethod
    def recv_exact(c, n):
        b = b""
        while len(b) < n:
            d = c.recv(n - len(b))
            if not d:
                raise EOFError
            b += d
        return b

    def read_packet(self, c):
        first = self.recv_exact(c, 1)[0]
        n, mult = 0, 1
        for k in range(4):
            d = self.recv_exact(c, 1)[0]
            n += (d & 0x7f) * mult
            mult *= 128
            if not d & 0x80:
                break
        else:
            raise ValueError("remaining length longer than 4 bytes")
        return first, self.recv_exact(c, n)

    @staticmethod
    def string(b, i):
        n = (b[i] << 8) | b[i + 1]
        s = b[i + 2:i + 2 + n]
        if len(s) != n:
            raise ValueError("string runs past the packet")
        return s.decode("utf-8"), i + 2 + n

    def session(self, c, num):
        try:
            first, body = self.read_packet(c)
            if first != 0x10:
                raise ValueError("first packet 0x%02x, not CONNECT" % first)
            name, i = self.string(body, 0)
            level, flags, ka = body[i], body[i + 1], (body[i + 2] << 8) | body[i + 3]
            i += 4
            cid, i = self.string(body, i)
            will = None
            if flags & 0x04:
                wt, i = self.string(body, i)
                wm, i = self.string(body, i)
                will = (wt, wm, (flags >> 3) & 3, bool(flags & 0x20))
            if flags & 0xc0:
                raise ValueError("user name / password flags set")
            if flags & 0x01:
                raise ValueError("reserved CONNECT flag set")
            if i != len(body):
                raise ValueError("%d bytes left over in CONNECT" % (len(body) - i))
            self.connects.append({"name": name, "level": level, "clean": bool(flags & 2), "keepalive": ka,
                                  "client_id": cid, "will": will})
            c.sendall(b"\x20\x02\x00\x00")                     # CONNACK, accepted
            while True:
                first, body = self.read_packet(c)
                t = first >> 4
                if t == 3:
                    qos = (first >> 1) & 3
                    if qos != 1:
                        raise ValueError("PUBLISH with QoS %d (expected 1)" % qos)
                    topic, i = self.string(body, 0)
                    if "#" in topic or "+" in topic:
                        raise ValueError("wildcard in a PUBLISH topic")
                    pid = (body[i] << 8) | body[i + 1]
                    if pid == 0:
                        raise ValueError("packet identifier 0")
                    payload = body[i + 2:].decode()
                    self.pubs.append((num, topic, payload, bool(first & 1)))
                    if self.drop_at_next_publish:
                        # the broker got it, but the connection breaks before its PUBACK reaches the client
                        self.drop_at_next_publish = False
                        self.dropped = (topic, payload)
                        c.close()
                        return
                    c.sendall(bytes((0x40, 2, pid >> 8, pid & 0xff)))   # PUBACK
                elif first == 0xc0 and body == b"":
                    self.pings += 1
                    c.sendall(b"\xd0\x00")                     # PINGRESP
                elif first == 0xe0 and body == b"":
                    return
                else:
                    raise ValueError("unexpected packet 0x%02x %r" % (first, body))
        except (EOFError, OSError):
            return
        except ValueError as e:
            self.errors.append("connection %d: %s" % (num, e))
            c.close()


# -------------------------------------------------------------------------------- stand-ins for the board

def board_modules(sim):
    machine = types.ModuleType("machine")

    class Pin:
        def __init__(self, n, *a, **k):
            self.n = n

    class UART:
        """the ESP32-C3's UART1, its RX on the simulated FPGA's UART1 TX"""
        def __init__(self, n, baudrate=9600, tx=None, rx=None, rxbuf=256, **k):
            assert n == 1 and baudrate == 115200, "the FPGA's UART1 runs at 115200 baud"
            assert rx.n == 1, "GPIO1 = RX"
            self.pos = 0

        def read(self, n=None):
            with LOCK:
                end = len(sim.uart1)
                data = "".join(sim.uart1[self.pos:end]).encode()
                self.pos = end
            return data or None

    machine.Pin, machine.UART = Pin, UART
    machine.unique_id = lambda: CHIP
    network = types.ModuleType("network")
    network.AP_IF, network.STA_IF = 1, 0

    class WLAN:
        log = []

        def __init__(self, i):
            self.i, self.on, self.conn, self.txpower = i, False, False, 20

        def active(self, on=None):
            if on is not None:
                self.on = on
            return self.on

        def config(self, *a, **k):
            if a:
                return {"txpower": self.txpower}[a[0]]
            if "txpower" in k:
                assert self.on, "txpower must be set after active(True)"
                self.txpower = k["txpower"]
                WLAN.log.append(("txpower", k["txpower"]))

        def connect(self, ssid, pw):
            assert self.i == network.STA_IF and self.on
            WLAN.log.append(("connect", ssid, pw))
            self.conn = True

        def disconnect(self):
            self.conn = False

        def isconnected(self):
            return self.conn

        def ifconfig(self):
            return ("192.168.43.20", "255.255.255.0", "192.168.43.1", "192.168.43.1")
    network.WLAN = WLAN
    sys.modules["machine"], sys.modules["network"] = machine, network
    return WLAN


def main():
    hexfile = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "firmware", "freertos.hex")
    words = [int(l, 16) for l in open(hexfile) if l.strip()]
    sim = rvsim.Sim(words, 5, 1, 4)
    dev = sht40model.Sht40(sim)
    sim.i2c_dev = dev
    WLAN = board_modules(sim)
    broker = Broker()
    sys.path.insert(0, os.path.join(HERE, "..", "esp32c3_micropython"))
    import main as upy  # noqa: E402  (the MicroPython program, unchanged)
    upy.MQTT_HOST, upy.MQTT_PORT, upy.KEEPALIVE = "127.0.0.1", broker.port, 2
    P = []

    stop = threading.Event()

    def run_sim():
        while not stop.is_set():
            with LOCK:
                for _ in range(20000):
                    sim.step()
    threading.Thread(target=run_sim, daemon=True).start()
    threading.Thread(target=upy.main, daemon=True).start()

    def board_s():
        return sim.mtime / 1e6

    def wait(cond, what, limit=600):
        t0 = time.time()
        while not cond():
            if time.time() - t0 > limit:
                raise SystemExit("FAIL: waiting for %s; UART1 so far: %r" % (what, "".join(sim.uart1)))
            time.sleep(0.2)

    def lines():
        return "".join(sim.uart1).split("\n")[:-1]

    def typed(text):
        for ch in text:
            with LOCK:
                sim.receive(ord(ch))
            t = board_s() + 0.02
            wait(lambda: board_s() >= t, "time")

    # type after reading #1 is on the LCD: while the display task draws, the console (lower priority) does not read
    # the one-byte receiver (the first full screen: 65 ms on the board, 5 times longer here)
    wait(lambda: "#1  " in "".join(sim.uart) and "".join(sim.uart).endswith("> "), "reading #1 on the terminal")
    t_draw = board_s() + 0.5
    wait(lambda: board_s() >= t_draw, "the LCD drawing")
    typed("period 2\r")
    wait(lambda: "period: 2 s, starting now" in "".join(sim.uart), "the answer to period 2")                                    # a reading every 2 s: a shorter test
    wait(lambda: len(lines()) >= 5, "4 readings")
    with LOCK:
        dev.temp, dev.rh = -3.07, 87.5
    wait(lambda: len(lines()) >= 7, "6 readings")
    broker.drop_at_next_publish = True
    print("broker drops the connection at the next publication, without confirming it")
    wait(lambda: len(lines()) >= 9, "8 readings")
    with LOCK:
        dev.present = False                                # the sensor unplugged
    wait(lambda: any("ERR" in l for l in lines()), "a failed reading")
    with LOCK:
        dev.present = True
    def good_after_error():
        w = [l.split() for l in lines() if l.startswith("SHT")]
        e = [k for k, x in enumerate(w) if x[3] == "ERR"]
        return e and any(x[3] != "ERR" for x in w[e[0] + 1:])
    wait(good_after_error, "a good reading after the failed one")
    sent = lines()
    n_last = int(sent[-1].split()[1])
    topic = "icesugar/sht40/" + CHIP.hex()
    wait(lambda: any(p[1] == topic + "/json" and ('"n": %d,' % n_last) in p[2] for p in broker.pubs),
         "the last reading published", 60)
    time.sleep(3)                                          # idle: pings
    stop.set()

    # ---- checks
    print("WiFi:", WLAN.log)
    if WLAN.log[:2] != [("txpower", 8.5), ("connect", "PhoneAP", "smartcomputerlab")]:
        P.append("WiFi: %s" % WLAN.log)
    print("CONNECTs:", len(broker.connects))
    for c in broker.connects:
        print("  ", c)
        want = {"name": "MQTT", "level": 4, "clean": True, "keepalive": 2, "client_id": "icesugar-sht40-" + CHIP.hex(),
                "will": (topic + "/status", "offline", 0, True)}
        if c != want:
            P.append("CONNECT %s, expected %s" % (c, want))
    if len(broker.connects) != 2:
        P.append("%d connections, expected 2 (one after the drop)" % len(broker.connects))
    print("UART1 from the FPGA: %d lines" % len(sent))
    for l in sent:
        print("   " + l)
    pubs = broker.pubs
    print("publications: %d, pings: %d" % (len(pubs), broker.pings))
    for p in pubs[:6]:
        print("  ", p)
    # every reading, in order, with exact digits
    readings = [l.split() for l in sent if l.startswith("SHT")]
    for k, w in enumerate(readings, 1):
        if int(w[1]) != k:
            P.append("FPGA line numbering: %s" % w)
        js = [json.loads(p[2]) for p in pubs if p[1] == topic + "/json" and json.loads(p[2])["n"] == k]
        if not js or any(x != js[0] for x in js):           # at least once (twice after a lost PUBACK), all equal
            P.append("reading #%d: JSON publications %s" % (k, js))
            continue
        j = js[0]
        if w[3] == "ERR":
            if j != {"n": k, "uptime": int(w[2]), "error": " ".join(w[4:])}:
                P.append("reading #%d: json %s" % (k, j))
            st = [p for p in pubs if p[1] == topic + "/status" and p[2] == "error: " + " ".join(w[4:])]
            if not st or not st[0][3]:
                P.append("reading #%d: no retained status 'error: %s'" % (k, " ".join(w[4:])))
        else:
            if j != {"n": k, "uptime": int(w[2]), "t": float(w[3]), "rh": float(w[4])}:
                P.append("reading #%d: json %s for %s" % (k, j, w))
            i = pubs.index([p for p in pubs if p[1] == topic + "/json" and json.loads(p[2])["n"] == k][-1])
            t, h = pubs[i - 2], pubs[i - 1]
            if t[1:] != (topic + "/temperature", w[3], True) or h[1:] != (topic + "/humidity", w[4], True):
                P.append("reading #%d: published %s %s, expected %s %s retained" % (k, t, h, w[3], w[4]))
    if not any(p[1] == topic + "/status" and p[2] == "online" and p[3] for p in pubs):
        P.append("no retained status 'online'")
    if not any(w[3] == "ERR" for w in readings):
        P.append("no failed reading was produced")
    if not any(w[3] == "-3.07" for w in readings):
        P.append("the new values (-3.07 C) never came")
    after_drop = {p[0] for p in pubs}
    if after_drop != {1, 2}:
        P.append("publications on connections %s" % after_drop)
    if broker.dropped is None:
        P.append("the connection was never dropped at a publication")
    else:
        again = [p for p in pubs if p[0] == 2 and (p[1], p[2]) == broker.dropped]
        print("message without PUBACK: %s; sent again on the new connection: %d time(s)" % (broker.dropped, len(again)))
        if not again:
            P.append("the message whose PUBACK was lost was not sent again: %s" % (broker.dropped,))
    if broker.pings < 1:
        P.append("no ping while idle")
    if sim.overruns:
        P.append("%d bytes typed on the terminal were lost" % sim.overruns)
    P += broker.errors
    for p in P:
        print("FAIL: " + p)
    print("PASS" if not P else "FAIL")
    os._exit(0 if not P else 1)


if __name__ == "__main__":
    main()
