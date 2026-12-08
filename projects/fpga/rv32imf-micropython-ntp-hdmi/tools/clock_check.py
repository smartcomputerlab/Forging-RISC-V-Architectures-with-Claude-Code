#!/usr/bin/env python3
"""Checks the whole clock without hardware: the board (the boot ROM, boot/boot.hex, and the flash file with the
MicroPython image) runs in the instruction-level simulator (tools/mpysim.py) with the HDMI video model (tools/videomodel.py); the ESP32-C3 program
(esp32c3_micropython/main.py) runs unchanged on the PC: stand-ins replace only `machine` (its UART1 is wired to the
simulated board's UART1, both ways) and `network`; its clock (ticks_ms, sleep_ms) is the simulated board's, so both
sides keep the same time; its NTP requests go to a local stand-in for pool.ntp.org (UDP), which answers with a time
chosen by the test: 2026-03-29 00:59:52 UTC when it first answers, eight seconds before summer time begins.

Checked:
  - the stand-in drops the first NTP request: the ESP32-C3 sends NOTIME lines, the board shows "waiting", the
    request is made again and answered
  - every NTP request: 48 bytes, version 4, mode 3 (client)
  - the HDMI screen (read back from the model's pixels) shows the time, the date, the zone of the lines the ESP32-C3 sent;
    it goes from 01:59:59 "Sun 2026-03-29" "CET UTC+01:00" straight to 03:00:00 "CEST UTC+02:00" (no 02:xx)
  - the ESP32-C3 silent for 5 s (its UART output cut): the board counts by itself, "ESP32 silent N s" in red, the
    time going on; then the lines again: the right time, "NTP synced"
  - the board sent HELLO CLOCK; at the prompt: app.add_seconds (29 February 2028, the end of 2026, 28 February 2100,
    not a leap year), app.parse

    python3 tools/clock_check.py boot/boot.hex <flash file>        (CLOCK_PNG=screen.png: the final screen)
"""
import os
import re
import socket
import struct
import sys
import threading
import time
import types

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import mpysim     # noqa: E402
import lcdmodel   # noqa: E402
import videomodel  # noqa: E402

LOCK = threading.Lock()
T0 = 1774745992                    # 2026-03-29 00:59:52 UTC (summer time begins at 01:00:00 UTC)
NTP_DELTA = 2208988800


class NtpServer:
    def __init__(self, sim):
        self.sim = sim
        self.s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        self.s.bind(("127.0.0.1", 0))
        self.port = self.s.getsockname()[1]
        self.drop = 1                  # requests to leave unanswered
        self.requests = []
        self.errors = []
        self.mt0 = None                # the board time of the first answer
        threading.Thread(target=self.serve, daemon=True).start()

    def serve(self):
        while True:
            data, addr = self.s.recvfrom(512)
            self.requests.append(data)
            if len(data) != 48 or (data[0] >> 3) & 7 != 4 or data[0] & 7 != 3:
                self.errors.append("NTP request %r" % data[:4])
            if self.drop:
                self.drop -= 1
                continue
            with LOCK:
                mt = self.sim.mtime
            if self.mt0 is None:
                self.mt0 = mt
            t = T0 + (mt - self.mt0) / 1e6
            sec = int(t) + NTP_DELTA
            frac = int((t % 1) * (1 << 32))
            reply = bytearray(48)
            reply[0] = (0 << 6) | (4 << 3) | 4          # LI 0, version 4, mode 4 (server)
            reply[1] = 2                                 # stratum 2
            reply[40:48] = struct.pack("!II", sec, frac)
            self.s.sendto(bytes(reply), addr)


def board_modules(sim, state):
    machine = types.ModuleType("machine")

    class Pin:
        def __init__(self, n, *a, **k):
            self.n = n

    class UART:
        def __init__(self, n, baudrate=9600, tx=None, rx=None, rxbuf=256, **k):
            assert n == 1 and baudrate == 115200 and tx.n == 0 and rx.n == 1
            self.pos = 0

        def write(self, s):
            s = s if isinstance(s, str) else s.decode()
            state["sent"].append((sim.mtime, s))
            if not state["cut"]:
                with LOCK:
                    sim.receive1(s)

        def read(self, n=None):
            with LOCK:
                data = "".join(sim.uart1[self.pos:]).encode()
                self.pos = len(sim.uart1)
            return data or None

    machine.Pin, machine.UART = Pin, UART
    network = types.ModuleType("network")
    network.AP_IF, network.STA_IF = 1, 0

    class WLAN:
        def __init__(self, i):
            self.on = self.conn = False

        def active(self, on=None):
            if on is not None:
                self.on = on
            return self.on

        def config(self, *a, **k):
            pass

        def connect(self, ssid, pw):
            state["wifi"].append((ssid, pw))
            self.conn = True

        def disconnect(self):
            self.conn = False

        def isconnected(self):
            return self.conn

        def ifconfig(self):
            return ("192.168.43.20", "255.255.255.0", "192.168.43.1", "192.168.43.1")
    network.WLAN = WLAN
    sys.modules["machine"], sys.modules["network"] = machine, network


def main():
    P = []
    sim = mpysim.load(sys.argv[1], sys.argv[2])
    state = {"sent": [], "cut": False, "wifi": []}
    board_modules(sim, state)
    ntp = NtpServer(sim)
    sys.path.insert(0, os.path.join(HERE, "..", "esp32c3_micropython"))
    import main as esp  # noqa: E402  (the ESP32-C3 program, unchanged)
    esp_out = []
    esp.print = lambda *a: esp_out.append(" ".join(str(x) for x in a))
    # the ESP32-C3's clock: the simulated board's
    esp.ticks_ms = lambda: int(sim.mtime // 1000)
    esp.ticks_diff = lambda a, b: a - b

    def sleep_ms(ms):
        end = sim.mtime + ms * 1000
        while sim.mtime < end:
            time.sleep(0.0005)
    esp.sleep_ms = sleep_ms
    esp.RETRY_S = 2                                     # (30 s on the board; 2 s keeps the test short)
    real = socket.getaddrinfo
    esp.socket.getaddrinfo = lambda h, p, *a: (real("127.0.0.1", ntp.port, *a) if (h, p) == ("pool.ntp.org", 123)
                                               else (_ for _ in ()).throw(OSError("unexpected host %s" % h)))
    out = lambda: "".join(sim.uart)
    lcd_seen = []                                       # (board time, time, date, zone, status) as they change
    stop = threading.Event()

    def read_lcd():
        """the four lines of the HDMI screen, read back from the framebuffer's pixels"""
        f, t = sim.video.frame(), videomodel.read_text
        return (t(f, 32, 26, 4, 8), t(f, 48, 106, 2, 14), t(f, 8, 140, 1, 38), t(f, 8, 158, 1, 38))

    def run_sim():
        # a reading in the middle of a redraw shows a mix of the old and the new screen: a screen counts when the
        # framebuffer got no word since the previous reading (the redraw is over)
        k = 0
        prev = None
        while not stop.is_set():
            with LOCK:
                for _ in range(5000):
                    sim.step()
                k += 1
                if k % 20 == 0:
                    nw = sim.video.writes
                    if nw == prev and sim.video.on:
                        v = read_lcd()
                        if not lcd_seen or lcd_seen[-1][1:] != v:
                            lcd_seen.append((sim.mtime,) + v)
                    prev = nw
    threading.Thread(target=run_sim, daemon=True).start()

    def wait(cond, what, limit=900):
        t0 = time.time()
        while not cond():
            if time.time() - t0 > limit:
                raise SystemExit("FAIL: waiting for %s; board terminal:\n%s\nESP32-C3:\n%s"
                                 % (what, out()[-1500:], "\n".join(esp_out[-20:])))
            time.sleep(0.2)

    wait(lambda: "NTP clock: the time from the ESP32-C3" in out(), "the board's application")
    threading.Thread(target=esp.main, daemon=True).start()
    wait(lambda: any(v[3] == "CEST UTC+02:00" and v[1] >= "03:00:02" for v in lcd_seen), "summer time on the screen")
    # the ESP32-C3 silent for 5 s
    state["cut"] = True
    t_cut = sim.mtime
    wait(lambda: sim.mtime > t_cut + 5.5e6, "5 s of silence")
    silent = [v for v in lcd_seen if v[0] > t_cut and v[4].startswith("ESP32 silent")]
    state["cut"] = False
    t_back = sim.mtime
    wait(lambda: any(v[0] > t_back and v[4] == "NTP synced" for v in lcd_seen), "the lines again")
    wait(lambda: sim.mtime > t_back + 2e6, "two more seconds")
    shot = os.environ.get("CLOCK_PNG")                  # the screen as the monitor shows it (1280 x 720)
    if shot:
        with LOCK:
            videomodel.save_png(sim.video.rgb(), shot)
    stop.set()
    time.sleep(0.3)

    # ---- checks
    sent = [l for _, s in state["sent"] for l in s.splitlines()]
    times = [l for l in sent if l.startswith("TIME ")]
    print("WiFi:", state["wifi"][:1], "; NTP requests:", len(ntp.requests), "(the first one dropped)")
    print("ESP32-C3 sent %d lines, e.g.:" % len(sent))
    for l in sent[:3] + ["..."] + times[5:12]:
        print("   " + l)
    print("ESP32-C3 REPL:")
    for l in esp_out[:8]:
        print("   " + l)
    print("HDMI screen as it changed (board time, time, date, zone, status):")
    for v in lcd_seen:
        print("   %7.2f s  %s | %s | %s | %s" % ((v[0] / 1e6,) + v[1:]))
    if state["wifi"][:1] != [("PhoneAP", "smartcomputerlab")]:
        P.append("WiFi: %s" % state["wifi"])
    if len(ntp.requests) < 2:
        P.append("no second NTP request after the dropped one")
    if not any(l.startswith("NOTIME waiting for NTP (WiFi PhoneAP)") for l in sent):
        P.append("no NOTIME line before the first answer")
    if not any(v[4].startswith("waiting for NTP") for v in lcd_seen):
        P.append("the screen never showed 'waiting for NTP'")
    if "FPGA: HELLO CLOCK" not in esp_out:
        P.append("the ESP32-C3 did not get HELLO CLOCK")
    # every time the screen showed (from the lines, not counting alone) is one the ESP32-C3 sent
    shown = {(v[1], v[2], v[3]) for v in lcd_seen if v[4].startswith("NTP")}
    lines = set()
    for l in times:
        w = l.split()
        y, mo, d = w[1].split("-")
        lines.add((w[2], "%s %s" % (["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"][int(w[3])], w[1]),
                   "%s UTC%s%02d:%02d" % (w[4], "+" if int(w[5]) >= 0 else "-", abs(int(w[5])) // 60, abs(int(w[5])) % 60)))
    if not shown or not shown <= lines:
        P.append("the screen showed times the ESP32-C3 never sent: %s" % sorted(shown - lines)[:3])
    seq = [v[1] for v in lcd_seen if v[4].startswith("NTP")]
    if "01:59:59" not in seq or "03:00:00" not in seq or seq.index("03:00:00") != seq.index("01:59:59") + 1:
        P.append("no step from 01:59:59 to 03:00:00 on the screen: %s" % seq[:20])
    if any(s.startswith("02:") for s in seq):
        P.append("02:xx shown on the summer-time morning")
    if not any(v[2] == "Sun 2026-03-29" and v[3] == "CET UTC+01:00" and v[1] == "01:59:59" for v in lcd_seen):
        P.append("01:59:59 not shown with CET UTC+01:00")
    if not any(v[2] == "Sun 2026-03-29" and v[3] == "CEST UTC+02:00" and v[1] == "03:00:00" for v in lcd_seen):
        P.append("03:00:00 not shown with CEST UTC+02:00")
    # silence: counting alone, in red, the time going on second by second
    if len(silent) < 2:
        P.append("the screen did not show the board counting alone: %s" % silent)
    else:
        secs = [int(v[1][6:]) + 60 * int(v[1][3:5]) for v in silent]
        secs = [x for i, x in enumerate(secs) if i == 0 or x != secs[i - 1]]      # (the status line changes too)
        if len(secs) < 3 or any(b - a != 1 for a, b in zip(secs, secs[1:])):
            P.append("counting alone: %s" % [v[1] for v in silent])
    if "no time from the ESP32-C3" not in out() or "the ESP32-C3 again" not in out():
        P.append("the board's terminal does not report the silence and the return")
    # at the prompt
    with LOCK:
        sim.receive(3)
    k = 0
    while ">>> " not in out() and k < 20000:
        for _ in range(5000):
            sim.step()
        k += 1

    def repl(line, expect):
        n = out().count(">>> ")
        for ch in line + "\r":
            sim.receive(ord(ch))
        while out().count(">>> ") <= n:
            for _ in range(5000):
                sim.step()
        ans = out()[out().rindex(line):]
        print("   >>> %s  %s" % (line, ans[len(line):].replace("\r\n", " ").strip(" >")))
        if expect not in ans:
            P.append("REPL %r: %r" % (line, ans))
    repl("app.add_seconds((2028, 2, 28, 23, 59, 59, 0), 2)", "(2028, 2, 29, 0, 0, 1, 1)")
    repl("app.add_seconds((2026, 12, 31, 23, 59, 30, 3), 45)", "(2027, 1, 1, 0, 0, 15, 4)")
    repl("app.add_seconds((2100, 2, 28, 23, 0, 0, 6), 7200)", "(2100, 3, 1, 1, 0, 0, 0)")
    repl("app.parse('TIME 2026-12-05 09:31:07 5 CET +60 12')", "('time', (2026, 12, 5, 9, 31, 7, 5), 'CET', 60, 12)")
    P += ntp.errors
    print("board terminal (part):")
    for l in out().split("\r\n"):
        if re.match(r"\d\d:\d\d:\d\d |ESP32-C3:", l):
            print("   " + l)
    for p in P:
        print("FAIL: " + p)
    print("PASS" if not P else "FAIL")
    os._exit(0 if not P else 1)


if __name__ == "__main__":
    main()
