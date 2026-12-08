#!/usr/bin/env python3
"""Runs esp32c3_micropython/main.py (the MicroPython program for the ESP32-C3) on a PC, unchanged, against the
MicroPython system of the iCESugar-Pro in the instruction-level simulator (tools/mpysim.py: the boot ROM, the flash
file with the MicroPython image, app.py): stand-ins replace only the board modules (`machine.UART`, connected
to the simulated FPGA's UART1; `machine.Pin`; `network.WLAN`, which does nothing). The program's own web server then
serves the page on --port, and the test requests of tools/web_check.js are answered on --test-port:

    python3 tools/upy_check.py boot/boot.hex <flash file> --port 8767 --test-port 8768 &
    node tools/web_check.js 8767 shot.png 8768
"""
import argparse
import json
import os
import sys
import threading
import time
import types
import urllib.parse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import mpysim       # noqa: E402
import loan_check   # noqa: E402

LOCK = threading.Lock()


def board_modules(sim):
    machine = types.ModuleType("machine")

    class Pin:
        def __init__(self, n, *a, **k):
            self.n = n

    class UART:
        """UART1 of the ESP32-C3, wired to the simulated FPGA's UART1 (esp_tx / esp_rx)."""
        def __init__(self, n, baudrate=9600, tx=None, rx=None, rxbuf=256, **k):
            assert n == 1 and baudrate == 115200, "the FPGA's UART1 runs at 115200 baud"
            assert tx.n == 0 and rx.n == 1, "GPIO0 = TX, GPIO1 = RX"
            self.pos = 0

        def any(self):
            with LOCK:
                return len(sim.uart1) - self.pos

        def read(self, n=None):
            with LOCK:
                end = len(sim.uart1) if n is None else min(len(sim.uart1), self.pos + n)
                data = "".join(sim.uart1[self.pos:end]).encode()
                self.pos = end
            return data or None

        def write(self, s):
            with LOCK:
                sim.receive1(s if isinstance(s, str) else s.decode())
            return len(s)

    machine.Pin, machine.UART = Pin, UART
    network = types.ModuleType("network")
    network.AP_IF = 1
    network.STA_IF = 0

    class WLAN:
        def __init__(self, i):
            self.on = False
            self.txpower = 20

        def active(self, on=None):
            if on is not None:
                self.on = on
            return self.on

        def config(self, *args, **k):
            if args:                       # read a setting, e.g. config("txpower")
                return {"txpower": self.txpower}[args[0]]
            if "txpower" in k:
                self.txpower = k["txpower"]
            if "password" in k:
                assert len(k["password"]) >= 8

        def ifconfig(self):
            return ("192.168.4.1", "255.255.255.0", "192.168.4.1", "0.0.0.0")
    network.WLAN = WLAN
    sys.modules["machine"], sys.modules["network"] = machine, network


def run_sim(sim):
    while True:
        with LOCK:
            for _ in range(20000):
                sim.step()


def test_server(sim, port):
    class H(BaseHTTPRequestHandler):
        def log_message(self, *a):
            pass

        def do_GET(self):
            u = urllib.parse.urlparse(self.path)
            q = urllib.parse.parse_qs(u.query)
            if u.path == "/_test/usb":
                for ch in q.get("line", [""])[0] + "\r":
                    with LOCK:
                        sim.receive(ord(ch))
                    time.sleep(0.02)
                body = "typed"
            elif u.path == "/_test/lcd":
                with LOCK:
                    bad = loan_check.check_lcd(sim.lcd.frame, ("result", int(q["a100"][0]), int(q["i100"][0]), int(q["n"][0])))
                body = json.dumps({"ok": not bad, "problems": bad})
            elif u.path == "/_test/terminal":
                body = "".join(sim.uart)
            elif u.path == "/_test/expected":
                body = json.dumps([loan_check.fix2(x) for x in loan_check.loan(int(q["a100"][0]), int(q["i100"][0]), int(q["n"][0]))])
            else:
                self.send_response(404); self.end_headers(); return
            data = body.encode()
            self.send_response(200); self.send_header("Content-Length", str(len(data))); self.end_headers()
            self.wfile.write(data)
    ThreadingHTTPServer(("127.0.0.1", port), H).serve_forever()


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("rom")
    ap.add_argument("flash")
    ap.add_argument("--port", type=int, default=8767)
    ap.add_argument("--test-port", type=int, default=8768)
    args = ap.parse_args()
    sim = mpysim.load(args.rom, args.flash)
    board_modules(sim)
    sys.path.insert(0, os.path.join(HERE, "..", "esp32c3_micropython"))
    import main as upy  # noqa: E402  (the MicroPython program)
    threading.Thread(target=run_sim, args=(sim,), daemon=True).start()
    threading.Thread(target=test_server, args=(sim, args.test_port), daemon=True).start()
    upy.ANSWER_MS = 120000          # the simulated FPGA is much slower than the board
    upy.main(args.port)
