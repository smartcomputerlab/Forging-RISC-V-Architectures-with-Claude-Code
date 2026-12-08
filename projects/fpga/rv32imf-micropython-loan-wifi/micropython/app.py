# A loan's monthly repayment, in MicroPython, on the RV32IMF core of the iCESugar-Pro, with a WiFi web page.
#
# You type the amount A borrowed, the yearly interest rate I (%) and the duration N (years) on the terminal (USB,
# 115200 baud), or on the web page of the ESP32 (WiFi access point, UART1 on P2); the board computes, in IEEE 754
# single precision on the FPU:
#
#     monthly rate     r = I / 12 / 100,  number of payments n = 12 N
#     monthly payment  M = A r / (1 - (1 + r)^-n)          (M = A / n when I = 0)
#     total paid       T = M n
#     total interest   C = T - A
#
# and shows them on the terminal, on the PMOD-LCD 0.96 inch (P3) and on the web page. The application is the
# MicroPython throw project's with another computation: the same console (commands A I N, help, pos, search, turn),
# the same LCD handling, the same kind of lines to and from the ESP32:
#
#     ESP32 -> board   200000 3.5 20                                              a loan from the web page
#     board -> ESP32   HELLO RV32IMF loan                                         at start
#                      RES web 200000.00 3.50 20 1159.92 278380.66 78380.66 3451  source, A, I, N, M, T, C, us
#                      ERR web N must be 1 to 50 years                            a refused line
#
# Single precision needs care here: (1 + r)^n computed directly loses most of r in 1 + r (r is about 0.003), and
# n multiplications multiply that error: about 1e-3 relative, wrong cents. So u = (1 + r)^n - 1 is computed by binary
# powering in "minus one" form, where the small quantities keep their precision: squaring (1 + b)^2 - 1 = b (2 + b),
# multiplying (1 + u)(1 + b) - 1 = u + b + u b; then M = A r (1 + u) / u. Worst relative error found over 4,000
# random loans: 3.4e-7 (about 3 ulp). Every operation is one FPU instruction, in a fixed order, so an independent
# model (tools/loan_check.py) reproduces every bit. Results are printed rounded half up to 2 decimals from the exact
# value of the float, with small integers only (fix2).
#
# Started at boot. Ctrl-C gives the REPL: app.run() starts the console again; app.loan(200000, 3.5, 20) gives
# (M, T, C); app.fix2(x) the rounded text.
import board
from math import ldexp, frexp

A_DIGITS, I_DIGITS, N_DIGITS = 7, 2, 2          # digits before the point: A up to 9999999.99, I up to 99.99 %
N_MIN, N_MAX = 1, 50                            # years
LINE_LEN = 40                                   # longest line, as in the throw project (39 characters)
BLACK, WHITE, YELLOW, CYAN, GREEN, ORANGE, NAVY, GREY = 0, 0xFFFF, 0xFFE0, 0x07FF, 0x07E0, 0xFD20, 0x0010, 0x8410
PLACE_NAMES = ("P3 left, CS row A", "P3 left, CS row B", "P3 right, CS row A", "P3 right, CS row B")
DEFAULT_PLACE = 3                               # placement 4: where the module was found on the board
PROMPT = "> "

HELP = ("Commands:\r\n"
        "  A I N       a loan: amount A (up to 9999999.99), yearly interest rate I in % (0 to 99.99),\r\n"
        "              duration N in years (1 to 50), separated by spaces or commas, e.g. 200000 3.5 20\r\n"
        "  pos <k>     use LCD placement k (1 to 4); pos alone shows the placement in use\r\n"
        "  search      search for the LCD (each placement in turn, 3 s each), if the module was moved\r\n"
        "  turn        turn the LCD picture by 180 degrees\r\n"
        "  help or ?   this list\r\n")

BANNER = ("\r\nMicroPython on RV32IMF (5-stage pipeline, FPU, Chisel) on iCESugar-Pro: the monthly repayment of a loan\r\n"
          "Type the amount A, the yearly interest rate I (%) and the years N, e.g. 200000 3.5 20, and Enter.\r\n"
          "Results here and on the LCD (P3, placement 4). help for more. Ctrl-C: the MicroPython prompt.\r\n"
          "WiFi: join the ESP32 access point iCESugar-Loan and open http://192.168.4.1 to compute from a browser.\r\n")

BAD = "type A I N, e.g. 200000 3.5 20 (A up to 7 digits and 2 decimals, I in % up to 99.99, N whole years)"


# ------------------------------------------------------------------------------------------------ the loan

def loan100(a100, i100, years):
    """(M, T, C) for A and I in hundredths and N in years: single precision, in this order of operations"""
    a = float(a100) / 100.0
    n = 12 * years
    if i100 == 0:
        m = a / float(n)
    else:
        r = float(i100) / 120000.0                      # I / 100 / 12
        u = 0.0                                         # (1 + r)^0 - 1
        b = r                                           # (1 + r)^1 - 1
        k = n
        while k:
            if k & 1:
                u = u + b + u * b                       # (1 + u)(1 + b) - 1
            k >>= 1
            if k:
                b = b * (2.0 + b)                       # (1 + b)^2 - 1
        m = a * r * (1.0 + u) / u                       # A r / (1 - (1 + r)^-n) = A r (1 + u) / u
    t = m * float(n)
    c = t - a
    return m, t, c


def loan(a, i, years):
    """(M, T, C) for A and I as numbers (rounded to hundredths, as typed) and N in whole years"""
    return loan100(int(a * 100 + 0.5), int(i * 100 + 0.5), int(years))


def hund(v100):
    return "%d.%02d" % (v100 // 100, v100 % 100)


def fix2(f):
    """f >= 0 rounded half up to 2 decimals from its exact value f = M * 2^e, with small integers only (MicroPython's
    integers here stop at 2^30): the FreeRTOS firmware's prvPutFix2, digit for digit"""
    m, e = frexp(f)
    mm = int(ldexp(m, 24))                              # the 24-bit significand, exact
    e -= 24
    if e >= 0:
        if e > 5:
            return "(too large)"                        # >= 2^30: not reachable within the input limits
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
    shown = None                                        # None: the start screen; (a100, i100, years, m, t, c): a result

    def start(self, place):
        self.place = place
        board.lcd_init(place, self.turned)

    def welcome(self):
        board.lcd_fill(0, 0, 160, 16, NAVY)
        board.lcd_text(0, 0, "  Loan: M, T, C", 1, YELLOW, NAVY)
        board.lcd_fill(0, 16, 160, 64, BLACK)
        board.lcd_text(0, 16, "This is placement %d" % (self.place + 1), 1, ORANGE, BLACK)
        board.lcd_text(0, 32, PLACE_NAMES[self.place], 1, GREY, BLACK)
        if self.searching:
            board.lcd_text(0, 48, "Type: pos %d" % (self.place + 1), 1, CYAN, BLACK)
        else:
            board.lcd_text(0, 48, "LCD ready.", 1, CYAN, BLACK)
        board.lcd_text(0, 64, "e.g. 200000 3.5 20", 1, WHITE, BLACK)

    def result(self):
        a100, i100, years, m, t, c = self.shown
        board.lcd_fill(0, 0, 160, 16, NAVY)
        board.lcd_text(0, 0, "A=%s N=%dy" % (hund(a100), years), 1, YELLOW, NAVY)
        board.lcd_fill(0, 16, 160, 64, BLACK)
        board.lcd_text(0, 16, "I = %s %%/year" % hund(i100), 1, CYAN, BLACK)
        board.lcd_text(0, 32, "M = %s/month" % fix2(m), 1, WHITE, BLACK)
        board.lcd_text(0, 48, "Total = %s" % fix2(t), 1, WHITE, BLACK)
        board.lcd_text(0, 64, "Int. = %s" % fix2(c), 1, GREEN, BLACK)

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
    """[a100, i100, years], or None: A up to 7 digits and 2 decimals, I up to 2 digits and 2 decimals, N whole (up
    to 2 digits), separated by spaces, commas or tabs"""
    vals = []
    p, n = 0, len(line)
    for k, (max_int, max_frac) in enumerate(((A_DIGITS, 2), (I_DIGITS, 2), (N_DIGITS, 0))):
        if k > 0:
            q = p
            while q < n and line[q] in " ,\t":
                q += 1
            if q == p:
                return None                             # a number missing: not a loan
            p = q
        v = ni = nf = 0
        while p < n and "0" <= line[p] <= "9":
            if ni < max_int:                            # (more digits: refused below; never past 2^30)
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
        if ni + nf == 0 or ni > max_int or nf > max_frac:
            return None
        if max_frac:
            for _ in range(nf, 2):
                v *= 10                                 # in hundredths
        vals.append(v)
    return vals if p == n else None


def say(s):
    board.write(s)


def execute(line, web):
    """one command line (from the terminal, or from the web page: web=True)"""
    line = line.lower().strip(" \t")
    if not line:
        return
    src = "web" if web else "usb"
    if web and not ("0" <= line[0] <= "9"):
        say("(only loans are accepted from the web page)\r\n")
        esp("ERR web only loans: A I N")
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
    a100, i100, years = vals
    if not N_MIN <= years <= N_MAX:
        say("N must be 1 to 50 years\r\n")
        esp("ERR %s N must be 1 to 50 years" % src)
        board.led(1)
        return

    board.led(4)                                        # blue while working
    t0 = board.ticks_us()
    m, t, c = loan100(a100, i100, years)
    us = (board.ticks_us() - t0) & 0x3FFFFFFF
    if not lcd.searching:
        lcd.shown = (a100, i100, years, m, t, c)
    fm, ft, fc = fix2(m), fix2(t), fix2(c)
    say("A = %s, I = %s %% per year, N = %d years (%d months)\r\n"
        "monthly payment  M = %s\r\ntotal paid       T = %s\r\ntotal interest   C = %s\r\n(computed in %s)\r\n"
        % (hund(a100), hund(i100), years, 12 * years, fm, ft, fc, ms(us)))
    esp("RES %s %s %s %d %s %s %s %d" % (src, hund(a100), hund(i100), years, fm, ft, fc, us))
    if lcd.searching:
        say("(not on the LCD yet: first type pos <k> with the number the LCD shows)\r\n")
    else:
        t0 = board.ticks_us()
        lcd.redraw()
        say("(LCD drawn in %s)\r\n" % ms((board.ticks_us() - t0) & 0x3FFFFFFF))
    board.led(2)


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
    esp("HELLO RV32IMF loan")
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
