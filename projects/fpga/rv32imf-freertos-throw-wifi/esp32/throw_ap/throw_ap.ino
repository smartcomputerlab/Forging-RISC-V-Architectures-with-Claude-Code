/*
 * ESP32 WiFi access point and web page for the RV32IMF throw project on the iCESugar-Pro.
 *
 * The ESP32 opens its own WiFi network (access point) and serves one web page. On the page you type the speed V
 * (m/s) and the angle A (degrees) of a throw; the ESP32 sends "V A" to the FPGA over UART2. The RISC-V core computes
 * the distance R, the flight time T and the highest point H on its FPU, shows them on the USB terminal and on the
 * 0.96-inch LCD, and answers with one line, which the page shows. Throws typed on the FPGA's USB terminal are sent
 * to the ESP32 too, so the page lists every throw (the last 20).
 *
 * Wiring (iCESugar-Pro header P2, left PMOD spot, row A; the ESP32 has its own USB power):
 *   P2 column 1 (F2, FPGA TX)  ->  GPIO16 (RX2)
 *   P2 column 2 (D1, FPGA RX)  <-  GPIO17 (TX2)
 *   P2 column 5 (GND)          --  GND
 *
 * Use: join the WiFi network "iCESugar-Throw" (password "throw1234") with a phone or a PC, open http://192.168.4.1
 *
 * The link (115200 baud 8N1, one ASCII line per message, LF at the end):
 *   ESP32 -> FPGA   "20 45"                              a throw from the web page
 *   FPGA -> ESP32   "HELLO RV32IMF throw"                the FPGA has started
 *                   "RES web 20.00 45.00 40.77 2.88 10.19 40"
 *                                                        a result: source (web / usb), V, A, R, T, H, microseconds
 *                   "ERR web A must be 0 to 90 degrees"  a refused throw
 *
 * Arduino IDE: board package "esp32" by Espressif (Boards Manager), board "ESP32 Dev Module". No other library.
 * The ESP32's own USB serial port (115200 baud) prints what it does, for debugging.
 */
#include <WiFi.h>
#include <WebServer.h>

// ---- settings
static const char *AP_SSID = "iCESugar-Throw";
static const char *AP_PASS = "throw1234";        // at least 8 characters (WPA2)
static const int FPGA_RX_PIN = 16;               // GPIO16 <- FPGA TX
static const int FPGA_TX_PIN = 17;               // GPIO17 -> FPGA RX
static const unsigned long ANSWER_MS = 3000;     // how long a web request waits for the FPGA

WebServer server(80);

// ---- the throws seen (newest last), from the web page or the FPGA's USB terminal
struct Throw {
  String src, v, a, r, t, h;
  long us;
};
static const int HISTORY = 20;
static Throw history[HISTORY];
static int nHistory = 0;

static bool fpgaSeen = false;                    // a HELLO or a result has been received
static String rxLine;                            // the line being received from the FPGA

// the answer to the web request in progress
static bool waiting = false;
static bool answered = false;
static bool answerOk = false;
static Throw answer;
static String answerError;

static void addHistory(const Throw &t) {
  if (nHistory == HISTORY) {
    for (int k = 1; k < HISTORY; k++) history[k - 1] = history[k];
    nHistory--;
  }
  history[nHistory++] = t;
}

// splits "a b c ..." into words
static int splitWords(const String &s, String *w, int max) {
  int n = 0, i = 0;
  while (n < max) {
    while (i < (int)s.length() && s[i] == ' ') i++;
    if (i >= (int)s.length()) break;
    int j = s.indexOf(' ', i);
    if (j < 0) j = s.length();
    w[n++] = s.substring(i, j);
    i = j;
  }
  return n;
}

// one whole line from the FPGA
static void fpgaLine(const String &line) {
  Serial.print("FPGA: ");
  Serial.println(line);
  if (line.startsWith("HELLO")) {
    fpgaSeen = true;
  } else if (line.startsWith("RES ")) {
    String w[8];
    if (splitWords(line, w, 8) == 8) {
      Throw t;
      t.src = w[1]; t.v = w[2]; t.a = w[3]; t.r = w[4]; t.t = w[5]; t.h = w[6]; t.us = w[7].toInt();
      addHistory(t);
      fpgaSeen = true;
      if (waiting && t.src == "web") { answer = t; answerOk = true; answered = true; }
    }
  } else if (line.startsWith("ERR ")) {
    fpgaSeen = true;
    if (waiting && line.startsWith("ERR web ")) { answerError = line.substring(8); answerOk = false; answered = true; }
  }
}

// reads whatever the FPGA has sent
static void pollFpga() {
  while (Serial2.available()) {
    char c = (char)Serial2.read();
    if (c == '\n') {
      if (rxLine.length() > 0) fpgaLine(rxLine);
      rxLine = "";
    } else if (c != '\r' && rxLine.length() < 200) {
      rxLine += c;
    }
  }
}

static String jsonEscape(const String &s) {
  String o;
  for (unsigned k = 0; k < s.length(); k++) {
    char c = s[k];
    if (c == '"' || c == '\\') { o += '\\'; o += c; }
    else if (c >= 0x20 && c < 0x7f) o += c;
  }
  return o;
}

static String throwJson(const Throw &t) {
  return String("{\"src\":\"") + jsonEscape(t.src) + "\",\"v\":\"" + jsonEscape(t.v) + "\",\"a\":\"" + jsonEscape(t.a) +
         "\",\"r\":\"" + jsonEscape(t.r) + "\",\"t\":\"" + jsonEscape(t.t) + "\",\"h\":\"" + jsonEscape(t.h) +
         "\",\"us\":" + String(t.us) + "}";
}

// a number with up to 4 digits before the point and 2 after (the FPGA checks again)
static bool numberOk(const String &s) {
  int dot = s.indexOf('.');
  String ip = dot < 0 ? s : s.substring(0, dot);
  String fp = dot < 0 ? "" : s.substring(dot + 1);
  if (ip.length() + fp.length() == 0 || ip.length() > 4 || fp.length() > 2) return false;
  for (unsigned k = 0; k < ip.length(); k++) if (!isDigit(ip[k])) return false;
  for (unsigned k = 0; k < fp.length(); k++) if (!isDigit(fp[k])) return false;
  return true;
}

// ---- GET /throw?v=20&a=45 : asks the FPGA, waits for its answer
static void handleThrow() {
  String v = server.arg("v"), a = server.arg("a");
  v.trim(); a.trim();
  if (!numberOk(v) || !numberOk(a)) {
    server.send(200, "application/json", "{\"ok\":false,\"error\":\"V and A: numbers, up to 4 digits and 2 decimals\"}");
    return;
  }
  pollFpga();                                    // take in anything older first
  waiting = true; answered = false;
  Serial2.print(v + " " + a + "\n");
  Serial.println("to FPGA: " + v + " " + a);
  unsigned long t0 = millis();
  while (!answered && millis() - t0 < ANSWER_MS) { pollFpga(); delay(1); }
  waiting = false;
  if (!answered) {
    server.send(200, "application/json", "{\"ok\":false,\"error\":\"no answer from the FPGA (check the wiring and that it runs)\"}");
  } else if (answerOk) {
    server.send(200, "application/json", String("{\"ok\":true,\"throw\":") + throwJson(answer) + "}");
  } else {
    server.send(200, "application/json", String("{\"ok\":false,\"error\":\"") + jsonEscape(answerError) + "\"}");
  }
}

// ---- GET /results : the history, newest first
static void handleResults() {
  pollFpga();
  String s = String("{\"fpga\":") + (fpgaSeen ? "true" : "false") + ",\"throws\":[";
  for (int k = nHistory - 1; k >= 0; k--) {
    s += throwJson(history[k]);
    if (k > 0) s += ",";
  }
  s += "]}";
  server.send(200, "application/json", s);
}

// ---- GET / : the page (no external files: the access point has no internet)
static const char PAGE[] PROGMEM = R"HTML(<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Throw - RV32IMF on iCESugar-Pro</title>
<style>
 body{font-family:system-ui,sans-serif;margin:0;padding:16px;background:#f4f6f8;color:#1c2430}
 h1{font-size:1.3em;margin:0 0 4px} .sub{color:#5a6573;margin:0 0 16px;font-size:.9em}
 .card{background:#fff;border-radius:10px;padding:14px;margin-bottom:14px;box-shadow:0 1px 3px rgba(0,0,0,.12)}
 label{display:inline-block;margin:4px 12px 4px 0} input{width:7em;font-size:1.05em;padding:6px}
 button{font-size:1.05em;padding:7px 18px;border:0;border-radius:6px;background:#1b5fae;color:#fff}
 .res{font-size:1.15em;line-height:1.7} .err{color:#b3261e} .ok{color:#1b7a3a}
 table{border-collapse:collapse;width:100%;font-size:.92em} th,td{text-align:right;padding:5px 6px;border-bottom:1px solid #e3e7ec}
 th:first-child,td:first-child{text-align:left} .dot{display:inline-block;width:.7em;height:.7em;border-radius:50%}
</style></head><body>
<h1>Throw of an object</h1>
<p class="sub">Computed by the RV32IMF core (FPU, FreeRTOS) on the iCESugar-Pro FPGA. Flat ground, no air drag, g = 9.81 m/s&sup2;.
 FPGA: <span id="fpga"><span class="dot" style="background:#999"></span> unknown</span></p>
<div class="card">
 <form id="f">
  <label>V (m/s) <input id="v" inputmode="decimal" value="20" required></label>
  <label>A (deg) <input id="a" inputmode="decimal" value="45" required></label>
  <button>Throw</button>
 </form>
</div>
<div class="card res" id="out">Type V and A and press Throw.</div>
<div class="card">
 <b>Last throws</b> (from this page or the FPGA's USB terminal)
 <table><thead><tr><th>from</th><th>V m/s</th><th>A deg</th><th>R m</th><th>T s</th><th>H m</th><th>&micro;s</th></tr></thead>
 <tbody id="hist"></tbody></table>
</div>
<script>
const $=id=>document.getElementById(id);
function row(t){return '<tr><td>'+t.src+'</td><td>'+t.v+'</td><td>'+t.a+'</td><td>'+t.r+'</td><td>'+t.t+'</td><td>'+t.h+'</td><td>'+t.us+'</td></tr>';}
async function refresh(){
 try{const j=await (await fetch('/results')).json();
  $('fpga').innerHTML=j.fpga?'<span class="dot" style="background:#1b7a3a"></span> connected':'<span class="dot" style="background:#b3261e"></span> not heard yet';
  $('hist').innerHTML=j.throws.map(row).join('');}catch(e){}
}
$('f').onsubmit=async e=>{
 e.preventDefault(); $('out').textContent='Computing...';
 try{const j=await (await fetch('/throw?v='+encodeURIComponent($('v').value.trim())+'&a='+encodeURIComponent($('a').value.trim()))).json();
  if(j.ok){const t=j.throw;
   $('out').innerHTML='<span class="ok">V = '+t.v+' m/s, A = '+t.a+'&deg;</span><br>distance R = <b>'+t.r+' m</b><br>time T = <b>'+t.t+' s</b><br>height H = <b>'+t.h+' m</b><br><small>computed in '+t.us+' &micro;s on the FPGA, also shown on its LCD</small>';}
  else $('out').innerHTML='<span class="err">'+j.error+'</span>';
 }catch(e){$('out').innerHTML='<span class="err">no answer from the ESP32</span>';}
 refresh();
};
refresh(); setInterval(refresh,2000);
</script></body></html>)HTML";

static void handleRoot() { server.send_P(200, "text/html", PAGE); }

void setup() {
  Serial.begin(115200);
  Serial2.begin(115200, SERIAL_8N1, FPGA_RX_PIN, FPGA_TX_PIN);
  WiFi.mode(WIFI_AP);
  WiFi.softAP(AP_SSID, AP_PASS);
  server.on("/", handleRoot);
  server.on("/throw", handleThrow);
  server.on("/results", handleResults);
  server.onNotFound([]() { server.send(404, "text/plain", "not found"); });
  server.begin();
  Serial.print("Access point ");
  Serial.print(AP_SSID);
  Serial.print(", page at http://");
  Serial.println(WiFi.softAPIP());
}

void loop() {
  server.handleClient();
  pollFpga();
}
