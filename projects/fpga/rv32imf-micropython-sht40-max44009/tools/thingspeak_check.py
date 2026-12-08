#!/usr/bin/env python3
"""Checks the whole chain without hardware: the real system (the boot ROM, boot/boot.hex, and the flash file with the
MicroPython image) runs in the instruction-level simulator (tools/mpysim.py) with the SHT40 and MAX44009 models on its I2C bus;
its UART1 output goes to the ESP32-C3 program (esp32c3_micropython/main.py, run unchanged on the PC: stand-ins replace
only the board modules `machine` and `network`); the program sends its updates over TCP to a local stand-in for
api.thingspeak.com written here, which checks every request and refuses updates that come too soon, as ThingSpeak
does (the answer 0). Nothing is sent to the real ThingSpeak.

    python3 tools/thingspeak_check.py boot/boot.hex <flash file>

The station measures every 10 s of board time, which is about a minute of the simulator's time, so the minimum
interval of the test is scaled to the simulator: INTERVAL_S of real time for ThingSpeak's 15 s (the program's
MIN_INTERVAL_MS is set to INTERVAL_S + 1 s, like 16 s for 15 s), long enough that some readings must be skipped.

Checked:
  - every request: GET /update?api_key=<the channel's write key>&field1=<T>&field2=<RH>&field3=<lux> (the fields
    the reading has, nothing else), HTTP/1.0 or
    1.1 with a Host header for api.thingspeak.com
  - every accepted update carries a reading the station sent, with its exact digits; the readings go out in order,
    each at most once; a reading is skipped only when a newer one came before the update could be made
  - no update sooner than the interval after the last one (the stand-in would answer 0, and that is counted as a fault)
  - a reading without the SHT40 (unplugged in the model: "-" for T and RH) is sent with field 3 alone
  - failures injected by the stand-in: an HTTP 500, the answer 0, a connection closed without an answer: each time
    the program tries again after the interval, with the newest reading, and the next update is accepted
  - the newest reading is sent in the end
"""
import os
import socket
import sys
import threading
import time
import types
import urllib.parse

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import mpysim         # noqa: E402

LOCK = threading.Lock()
INTERVAL_S = 130.0                         # the test's "15 s" (two readings and more of the simulator's time)
KEY = "YOX31M0EDKO0JATK"


# ------------------------------------------------------------------------------- a strict ThingSpeak stand-in

class ThingSpeak:
    def __init__(self):
        self.srv = socket.socket()
        self.srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        self.srv.bind(("127.0.0.1", 0))
        self.srv.listen(4)
        self.port = self.srv.getsockname()[1]
        self.requests = []                  # (time, fields dict or None, answer)
        self.entries = []                   # accepted: (time, field1, field2)
        self.errors = []
        self.inject = []                    # failures to answer with, one per request, in this order
        self.last_ok = None
        threading.Thread(target=self.serve, daemon=True).start()

    def serve(self):
        while True:
            c, _ = self.srv.accept()
            try:
                self.handle(c)
            except Exception as e:
                self.errors.append("request handling: %s" % e)
            finally:
                c.close()

    def handle(self, c):
        c.settimeout(10)
        data = b""
        while b"\r\n\r\n" not in data and len(data) < 4096:
            chunk = c.recv(1024)
            if not chunk:
                break
            data += chunk
        now = time.time()
        head = data.split(b"\r\n\r\n", 1)[0].decode("latin-1").split("\r\n")
        req = head[0].split(" ")
        hdrs = {h.split(":", 1)[0].strip().lower(): h.split(":", 1)[1].strip() for h in head[1:] if ":" in h}
        if len(req) != 3 or req[0] != "GET" or req[2] not in ("HTTP/1.0", "HTTP/1.1"):
            self.errors.append("bad request line %r" % head[0])
            c.sendall(b"HTTP/1.0 400 Bad Request\r\n\r\n")
            return
        if hdrs.get("host") != "api.thingspeak.com":
            self.errors.append("Host header %r" % hdrs.get("host"))
        u = urllib.parse.urlsplit(req[1])
        q = urllib.parse.parse_qs(u.query, keep_blank_values=True)
        if (u.path != "/update" or "api_key" not in q or not set(q) - {"api_key"}
                or not set(q) <= {"api_key", "field1", "field2", "field3"} or any(len(v) != 1 for v in q.values())):
            self.errors.append("bad request %r" % req[1])
        fields = {k: v[0] for k, v in q.items()}
        if fields.get("api_key") != KEY:
            self.errors.append("write key %r" % fields.get("api_key"))
        # injected failures
        if self.inject:
            kind = self.inject.pop(0)
            self.requests.append((now, fields, kind))
            if kind == "500":
                c.sendall(b"HTTP/1.0 500 Internal Server Error\r\nContent-Length: 0\r\n\r\n")
            elif kind == "zero":
                c.sendall(b"HTTP/1.0 200 OK\r\nContent-Type: text/plain\r\nContent-Length: 1\r\n\r\n0")
            # "drop": close without an answer
            return
        if self.last_ok is not None and now - self.last_ok < INTERVAL_S:
            self.errors.append("update %.1f s after the last one (less than %.0f s): ThingSpeak answers 0"
                               % (now - self.last_ok, INTERVAL_S))
            self.requests.append((now, fields, "too soon"))
            c.sendall(b"HTTP/1.0 200 OK\r\nContent-Length: 1\r\n\r\n0")
            return
        self.last_ok = now
        self.entries.append((now, {k: v for k, v in fields.items() if k != "api_key"}))
        body = str(len(self.entries)).encode()
        self.requests.append((now, fields, "entry %d" % len(self.entries)))
        c.sendall(b"HTTP/1.1 200 OK\r\nContent-Type: text/plain; charset=utf-8\r\nContent-Length: %d\r\n"
                  b"Connection: close\r\n\r\n%s" % (len(body), body))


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
    sim = mpysim.load(sys.argv[1], sys.argv[2])
    dev = sim.i2c_dev
    WLAN = board_modules(sim)
    ts = ThingSpeak()
    sys.path.insert(0, os.path.join(HERE, "..", "esp32c3_micropython"))
    import main as upy  # noqa: E402  (the MicroPython program, unchanged)
    # the program keeps its own host name (it goes into the Host header); only the name lookup is redirected
    real_getaddrinfo = socket.getaddrinfo
    looked_up = []

    def getaddrinfo(host, port, *a, **k):
        looked_up.append((host, port))
        if host == "api.thingspeak.com":
            return real_getaddrinfo("127.0.0.1", ts.port, *a, **k)
        raise OSError("the test resolves only api.thingspeak.com, not %r" % host)
    upy.socket.getaddrinfo = getaddrinfo
    upy.MIN_INTERVAL_MS = int((INTERVAL_S + 1) * 1000)
    P = []
    seen = []                                       # (time, line) of every complete UART1 line, when it arrived

    stop = threading.Event()

    def run_sim():
        while not stop.is_set():
            with LOCK:
                for _ in range(20000):
                    sim.step()
                lines = "".join(sim.uart1).split("\n")[:-1]
                while len(seen) < len(lines):
                    seen.append((time.time(), lines[len(seen)]))
    threading.Thread(target=run_sim, daemon=True).start()
    threading.Thread(target=upy.main, daemon=True).start()

    def wait(cond, what, limit=1500):
        t0 = time.time()
        while not cond():
            if time.time() - t0 > limit:
                raise SystemExit("FAIL: waiting for %s; UART1 so far: %r" % (what, [l for _, l in seen]))
            time.sleep(0.5)

    def readings():
        return [l for _, l in seen if l.startswith("ENV ")]

    def fields_of(line):
        w = line.split()
        return {"field%d" % k: w[2 + k] for k in (1, 2, 3) if w[2 + k] != "-"}

    wait(lambda: len(ts.entries) >= 1, "the first update")
    ts.inject = ["500", "zero", "drop"]              # the next three requests fail, one way each
    print("the stand-in answers the next three requests with: HTTP 500, the answer 0, a closed connection")
    wait(lambda: not ts.inject and len(ts.entries) >= 2, "an update accepted after the three failures")
    with LOCK:
        sim.sht.present = False                      # the SHT40 unplugged: T and RH "-", the light still there
    wait(lambda: any(r.split()[3] == "-" for r in readings()), "a reading without the SHT40")
    k_partial = len(readings())
    wait(lambda: len(ts.entries) >= 3, "an update after it")
    with LOCK:
        sim.sht.present = True
        sim.sht.temp, sim.sht.rh = -3.07, 87.5
        sim.light.lux = 12345.0
    lux_new = "%.2f" % sim.light.value(12345.0)
    wait(lambda: any(r.split()[3] == "-3.07" and r.split()[5] == lux_new for r in readings()), "a reading with new values")
    n_last = readings()[-1]
    wait(lambda: ts.entries and ts.entries[-1][1] == fields_of(n_last) and readings()[-1] == n_last,
         "the newest reading sent", 1500)
    stop.set()

    # ---- checks
    print("WiFi:", WLAN.log[:2])
    if WLAN.log[:2] != [("txpower", 8.5), ("connect", "PhoneAP", "smartcomputerlab")]:
        P.append("WiFi: %s" % WLAN.log)
    t_start = seen[0][0]
    print("UART1 from the station (s after its first line):")
    for t, l in seen:
        print("  %6.1f  %s" % (t - t_start, l))
    print("requests to the ThingSpeak stand-in:")
    for t, f, a in ts.requests:
        print("  %6.1f  %s -> %s" % (t - t_start, " ".join("%s=%s" % (k, f[k]) for k in sorted(f) if k != "api_key"), a))
    good = readings()
    sent_idx = []
    for t, f in ts.entries:
        # the reading this update carries (exactly its fields), and it must be the newest the station had sent by then
        match = [k for k, (tl, l) in enumerate(seen) if l.startswith("ENV ") and fields_of(l) == f and tl <= t]
        if not match:
            P.append("update %s matches no reading sent before it" % f)
            continue
        k = match[-1]
        sent_idx.append(k)
        newer = [l for tl, l in seen[k + 1:] if tl <= t and l.startswith("ENV ")]
        if newer:
            P.append("update %s was not the newest reading (%r had come)" % (f, newer[-1]))
    if sent_idx != sorted(set(sent_idx)):
        P.append("readings sent out of order or twice: %s" % sent_idx)
    for t, f, a in ts.requests:
        f = {k: v for k, v in f.items() if k != "api_key"}
        if not [l for _, l in seen if l.startswith("ENV ") and fields_of(l) == f]:
            P.append("a request carries values no reading had: %s" % f)
    partial = [ts.entries[j][1] for j, k in enumerate(sent_idx) if seen[k][1].split()[3] == "-"]
    print("updates without the SHT40 (field 3 only): %s" % partial)
    if not partial:
        P.append("no reading without the SHT40 was sent (with its light value alone)")
    gaps = [b[0] - a[0] for a, b in zip(ts.entries, ts.entries[1:])]
    if gaps and min(gaps) < INTERVAL_S:
        P.append("updates %.1f s apart, less than %.0f s" % (min(gaps), INTERVAL_S))
    injected = [a for _, _, a in ts.requests if a in ("500", "zero", "drop")]
    if injected != ["500", "zero", "drop"]:
        P.append("injected failures seen: %s" % injected)
    skipped = len(good) - len(sent_idx)
    print("%d readings, %d updates accepted (%d skipped: a newer one came first), %d requests; gaps between updates "
          "%s s" % (len(good), len(ts.entries), skipped, len(ts.requests), ", ".join("%.0f" % g for g in gaps)))
    if skipped < 1:
        P.append("no reading was ever skipped: the pacing was not tested")
    if {h for h, _ in looked_up} != {"api.thingspeak.com"} or {p for _, p in looked_up} != {80}:
        P.append("name lookups: %s" % sorted(set(looked_up)))
    P += ts.errors
    for p in P:
        print("FAIL: " + p)
    print("PASS" if not P else "FAIL")
    os._exit(0 if not P else 1)


if __name__ == "__main__":
    main()
