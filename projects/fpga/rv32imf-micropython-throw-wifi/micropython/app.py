# The throw of an object, in MicroPython, on the RV32IMF core of the iCESugar-Pro, with a WiFi web page.
#
# You type the speed V (m/s) and the angle A (degrees above the horizontal) on the terminal (USB, 115200 baud), or on
# the web page of the ESP32 (WiFi access point, UART1 on P2); the board computes, in IEEE 754 single precision on
# the FPU, for a throw from flat ground without air drag (g = 9.81 m/s^2):
#
#     distance  R = V^2 sin(2A) / g = 2 V^2 sin(A) cos(A) / g
#     time      T = 2 V sin(A) / g
#     height    H = V^2 sin(A)^2 / (2 g)
#
# and shows them on the terminal, on the PMOD-LCD 0.96 inch (P3) and on the web page. This is the FreeRTOS
# throw-wifi application (firmware/main.c of rv32imf-freertos-throw-wifi) in Python, with the same texts, the same
# commands (V A, help, pos, search, turn) and the same lines to and from the ESP32, so the ESP32 programs of that
# project work unchanged:
#
#     ESP32 -> board   20 45                                   a throw from the web page
#     board -> ESP32   HELLO RV32IMF throw                     at start
#                      RES web 20.00 45.00 40.77 2.88 10.19 40  source, V, A, R, T, H, computing time in us
#                      ERR web A must be 0 to 90 degrees       a refused throw (ERR usb ... from the terminal)
#
# The computation is the earlier program's, operation by operation: every Python float operation here is one
# single-precision FPU instruction, rounded to nearest, in the same order as the C code (MicroPython never fuses a
# multiply and an add). The constants are the C program's float values, built exactly with ldexp. Results are printed
# rounded half up to 2 decimals from the exact value of the float, with small integers only (fix2), so every digit
# is the same as the FreeRTOS firmware's.
#
# Started at boot. Ctrl-C gives the REPL: app.run() starts the console again; app.throw(20, 45) gives (R, T, H);
# app.fix2(x) the rounded text.
import board
from math import ldexp, frexp

G = ldexp(10286531, -20)                    # 9.81f
DEG_H = ldexp(11993811, -36)                # (float)(pi / 18000): radians per hundredth of a degree
SIN_C = (ldexp(-11184811, -26), ldexp(8947849, -30), ldexp(-13634817, -36), ldexp(12119837, -42))   # x^3 .. x^9
COS_C = (ldexp(-8388608, -24), ldexp(11184811, -28), ldexp(-11930465, -33), ldexp(13634817, -39),
         ldexp(-9695870, -45))                                                                          # x^2 .. x^10

V_MAX, A_MAX = 999999, 9000                 # in hundredths: V up to 9999.99 m/s, A up to 90.00 degrees
LINE_LEN = 40                               # longest line, as the firmware's buffer (39 characters)
BLACK, WHITE, YELLOW, CYAN, GREEN, ORANGE, NAVY, GREY = 0, 0xFFFF, 0xFFE0, 0x07FF, 0x07E0, 0xFD20, 0x0010, 0x8410
PLACE_NAMES = ("P3 left, CS row A", "P3 left, CS row B", "P3 right, CS row A", "P3 right, CS row B")
DEFAULT_PLACE = 3                           # placement 4: where the module was found on the board
PROMPT = "> "

HELP = ("Commands:\r\n"
        "  V A         a throw: speed V in m/s (0 to 9999.99), angle A in degrees (0 to 90), up to 2 decimals,\r\n"
        "              separated by a space or a comma, e.g. 20 45 or 12.5, 30.25\r\n"
        "  pos <k>     use LCD placement k (1 to 4); pos alone shows the placement in use\r\n"
        "  search      search for the LCD (each placement in turn, 3 s each), if the module was moved\r\n"
        "  turn        turn the LCD picture by 180 degrees\r\n"
        "  help or ?   this list\r\n")

BANNER = ("\r\nMicroPython on RV32IMF (5-stage pipeline, FPU, Chisel) on iCESugar-Pro: the throw of an object\r\n"
          "Flat ground, no air drag, g = 9.81 m/s^2. Type V (m/s) and A (degrees), e.g. 20 45, and Enter.\r\n"
          "Results here and on the LCD (P3, placement 4). help for more. Ctrl-C: the MicroPython prompt.\r\n"
          "WiFi: join the ESP32 access point iCESugar-Throw and open http://192.168.4.1 to throw from a browser.\r\n")

BAD = "type V and A, e.g. 20 45 (up to 4 digits and 2 decimals each)"


# ------------------------------------------------------------------------------------------------ the throw

def _sin(x):
    """sin on [0, pi/4]: Taylor series to x^9, Horner's scheme in x^2"""
    x2 = x * x
    p = SIN_C[3]
    p = p * x2 + SIN_C[2]
    p = p * x2 + SIN_C[1]
    p = p * x2 + SIN_C[0]
    return (p * x2 + 1.0) * x


def _cos(x):
    """cos on [0, pi/4]: Taylor series to x^10"""
    x2 = x * x
    p = COS_C[4]
    p = p * x2 + COS_C[3]
    p = p * x2 + COS_C[2]
    p = p * x2 + COS_C[1]
    p = p * x2 + COS_C[0]
    return p * x2 + 1.0


def throw100(v100, a100):
    """(R, T, H) for V and A in hundredths (a100 <= 9000), in the order of operations of the earlier program"""
    v = float(v100) / 100.0
    if a100 <= 4500:
        x = float(a100) * DEG_H
        s, c = _sin(x), _cos(x)
    else:
        x = float(9000 - a100) * DEG_H                  # sin(A) = cos(90 - A), cos(A) = sin(90 - A): exact reduction
        s, c = _cos(x), _sin(x)
    v2 = v * v
    sc = s * c
    r = v2 * (sc + sc) / G
    vs = v * s
    t = (vs + vs) / G
    h = v2 * (s * s) / (G + G)
    return r, t, h


def throw(v, a):
    """(R, T, H) for V in m/s and A in degrees (rounded to hundredths, as typed)"""
    return throw100(int(v * 100 + 0.5), int(a * 100 + 0.5))


def hund(v100):
    return "%d.%02d" % (v100 // 100, v100 % 100)


def fix2(f):
    """f >= 0 rounded half up to 2 decimals from its exact value f = M * 2^e, with small integers only (MicroPython's
    integers here stop at 2^30): the firmware's prvPutFix2, digit for digit"""
    m, e = frexp(f)
    mm = int(ldexp(m, 24))                              # the 24-bit significand, exact
    e -= 24
    if e >= 0:
        if e > 5:
            return "(too large)"                        # >= 2^30: not reachable with V <= 9999.99
        return "%d.00" % (mm << e)
    k = -e
    if k > 40:
        return "0.00"                                   # f < 2^-16
    whole = mm >> k if k < 32 else 0
    frac = mm & ((1 << k) - 1) if k < 24 else mm        # < 2^24
    if k < 3:
        cents = (frac * 100 + (1 << (k - 1))) >> k
    else:
        # floor(frac * 100 / 2^k + 1/2) = floor((floor(frac * 25 / 2^(k-3)) + 1) / 2), without frac * 100 (> 2^30)
        cents = (((frac * 25) >> (k - 3)) + 1) >> 1
    if cents == 100:
        whole += 1
        cents = 0
    return "%d.%02d" % (whole, cents)


def ms(us):
    return "%d.%03d ms" % (us // 1000, us % 1000)


# ------------------------------------------------------------------------------------------------ the LCD

class Lcd:
    place = DEFAULT_PLACE
    turned = 0
    searching = False
    shown = None                                        # None: the start screen; (v100, a100, r, t, h, us): a result

    def start(self, place):
        self.place = place
        board.lcd_init(place, self.turned)

    def welcome(self):
        board.lcd_fill(0, 0, 160, 16, NAVY)
        board.lcd_text(0, 0, "  Throw: R, T, H", 1, YELLOW, NAVY)
        board.lcd_fill(0, 16, 160, 64, BLACK)
        board.lcd_text(0, 16, "This is placement %d" % (self.place + 1), 1, ORANGE, BLACK)
        board.lcd_text(0, 32, PLACE_NAMES[self.place], 1, GREY, BLACK)
        if self.searching:
            board.lcd_text(0, 48, "Type: pos %d" % (self.place + 1), 1, CYAN, BLACK)
        else:
            board.lcd_text(0, 48, "LCD ready.", 1, CYAN, BLACK)
        board.lcd_text(0, 64, "Type V A, e.g. 20 45", 1, WHITE, BLACK)

    def result(self):
        v100, a100, r, t, h, us = self.shown
        board.lcd_fill(0, 0, 160, 16, NAVY)
        board.lcd_text(0, 0, "V=%s A=%s" % (hund(v100), hund(a100)), 1, YELLOW, NAVY)
        board.lcd_fill(0, 16, 160, 64, BLACK)
        board.lcd_text(0, 16, "R = %s m" % fix2(r), 1, WHITE, BLACK)
        board.lcd_text(0, 32, "T = %s s" % fix2(t), 1, WHITE, BLACK)
        board.lcd_text(0, 48, "H = %s m" % fix2(h), 1, WHITE, BLACK)
        board.lcd_text(0, 64, "computed in " + ms(us), 1, GREEN, BLACK)

    def redraw(self):
        if self.shown is None:
            self.welcome()
        else:
            self.result()


lcd = Lcd()


# ------------------------------------------------------------------------------------------------ the commands

def esp(text):
    """one line to the ESP32 (LF added)"""
    board.esp_send(text + "\n")


def parse(line):
    """V and A in hundredths, or None: each number up to 4 digits before the point and 2 after (as the firmware)"""
    vals = []
    p, n = 0, len(line)
    for k in range(2):
        if k == 1:
            q = p
            while q < n and line[q] in " ,\t":
                q += 1
            if q == p:
                return None                             # A missing: not a throw
            p = q
        v = ni = nf = 0
        while p < n and "0" <= line[p] <= "9":
            if ni < 5:
                v = v * 10 + ord(line[p]) - 48
            ni += 1
            p += 1
        if p < n and line[p] == ".":
            p += 1
            while p < n and "0" <= line[p] <= "9":
                if nf < 2:
                    v = v * 10 + ord(line[p]) - 48
                nf += 1
                p += 1
        if ni + nf == 0 or ni > 4 or nf > 2:
            return None
        for _ in range(nf, 2):
            v *= 10                                     # in hundredths
        vals.append(v)
    return vals if p == n else None


def say(s):
    board.write(s)


def execute(line, web):
    """one command line (from the terminal, or from the web page: web=True)"""
    line = line.lower().strip(" \t")
    if not line:
        return
    if web and not ("0" <= line[0] <= "9"):
        say("(only throws are accepted from the web page)\r\n")
        esp("ERR web only throws: V A")
        return
    if line in ("help", "?"):
        say(HELP)
        return
    if line == "turn":
        lcd.turned ^= 1
        if not lcd.searching:
            board.lcd_turn(lcd.turned)
            lcd.redraw()
        say("LCD picture: turned by 180 degrees\r\n" if lcd.turned else "LCD picture: normal\r\n")
        return
    if line == "search":
        lcd.searching = True
        lcd.shown = None
        say("LCD: searching; type pos <k> with the number the LCD shows\r\n")
        return
    if line[:3] == "pos" and (len(line) == 3 or line[3] == " "):
        a = line[3:].lstrip(" ")
        if not a:
            say("%s%d (%s)\r\n" % ("LCD: searching, now at placement " if lcd.searching else "LCD: placement ",
                                   lcd.place + 1, PLACE_NAMES[lcd.place]))
        elif len(a) == 1 and "1" <= a <= "4":
            lcd.searching = False
            lcd.start(ord(a) - 49)
            lcd.redraw()
            say("LCD: placement %d (%s)\r\n" % (lcd.place + 1, PLACE_NAMES[lcd.place]))
        else:
            say("pos takes a number from 1 to 4\r\n")
        return

    vals = parse(line)
    if vals is None:
        say("%s, or help: '%s'\r\n" % (BAD, line))
        if web:
            esp("ERR web " + BAD)
        board.led(1)
        return
    v100, a100 = vals
    if a100 > A_MAX:
        say("A must be 0 to 90 degrees\r\n")
        esp("ERR %s A must be 0 to 90 degrees" % ("web" if web else "usb"))
        board.led(1)
        return

    board.led(4)                                        # blue while working
    t0 = board.ticks_us()
    r, t, h = throw100(v100, a100)
    us = (board.ticks_us() - t0) & 0x3FFFFFFF
    if not lcd.searching:
        lcd.shown = (v100, a100, r, t, h, us)
    fr, ft, fh = fix2(r), fix2(t), fix2(h)
    say("V = %s m/s, A = %s deg\r\ndistance  R = %s m\r\ntime      T = %s s\r\nheight    H = %s m\r\n(computed in %s)\r\n"
        % (hund(v100), hund(a100), fr, ft, fh, ms(us)))
    esp("RES %s %s %s %s %s %s %d" % ("web" if web else "usb", hund(v100), hund(a100), fr, ft, fh, us))
    if lcd.searching:
        say("(not on the LCD yet: first type pos <k> with the number the LCD shows)\r\n")
    else:
        t0 = board.ticks_us()
        lcd.redraw()
        say("(LCD drawn in %s)\r\n" % ms((board.ticks_us() - t0) & 0x3FFFFFFF))
    board.led(4 if a100 == 4500 else 2)                 # blue: 45 degrees, the longest throw for a given V


# ------------------------------------------------------------------------------------------------ the console

def run():
    """the console: lines typed on the terminal and lines from the ESP32, until Ctrl-C"""
    board.led(4)
    lcd.shown = None
    lcd.searching = False
    lcd.start(DEFAULT_PLACE)
    lcd.redraw()
    board.led(2)
    say(BANNER)
    esp("HELLO RV32IMF throw")
    say(PROMPT)
    line, web = [], []
    last_cr = False
    escape = 0                                          # 1: after ESC, 2: inside ESC [ ... (arrow keys): ignored
    nxt = 0                                             # searching: the next placement to try
    t_next = board.ticks_ms()
    while True:
        # searching: each placement in turn, 3 s each (not while a line is being typed)
        if lcd.searching and not line and ((board.ticks_ms() - t_next) & 0x3FFFFFFF) < 0x20000000:
            board.led(4)
            lcd.shown = None
            lcd.start(nxt)
            lcd.redraw()
            board.led(0)
            nxt = (nxt + 1) % 4
            t_next = (board.ticks_ms() + 3000) & 0x3FFFFFFF
        # a byte from the ESP32: no echo, no editing; LF (or CR) ends the line
        c = board.esp_read()
        if c >= 0:
            if c in (10, 13):
                if web:
                    text = "".join(web)
                    web = []
                    say("[web] %s\r\n" % text)
                    execute(text, True)
                    say(PROMPT)
                    t_next = board.ticks_ms()               # searching: on to the next placement now
            elif 0x20 <= c <= 0x7E and len(web) < LINE_LEN - 1:
                web.append(chr(c))
            continue
        c = board.usb_read()                                # (Ctrl-C raises KeyboardInterrupt)
        if c < 0:
            continue
        cr = c == 13
        after_cr = last_cr
        last_cr = cr
        if escape == 1:
            escape = 2 if c in (0x5B, 0x4F) else 0
        elif escape == 2:
            if 0x40 <= c <= 0x7E:
                escape = 0                                  # the final byte of the sequence
        elif c == 0x1B:
            escape = 1
        elif cr or c == 10:
            if not (c == 10 and after_cr):                  # CR LF counts once
                say("\r\n")
                text = "".join(line)
                line = []
                execute(text, False)
                say(PROMPT)
                t_next = board.ticks_ms()
        elif c in (8, 0x7F):                                # backspace, DEL
            if line:
                line.pop()
                say("\b \b")
        elif c == 0x15:                                     # Ctrl-U: the whole line
            while line:
                line.pop()
                say("\b \b")
        elif 0x20 <= c <= 0x7E:
            if len(line) < LINE_LEN - 1:
                line.append(chr(c))
                say(chr(c))
            else:
                say("\a")                                   # line full: bell
