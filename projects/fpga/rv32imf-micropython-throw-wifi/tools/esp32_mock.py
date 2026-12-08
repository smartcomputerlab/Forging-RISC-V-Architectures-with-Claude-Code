#!/usr/bin/env python3
"""A stand-in for the ESP32 of esp32/throw_ap, in Python, connected to the MicroPython system of the iCESugar-Pro
running in the instruction-level simulator (tools/mpysim.py: the boot ROM, the flash file with the MicroPython image,
app.py): the whole system without hardware, for trying and testing the web page.

    python3 tools/esp32_mock.py boot/boot.hex <flash file> [--port 8080]

then open http://localhost:8080 . The page is the one in esp32/throw_ap/throw_ap.ino (read from the sketch, not
copied). The HTTP side does what the sketch does: GET /throw?v=..&a=.. sends "V A" to the FPGA's UART1 and waits for
the "RES web ..." or "ERR web ..." line; GET /results returns the last 20 throws (from the web page or the USB
terminal) and whether the FPGA has been heard. Bytes typed on stdin go to the FPGA's USB terminal (UART0) and its
output is printed, so terminal throws can be mixed in.

The simulated FPGA runs much slower than the board (Python), so a web request may wait several seconds here; the
sketch waits 3 s, this stand-in 120 s.
"""
import argparse
import json
import os
import re
import sys
import threading
import time
import urllib.parse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import mpysim  # noqa: E402

SKETCH = os.path.join(HERE, "..", "esp32", "throw_ap", "throw_ap.ino")
HISTORY = 20


def page_from_sketch():
    src = open(SKETCH).read()
    m = re.search(r'R"HTML\((.*?)\)HTML"', src, re.S)
    return m.group(1)


class Esp32:
    """The sketch's logic: history, the FPGA lines, the web request waiting for its answer."""

    def __init__(self, sim):
        self.sim = sim
        self.lock = threading.Lock()
        self.history = []
        self.fpga_seen = False
        self.rx_pos = 0                # bytes of sim.uart1 already read
        self.line = ""
        self.answer = None             # ("ok", dict) or ("err", text) for the web request in progress
        self.waiting = False

    def poll(self):
        with self.lock:
            out = self.sim.uart1
            while self.rx_pos < len(out):
                c = out[self.rx_pos]
                self.rx_pos += 1
                if c == "\n":
                    if self.line:
                        self.fpga_line(self.line)
                    self.line = ""
                elif c != "\r":
                    self.line += c

    def fpga_line(self, line):
        print("FPGA -> ESP32:", line, flush=True)
        if line.startswith("HELLO"):
            self.fpga_seen = True
        elif line.startswith("RES "):
            w = line.split()
            if len(w) == 8:
                t = dict(zip(("src", "v", "a", "r", "t", "h"), w[1:7]), us=int(w[7]))
                self.history = (self.history + [t])[-HISTORY:]
                self.fpga_seen = True
                if self.waiting and t["src"] == "web":
                    self.answer = ("ok", t)
        elif line.startswith("ERR "):
            self.fpga_seen = True
            if self.waiting and line.startswith("ERR web "):
                self.answer = ("err", line[8:])


def number_ok(s):
    return re.fullmatch(r"\d{0,4}(\.\d{0,2})?", s) is not None and re.search(r"\d", s) is not None


def make_handler(esp, page, test=False):
    class Handler(BaseHTTPRequestHandler):
        def log_message(self, *a):
            pass

        def reply(self, code, ctype, body):
            data = body.encode()
            self.send_response(code)
            self.send_header("Content-Type", ctype)
            self.send_header("Content-Length", str(len(data)))
            self.end_headers()
            self.wfile.write(data)

        def do_GET(self):
            u = urllib.parse.urlparse(self.path)
            q = urllib.parse.parse_qs(u.query)
            if u.path == "/":
                self.reply(200, "text/html", page)
            elif u.path == "/results":
                esp.poll()
                self.reply(200, "application/json",
                           json.dumps({"fpga": esp.fpga_seen, "throws": list(reversed(esp.history))}))
            elif u.path == "/throw":
                v, a = q.get("v", [""])[0].strip(), q.get("a", [""])[0].strip()
                if not (number_ok(v) and number_ok(a)):
                    self.reply(200, "application/json",
                               json.dumps({"ok": False, "error": "V and A: numbers, up to 4 digits and 2 decimals"}))
                    return
                esp.poll()
                esp.answer, esp.waiting = None, True
                esp.sim.receive1(v + " " + a + "\n")
                t0 = time.time()
                while esp.answer is None and time.time() - t0 < 120:
                    time.sleep(0.05)
                    esp.poll()
                esp.waiting = False
                if esp.answer is None:
                    body = {"ok": False, "error": "no answer from the FPGA (check the wiring and that it runs)"}
                elif esp.answer[0] == "ok":
                    body = {"ok": True, "throw": esp.answer[1]}
                else:
                    body = {"ok": False, "error": esp.answer[1]}
                self.reply(200, "application/json", json.dumps(body))
            elif test and u.path == "/_test/usb":                # tests only: type a line on the USB terminal
                for ch in q.get("line", [""])[0] + "\r":
                    esp.sim.receive(ord(ch))
                    time.sleep(0.02)
                self.reply(200, "text/plain", "typed")
            elif test and u.path == "/_test/lcd":                # tests only: does the LCD show this throw?
                import throw_check
                bad = throw_check.check_lcd(esp.sim.lcd.frame, ("result", int(q["v100"][0]), int(q["a100"][0])))
                self.reply(200, "application/json", json.dumps({"ok": not bad, "problems": bad}))
            elif test and u.path == "/_test/terminal":           # tests only: the USB terminal's output so far
                self.reply(200, "text/plain", "".join(esp.sim.uart))
            elif test and u.path == "/_test/expected":           # tests only: the model's R, T, H for a throw
                import throw_check
                v100, a100 = int(q["v100"][0]), int(q["a100"][0])
                self.reply(200, "application/json", json.dumps([throw_check.fix2(x) for x in throw_check.throw(v100, a100)]))
            else:
                self.reply(404, "text/plain", "not found")
    return Handler


def run_sim(sim, stop):
    """Runs the simulated FPGA; prints what it sends to its USB terminal."""
    shown = 0
    while not stop.is_set():
        with ESP.lock:
            for _ in range(20000):
                sim.step()
        out = "".join(sim.uart)
        if len(out) > shown:
            sys.stdout.write(out[shown:].replace("\r\n", "\n"))
            sys.stdout.flush()
            shown = len(out)


def type_stdin(sim):
    for line in sys.stdin:
        for ch in line.rstrip("\n") + "\r":
            sim.receive(ord(ch))
            time.sleep(0.02)


ESP = None


def start(rom, flash, port, test=False):
    """Starts the simulated system and the stand-in ESP32 web server; returns (sim, esp, server, stop)."""
    global ESP
    sim = mpysim.load(rom, flash)
    ESP = Esp32(sim)
    stop = threading.Event()
    threading.Thread(target=run_sim, args=(sim, stop), daemon=True).start()
    server = ThreadingHTTPServer(("127.0.0.1", port), make_handler(ESP, page_from_sketch(), test))
    threading.Thread(target=server.serve_forever, daemon=True).start()
    return sim, ESP, server, stop


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("rom")
    ap.add_argument("flash")
    ap.add_argument("--port", type=int, default=8080)
    ap.add_argument("--test", action="store_true", help="also answer the /_test/... requests of tools/web_check.js")
    args = ap.parse_args()
    sim, esp, server, stop = start(args.rom, args.flash, args.port, test=args.test)
    print("page at http://localhost:%d (type throws here for the USB terminal)" % args.port, flush=True)
    try:
        type_stdin(sim)
        while True:
            time.sleep(1)
    except KeyboardInterrupt:
        stop.set()
