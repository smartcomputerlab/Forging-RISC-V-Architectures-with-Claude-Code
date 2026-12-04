# MicroPython for an ESP32-C3 DevKit: WiFi access point and web page for the RV32IMF loan project on the
# iCESugar-Pro (the throw project's program, with the loan's form, link and table).
#
# The ESP32-C3 opens its own WiFi network and serves one web page. On the page you type the amount A of a loan, the
# yearly interest rate I (%) and the duration N (years); the ESP32-C3 sends "A I N" to the FPGA over UART1. The RISC-V
# core (MicroPython) computes the monthly payment M, the total paid T and the total interest C on its FPU, shows them
# on the USB terminal and on the 0.96-inch LCD, and answers with one line, which the page shows. Loans typed on the
# FPGA's USB terminal are sent here too, so the page lists every loan (the last 20).
#
# Wiring (iCESugar-Pro header P2, left PMOD spot, row A; the ESP32-C3 has its own USB power):
#   P2 column 1 (F2, FPGA TX)  ->  GPIO1 (UART1 RX here)
#   P2 column 2 (D1, FPGA RX)  <-  GPIO0 (UART1 TX here)
#   P2 column 5 (GND)          --  GND
#
# Use: copy this file to the board as main.py (Thonny: File > Save as > MicroPython device; or
#   mpremote cp main.py :main.py), reset the board, join the WiFi network "iCESugar-Loan" (password "loan1234")
# and open http://192.168.4.1 . The REPL (USB) prints what happens.
#
# The link (115200 baud 8N1, one ASCII line per message, LF at the end):
#   ESP32 -> FPGA   "200000 3.5 20"                                              a loan from the web page
#   FPGA -> ESP32   "HELLO RV32IMF loan"                                         the FPGA has started
#                   "RES web 200000.00 3.50 20 1159.92 278380.66 78380.66 3451"  source (web / usb), A, I, N, M, T, C, us
#                   "ERR web N must be 1 to 50 years"                            a refused loan

import json
import select
import socket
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

from machine import UART, Pin
import network

# ---- settings
AP_SSID = "iCESugar-Loan"
AP_PASS = "loan1234"                     # at least 8 characters (WPA2)
TX_POWER = 8.5                            # dBm. Many small ESP32-C3 boards (compact antenna) do not get WiFi
                                          # working at full power (about 20 dBm): 8.5, or even 5.0, fixes it
UART_TX_PIN = 0                           # GPIO0 -> FPGA RX (P2 column 2)
UART_RX_PIN = 1                           # GPIO1 <- FPGA TX (P2 column 1)
BAUD = 115200                             # the FPGA's UART speed
ANSWER_MS = 3000                          # how long a web request waits for the FPGA
HISTORY = 20

uart = None
history = []                              # loans, newest last: dicts src, a, i, n, m, t, c, us
fpga_seen = False
rx_line = b""
waiting = False
answer = None                             # ("ok", loan) or ("err", text) for the web request in progress


# ---------------------------------------------------------------------------------------------- the FPGA side

def fpga_line(line):
    """One whole line from the FPGA."""
    global fpga_seen, answer
    print("FPGA:", line)
    if line.startswith("HELLO"):
        fpga_seen = True
    elif line.startswith("RES "):
        w = line.split()
        if len(w) == 9:
            t = {"src": w[1], "a": w[2], "i": w[3], "n": w[4], "m": w[5], "t": w[6], "c": w[7], "us": int(w[8])}
            history.append(t)
            if len(history) > HISTORY:
                history.pop(0)
            fpga_seen = True
            if waiting and t["src"] == "web":
                answer = ("ok", t)
    elif line.startswith("ERR "):
        fpga_seen = True
        if waiting and line.startswith("ERR web "):
            answer = ("err", line[8:])


def poll_fpga():
    """Reads whatever the FPGA has sent."""
    global rx_line
    n = uart.any()
    if not n:
        return
    data = uart.read(n)
    if not data:
        return
    for b in data:
        if b == 10:                                     # LF
            if rx_line:
                try:
                    fpga_line(rx_line.decode())
                except Exception as e:
                    print("bad line from the FPGA:", rx_line, e)
            rx_line = b""
        elif b != 13 and len(rx_line) < 200:
            rx_line += bytes([b])


def number_ok(s, max_int, max_frac):
    """Up to max_int digits before the point and max_frac after (the FPGA checks again)."""
    if "." in s:
        ip, fp = s.split(".", 1)
        if max_frac == 0:
            return False
    else:
        ip, fp = s, ""
    if len(ip) + len(fp) == 0 or len(ip) > max_int or len(fp) > max_frac:
        return False
    return (ip == "" or ip.isdigit()) and (fp == "" or fp.isdigit())


def do_loan(a, i, n):
    """Sends "A I N" to the FPGA and waits for its answer: a JSON-ready dict."""
    global waiting, answer
    a, i, n = a.strip(), i.strip(), n.strip()
    if not (number_ok(a, 7, 2) and number_ok(i, 2, 2) and number_ok(n, 2, 0)):
        return {"ok": False, "error": "A: up to 7 digits and 2 decimals; I: % up to 99.99; N: whole years"}
    poll_fpga()                                         # take in anything older first
    waiting, answer = True, None
    uart.write(a + " " + i + " " + n + "\n")
    print("to FPGA:", a, i, n)
    t0 = ticks_ms()
    while answer is None and ticks_diff(ticks_ms(), t0) < ANSWER_MS:
        poll_fpga()
        sleep_ms(1)
    waiting = False
    if answer is None:
        return {"ok": False, "error": "no answer from the FPGA (check the wiring and that it runs)"}
    if answer[0] == "ok":
        return {"ok": True, "loan": answer[1]}
    return {"ok": False, "error": answer[1]}


# ------------------------------------------------------------------------------------------------- the page

PAGE = """<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Loan - RV32IMF on iCESugar-Pro</title>
<style>
 body{font-family:system-ui,sans-serif;margin:0;padding:16px;background:#f4f6f8;color:#1c2430}
 h1{font-size:1.3em;margin:0 0 4px} .sub{color:#5a6573;margin:0 0 16px;font-size:.9em}
 .card{background:#fff;border-radius:10px;padding:14px;margin-bottom:14px;box-shadow:0 1px 3px rgba(0,0,0,.12)}
 label{display:inline-block;margin:4px 12px 4px 0} input{width:7em;font-size:1.05em;padding:6px}
 button{font-size:1.05em;padding:7px 18px;border:0;border-radius:6px;background:#1b5fae;color:#fff}
 .res{font-size:1.15em;line-height:1.7} .err{color:#b3261e} .ok{color:#1b7a3a}
 .wide{overflow-x:auto} table{border-collapse:collapse;width:100%;font-size:.8em} th,td{text-align:right;padding:5px 4px;border-bottom:1px solid #e3e7ec;white-space:nowrap}
 th:first-child,td:first-child{text-align:left} .dot{display:inline-block;width:.7em;height:.7em;border-radius:50%}
</style></head><body>
<h1>Monthly repayment of a loan</h1>
<p class="sub">Computed by the RV32IMF core (FPU, MicroPython) on the iCESugar-Pro FPGA: M = A&middot;r / (1 &minus; (1+r)<sup>&minus;n</sup>), r = I/12/100, n = 12&middot;N.
 FPGA: <span id="fpga"><span class="dot" style="background:#999"></span> unknown</span></p>
<div class="card">
 <form id="f">
  <label>Amount A <input id="a" inputmode="decimal" value="200000" required></label>
  <label>Rate I (%/year) <input id="i" inputmode="decimal" value="3.5" required></label>
  <label>Years N <input id="n" inputmode="numeric" value="20" required></label>
  <button>Compute</button>
 </form>
</div>
<div class="card res" id="out">Type A, I and N and press Compute.</div>
<div class="card">
 <b>Last loans</b> (from this page or the FPGA's USB terminal)
 <div class="wide"><table><thead><tr><th>from</th><th>A</th><th>I %</th><th>N</th><th>M</th><th>T</th><th>C</th><th>&micro;s</th></tr></thead>
 <tbody id="hist"></tbody></table></div>
 <small>M monthly payment, T total paid, C total interest</small>
</div>
<script>
const $=id=>document.getElementById(id);
function row(t){return '<tr><td>'+t.src+'</td><td>'+t.a+'</td><td>'+t.i+'</td><td>'+t.n+'</td><td>'+t.m+'</td><td>'+t.t+'</td><td>'+t.c+'</td><td>'+t.us+'</td></tr>';}
async function refresh(){
 try{const j=await (await fetch('/results')).json();
  $('fpga').innerHTML=j.fpga?'<span class="dot" style="background:#1b7a3a"></span> connected':'<span class="dot" style="background:#b3261e"></span> not heard yet';
  $('hist').innerHTML=j.loans.map(row).join('');}catch(e){}
}
$('f').onsubmit=async e=>{
 e.preventDefault(); $('out').textContent='Computing...';
 const q=k=>encodeURIComponent($(k).value.trim());
 try{const j=await (await fetch('/loan?a='+q('a')+'&i='+q('i')+'&n='+q('n'))).json();
  if(j.ok){const t=j.loan;
   $('out').innerHTML='<span class="ok">A = '+t.a+', I = '+t.i+' % per year, N = '+t.n+' years</span><br>monthly payment M = <b>'+t.m+'</b><br>total paid T = <b>'+t.t+'</b><br>total interest C = <b>'+t.c+'</b><br><small>computed in '+t.us+' &micro;s on the FPGA, also shown on its LCD</small>';}
  else $('out').innerHTML='<span class="err">'+j.error+'</span>';
 }catch(e){$('out').innerHTML='<span class="err">no answer from the ESP32</span>';}
 refresh();
};
refresh(); setInterval(refresh,2000);
</script></body></html>"""


# --------------------------------------------------------------------------------------------- the web server

def url_decode(s):
    s = s.replace("+", " ")
    out, k = "", 0
    while k < len(s):
        c = s[k]
        if c == "%" and k + 3 <= len(s):
            try:
                out += chr(int(s[k + 1:k + 3], 16))
                k += 3
                continue
            except ValueError:
                pass
        out += c
        k += 1
    return out


def parse_query(q):
    args = {}
    for part in q.split("&"):
        if "=" in part:
            k, v = part.split("=", 1)
            args[url_decode(k)] = url_decode(v)
    return args


def send(conn, code, ctype, body):
    if isinstance(body, str):
        body = body.encode()
    head = "HTTP/1.1 %d %s\r\nContent-Type: %s\r\nContent-Length: %d\r\nConnection: close\r\n\r\n" % (
        code, "OK" if code == 200 else "Not Found", ctype, len(body))
    conn.sendall(head.encode())
    conn.sendall(body)


def handle(conn):
    req = b""
    while b"\r\n\r\n" not in req and len(req) < 2048:
        chunk = conn.recv(512)
        if not chunk:
            break
        req += chunk
    first = req.split(b"\r\n", 1)[0].decode()           # "GET /loan?a=200000&i=3.5&n=20 HTTP/1.1"
    parts = first.split(" ")
    if len(parts) < 2:
        return
    path, _, query = parts[1].partition("?")
    if path == "/":
        send(conn, 200, "text/html", PAGE)
    elif path == "/loan":
        q = parse_query(query)
        send(conn, 200, "application/json", json.dumps(do_loan(q.get("a", ""), q.get("i", ""), q.get("n", ""))))
    elif path == "/results":
        poll_fpga()
        body = {"fpga": fpga_seen, "loans": list(reversed(history))}
        send(conn, 200, "application/json", json.dumps(body))
    else:
        send(conn, 404, "text/plain", "not found")


def start_ap():
    sta = network.WLAN(network.STA_IF)         # the station interface is not used: off
    sta.active(False)
    ap = network.WLAN(network.AP_IF)
    ap.active(True)
    try:
        ap.config(txpower=TX_POWER)            # first: lower transmit power (see TX_POWER above)
    except Exception as e:
        print("could not set txpower:", e)
    ap.config(essid=AP_SSID, password=AP_PASS, authmode=3)   # 3 = WPA2-PSK
    t0 = ticks_ms()
    while not ap.active() and ticks_diff(ticks_ms(), t0) < 10000:
        sleep_ms(100)
    if not ap.active():
        print("the access point did not start: try a lower TX_POWER (e.g. 5.0)")
    try:
        power = ap.config("txpower")
    except Exception:
        power = "?"
    print("Access point", AP_SSID, "(password %s, txpower %s dBm) - page at http://%s" % (AP_PASS, power, ap.ifconfig()[0]))


def main(port=80):
    global uart
    uart = UART(1, baudrate=BAUD, tx=Pin(UART_TX_PIN), rx=Pin(UART_RX_PIN), rxbuf=1024)
    start_ap()
    srv = socket.socket()
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind(socket.getaddrinfo("0.0.0.0", port)[0][-1])
    srv.listen(4)
    poller = select.poll()
    poller.register(srv, select.POLLIN)
    print("web server on port", port)
    while True:
        poll_fpga()                                      # results typed on the FPGA's terminal arrive any time
        if poller.poll(20):                              # a browser connects
            conn, _ = srv.accept()
            try:
                conn.settimeout(3)
                handle(conn)
            except Exception as e:
                print("request failed:", e)
            finally:
                conn.close()
            gc.collect()


if __name__ == "__main__":
    main()
