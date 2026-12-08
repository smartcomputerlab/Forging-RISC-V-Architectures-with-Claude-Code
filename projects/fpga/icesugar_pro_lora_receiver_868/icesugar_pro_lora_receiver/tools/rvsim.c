// Two-board simulator for the iCESugar-Pro MicroPython firmware: an RV32IMF interpreter for each board
// (the real flash image, loaded at 0x80000000 in 32 MiB of SDRAM) and models of the peripherals at 0x10000000:
// LED, UART, the PMOD-LCD (ST7735 command stream), the I2C bit-bang port (SHT40 + MAX44009), the SX1278
// LoRa modem (registers, FIFO, TX/RX, DIO0) and an air link between the two modems.
//
//   rvsim [options] imageA.bin imageB.bin
//     -t ms             simulated time to run (default 30000)
//     -u X:ms:text      UART input to board X (A or B) at time ms; C escapes (\n \r \x03)
//     -i X              SHT40 + MAX44009 on board X's I2C bus (-T t, -H rh, -L lux_hi:lux_lo)
//     -p X:ms:hex       a packet arriving at board X's modem at ms (raw bytes, as from the air)
//     -e X:ms:hex       the same, received with a CRC error
//     -r rssi:snr       packet RSSI (dBm) and SNR (dB) at the receivers (default -71:9.25)
//     -d X:ms           board X's modem unplugged from ms on (MISO reads 0xFF); -D X:ms plugged in again
//     -s X:ms:file.ppm  LCD snapshot of board X at ms
//   UART output goes to stdout, each line prefixed with "A| " or "B| ".
#include <math.h>
#include <fenv.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MEMSZ (32u << 20)
#define HZ 25000000ull                      // the core's clock: mcycle; mtime counts microseconds
#define CYC_PER_MS (HZ / 1000)

typedef struct Ev { uint64_t at; int kind; char *data; int len; char *file; struct Ev *next; } Ev;
enum { EV_UART, EV_PKT, EV_PKTCRC, EV_UNPLUG, EV_SNAP, EV_REPLUG };

typedef struct {
    // I2C devices
    int on;
    double t, rh; int lux_hi, lux_lo;
    int mscl, msda, sscl, ssda;            // master / slave release (1 = released)
    int state, n, byte, rw, master_ack, first;
    int dev;                               // 0 none, 1 SHT40, 2 MAX44009
    uint8_t sht[6]; int shti; int maxptr;
} I2C;

typedef struct {
    uint8_t reg[128], fifo[256];
    int cs, first, addr, wr, reset, unplugged;
    int rxptr, spi_rx;
    uint64_t tx_end; int tx_len; uint8_t tx_buf[256]; int txing;
} SX;

typedef struct Cpu {
    char name;
    uint32_t x[32], f[32], pc, fcsr, mstatus;
    uint8_t *mem;
    uint64_t cyc;
    int halted;
    // uart
    char inbuf[4096]; int inlen, inpos;
    char line[512]; int linelen;
    // lcd
    uint16_t fb[256][256]; int cmd, nargs; uint8_t args[8];
    int xs, xe, ys, ye, cx, cy, ramwr, hi, pix;
    int minx, maxx, miny, maxy;
    int led;
    I2C i2c;
    SX sx;
    Ev *ev;
    struct Cpu *peer;
    uint32_t i2creg;
} Cpu;

static int rssi_dbm = -71; static double snr_db = 9.25;
static const uint8_t SX_DEF[][2] = {{0x01, 0x09}, {0x06, 0x6C}, {0x07, 0x80}, {0x08, 0x00}, {0x09, 0x4F}, {0x0E, 0x80},
    {0x0F, 0x00}, {0x1D, 0x72}, {0x1E, 0x70}, {0x20, 0x00}, {0x21, 0x08}, {0x22, 0x01}, {0x26, 0x00}, {0x39, 0x12},
    {0x40, 0x00}, {0x42, 0x12}};

static void sx_reset(SX *s) {
    memset(s->reg, 0, sizeof s->reg);
    for (unsigned i = 0; i < sizeof SX_DEF / 2; i++) s->reg[SX_DEF[i][0]] = SX_DEF[i][1];
    s->txing = 0; s->rxptr = 0;
}

static void die(Cpu *c, const char *m) {
    fprintf(stderr, "[%c] %s at pc=%08x cyc=%llu\n", c->name, m, c->pc, (unsigned long long)c->cyc);
    c->halted = 1;
}

// ---------------- air ----------------
static double airtime_ms(SX *s, int len) {
    int sf = s->reg[0x1E] >> 4, bwc = s->reg[0x1D] >> 4, cr = (s->reg[0x1D] >> 1) & 7;
    static const double bws[] = {7.8, 10.4, 15.6, 20.8, 31.25, 41.7, 62.5, 125, 250, 500};
    double bw = bws[bwc < 10 ? bwc : 7] * 1000, ts = (1 << sf) / bw * 1000;
    int ih = s->reg[0x1D] & 1, crc = (s->reg[0x1E] >> 2) & 1, de = (s->reg[0x26] >> 3) & 1;
    double pre = ((s->reg[0x20] << 8 | s->reg[0x21]) + 4.25) * ts;
    double num = 8.0 * len - 4 * sf + 28 + 16 * crc - 20 * ih;
    double sym = 8 + fmax(ceil(num / (4.0 * (sf - 2 * de))) * (cr + 4), 0);
    return pre + sym * ts;
}

static int sx_irq_dio0(SX *s) {
    int map = s->reg[0x40] >> 6, f = s->reg[0x12];
    return map == 0 ? !!(f & 0x40) : map == 1 ? !!(f & 0x08) : !!(f & 0x04);
}

static void sx_deliver(Cpu *c, const uint8_t *d, int len, int crcerr, SX *from) {
    SX *s = &c->sx;
    int mode = s->reg[0x01] & 7;
    if (!(s->reg[0x01] & 0x80) || (mode != 5 && mode != 6) || s->reset) {
        printf("   [air -> %c] %d bytes, not received (modem not in LoRa RX, RegOpMode %02x)\n", c->name, len, s->reg[1]);
        return;
    }
    if (from) {
        static const int cmp[] = {0x06, 0x07, 0x08, 0x1D, 0x1E, 0x39};
        for (int i = 0; i < 6; i++)
            if ((from->reg[cmp[i]] & (cmp[i] == 0x1E ? 0xF0 : 0xFF)) != (s->reg[cmp[i]] & (cmp[i] == 0x1E ? 0xF0 : 0xFF))) {
                printf("   [air -> %c] radio settings differ (reg %02x: %02x / %02x): not received\n", c->name, cmp[i],
                       from->reg[cmp[i]], s->reg[cmp[i]]);
                return;
            }
    }
    int start = s->rxptr;
    for (int i = 0; i < len; i++) s->fifo[(start + i) & 255] = d[i];
    s->rxptr = (start + len) & 255;
    s->reg[0x10] = start; s->reg[0x13] = len;
    s->reg[0x1A] = rssi_dbm + (s->reg[0x06] >= 0xC2 ? 157 : 164);     /* RSSI offset: HF port above 779 MHz */ s->reg[0x19] = (uint8_t)(int8_t)lround(snr_db * 4);
    s->reg[0x12] |= 0x50 | (crcerr ? 0x20 : 0);
    if (mode == 6) s->reg[0x01] = (s->reg[0x01] & ~7) | 1;
    printf("   [air -> %c] %d bytes%s\n", c->name, len, crcerr ? " (CRC error)" : "");
}

static void sx_tick(Cpu *c) {
    SX *s = &c->sx;
    if (s->txing && c->cyc >= s->tx_end) {
        s->txing = 0;
        s->reg[0x12] |= 0x08;
        s->reg[0x01] = (s->reg[0x01] & ~7) | 1;
        printf("   [air <- %c] packet sent, %d bytes:", c->name, s->tx_len);
        for (int i = 0; i < s->tx_len; i++) printf(" %02x", s->tx_buf[i]);
        printf("\n");
        if (c->peer) sx_deliver(c->peer, s->tx_buf, s->tx_len, 0, s);
    }
}

static void sx_write(Cpu *c, int a, int v) {
    SX *s = &c->sx;
    if (a == 0x00) { s->fifo[s->reg[0x0D]] = v; s->reg[0x0D]++; return; }
    if (a == 0x12) { s->reg[0x12] &= ~v; return; }
    if (a == 0x42 || a == 0x10 || a == 0x13 || a == 0x19 || a == 0x1A) return;
    if (a == 0x01) {
        int old = s->reg[1];
        if ((old & 7) != 0) v = (v & 0x7F) | (old & 0x80);       // LoRa bit: only in sleep
        s->reg[1] = v;
        int m = v & 7;
        if ((v & 0x80) && m == 3 && (old & 7) != 3) {
            s->tx_len = s->reg[0x22];
            for (int i = 0; i < s->tx_len; i++) s->tx_buf[i] = s->fifo[(s->reg[0x0E] + i) & 255];
            s->tx_end = c->cyc + (uint64_t)(airtime_ms(s, s->tx_len) * CYC_PER_MS);
            s->txing = 1;
        }
        if ((m == 5 || m == 6) && (old & 7) != 5 && (old & 7) != 6) s->rxptr = s->reg[0x0F];
        if (m != 3) s->txing = 0;
        return;
    }
    s->reg[a] = v;
}

static int sx_read(Cpu *c, int a) {
    SX *s = &c->sx;
    if (a == 0x00) { int v = s->fifo[s->reg[0x0D]]; s->reg[0x0D]++; return v; }
    return s->reg[a];
}

static int spi_byte(Cpu *c, int out) {
    SX *s = &c->sx;
    if (s->unplugged) return 0xFF;
    if (s->reset || !s->cs) return 0x00;
    if (s->first) { s->first = 0; s->addr = out & 0x7F; s->wr = out & 0x80; return 0x00; }
    int r = 0;
    if (s->wr) sx_write(c, s->addr, out); else r = sx_read(c, s->addr);
    if (s->addr != 0) s->addr = (s->addr + 1) & 0x7F;
    return r;
}

// ---------------- I2C ----------------
static uint8_t crc8(uint8_t a, uint8_t b) {
    uint8_t c = 0xFF, d[2] = {a, b};
    for (int i = 0; i < 2; i++) { c ^= d[i]; for (int k = 0; k < 8; k++) c = c & 0x80 ? (c << 1) ^ 0x31 : c << 1; }
    return c;
}
enum { I_IDLE, I_ADDR, I_ACKA, I_WDATA, I_ACKW, I_RDATA, I_ACKR };
static int i2c_rdbyte(I2C *b) {
    if (b->dev == 1) return b->shti < 6 ? b->sht[b->shti++] : 0xFF;
    return b->maxptr == 3 ? b->lux_hi : b->maxptr == 4 ? b->lux_lo : 0;
}
static void i2c_wrbyte(I2C *b, int v) {
    if (b->dev == 1) {
        if (v == 0xFD) {
            int tr = (int)lround((b->t + 45) / 175 * 65535), hr = (int)lround((b->rh + 6) / 125 * 65535);
            b->sht[0] = tr >> 8; b->sht[1] = tr; b->sht[2] = crc8(tr >> 8, tr);
            b->sht[3] = hr >> 8; b->sht[4] = hr; b->sht[5] = crc8(hr >> 8, hr); b->shti = 0;
        }
    } else if (b->first) b->maxptr = v;
    b->first = 0;
}
static void i2c_set(Cpu *c, uint32_t v) {
    I2C *b = &c->i2c;
    int oscl = b->mscl & b->sscl, osda = b->msda & b->ssda;
    b->mscl = v & 1; b->msda = (v >> 1) & 1;
    int scl = b->mscl & b->sscl, sda = b->msda & b->ssda;
    if (!b->on) return;
    if (oscl && scl && osda != sda) {                          // START / STOP
        if (!sda) { b->state = I_ADDR; b->n = 0; b->byte = 0; b->ssda = 1; }
        else { b->state = I_IDLE; b->ssda = 1; }
        return;
    }
    if (!oscl && scl) {                                         // rising edge
        if (b->state == I_ADDR || b->state == I_WDATA) { b->byte = (b->byte << 1) | sda; b->n++; }
        else if (b->state == I_ACKR) b->master_ack = !sda;
    } else if (oscl && !scl) {                                  // falling edge
        switch (b->state) {
        case I_ADDR:
            if (b->n == 8) {
                int a = b->byte >> 1; b->rw = b->byte & 1;
                b->dev = a == 0x44 ? 1 : a == 0x4A ? 2 : 0;
                if (b->dev) { b->ssda = 0; b->state = I_ACKA; } else b->state = I_IDLE;
            }
            break;
        case I_ACKA:
            if (b->rw) { b->state = I_RDATA; b->n = 0; b->byte = i2c_rdbyte(b); b->ssda = (b->byte >> 7) & 1; }
            else { b->state = I_WDATA; b->n = 0; b->byte = 0; b->ssda = 1; b->first = 1; }
            break;
        case I_WDATA:
            if (b->n == 8) { i2c_wrbyte(b, b->byte); b->ssda = 0; b->state = I_ACKW; }
            break;
        case I_ACKW: b->ssda = 1; b->state = I_WDATA; b->n = 0; b->byte = 0; break;
        case I_RDATA:
            b->n++;
            if (b->n < 8) b->ssda = (b->byte >> (7 - b->n)) & 1; else { b->ssda = 1; b->state = I_ACKR; }
            break;
        case I_ACKR:
            if (b->master_ack) { b->byte = i2c_rdbyte(b); b->n = 0; b->ssda = (b->byte >> 7) & 1; b->state = I_RDATA; }
            else { b->ssda = 1; b->state = I_IDLE; }
            break;
        }
    }
}

// ---------------- LCD ----------------
static void lcd_byte(Cpu *c, uint32_t v) {
    int dc = (v >> 8) & 1, d = v & 0xFF;
    if (!dc) { c->cmd = d; c->nargs = 0; c->ramwr = d == 0x2C; c->hi = 0; if (c->ramwr) { c->cx = c->xs; c->cy = c->ys; } return; }
    if (c->ramwr) {
        if (!c->hi) { c->pix = d << 8; c->hi = 1; return; }
        c->hi = 0; c->pix |= d;
        if (c->cx < 256 && c->cy < 256) {
            c->fb[c->cy][c->cx] = c->pix;
            if (c->cx < c->minx) c->minx = c->cx; if (c->cx > c->maxx) c->maxx = c->cx;
            if (c->cy < c->miny) c->miny = c->cy; if (c->cy > c->maxy) c->maxy = c->cy;
        }
        if (++c->cx > c->xe) { c->cx = c->xs; if (++c->cy > c->ye) c->cy = c->ys; }
        return;
    }
    if (c->nargs < 8) c->args[c->nargs++] = d;
    if (c->nargs == 4 && c->cmd == 0x2A) { c->xs = c->args[0] << 8 | c->args[1]; c->xe = c->args[2] << 8 | c->args[3]; }
    if (c->nargs == 4 && c->cmd == 0x2B) { c->ys = c->args[0] << 8 | c->args[1]; c->ye = c->args[2] << 8 | c->args[3]; }
}

static void lcd_snap(Cpu *c, const char *file) {
    FILE *f = fopen(file, "wb");
    if (!f || c->maxx < c->minx) { fprintf(stderr, "[%c] no LCD picture for %s\n", c->name, file); if (f) fclose(f); return; }
    int w = c->maxx - c->minx + 1, h = c->maxy - c->miny + 1;
    fprintf(f, "P6\n%d %d\n255\n", w, h);
    for (int y = c->miny; y <= c->maxy; y++)
        for (int x = c->minx; x <= c->maxx; x++) {
            uint16_t p = c->fb[y][x];
            uint8_t rgb[3] = {(uint8_t)((p >> 11) * 255 / 31), (uint8_t)(((p >> 5) & 63) * 255 / 63), (uint8_t)((p & 31) * 255 / 31)};
            fwrite(rgb, 1, 3, f);
        }
    fclose(f);
    printf("   [%c] LCD %dx%d (window x %d..%d, y %d..%d) -> %s\n", c->name, w, h, c->minx, c->maxx, c->miny, c->maxy, file);
}

// ---------------- bus ----------------
static uint32_t io_read(Cpu *c, uint32_t a) {
    if (a == 0x0200BFF8) return (uint32_t)(c->cyc / (HZ / 1000000));
    if (a == 0x0200BFFC) return (uint32_t)((c->cyc / (HZ / 1000000)) >> 32);
    switch (a - 0x10000000) {
    case 0x00: return c->led;
    case 0x08: return 1 | (c->inpos < c->inlen ? 2 : 0);
    case 0x0C: if (c->inpos < c->inlen) return (uint8_t)c->inbuf[c->inpos++]; return 0;
    case 0x18: return 3;
    case 0x1C: { I2C *b = &c->i2c; return (c->i2creg & 3) | ((b->mscl & b->sscl) << 2) | ((b->msda & b->ssda) << 3); }
    case 0x2C: return c->sx.spi_rx;
    case 0x30: return 1 | (sx_irq_dio0(&c->sx) && !c->sx.unplugged ? 2 : 0);
    case 0x10: case 0x14: case 0x34: return 0;
    }
    die(c, "read from an unknown address"); fprintf(stderr, "    addr %08x\n", a);
    return 0;
}

static void uart_out(Cpu *c, int ch) {
    if (ch == '\n' || c->linelen >= 500) {
        c->line[c->linelen] = 0;
        printf("%c| %s\n", c->name, c->line);
        c->linelen = 0;
        if (ch == '\n') return;
    }
    if (ch == '\r') return;
    c->line[c->linelen++] = ch;
}

static void io_write(Cpu *c, uint32_t a, uint32_t v) {
    switch (a - 0x10000000) {
    case 0x00: c->led = v & 7; return;
    case 0x04: uart_out(c, v & 0xFF); return;
    case 0x10: lcd_byte(c, v); return;
    case 0x14: return;
    case 0x1C: c->i2creg = v; i2c_set(c, v); return;
    case 0x2C: c->sx.spi_rx = spi_byte(c, v & 0xFF); return;   // the byte read back, kept for 0x2C reads
    case 0x34: {
        int cs = v & 1, rst = (v >> 1) & 1;
        if (cs && !c->sx.cs) c->sx.first = 1;
        c->sx.cs = cs;
        if (rst && !c->sx.reset) sx_reset(&c->sx);
        c->sx.reset = rst;
        return;
    }
    }
    die(c, "write to an unknown address"); fprintf(stderr, "    addr %08x = %08x\n", a, v);
}

static inline uint8_t *ram(Cpu *c, uint32_t a, int n) {
    if (a >= 0x80000000u && a - 0x80000000u <= MEMSZ - n) return c->mem + (a - 0x80000000u);
    return 0;
}
static uint32_t ld(Cpu *c, uint32_t a, int n, int sgn) {
    uint8_t *p = ram(c, a, n);
    if (p) {
        uint32_t v = n == 1 ? p[0] : n == 2 ? (uint32_t)(p[0] | p[1] << 8) : (uint32_t)(p[0] | p[1] << 8 | p[2] << 16 | (uint32_t)p[3] << 24);
        if (sgn && n == 1) v = (int8_t)v; else if (sgn && n == 2) v = (int16_t)v;
        return v;
    }
    if (n != 4) { die(c, "byte/half load from I/O"); return 0; }
    return io_read(c, a);
}
static void st(Cpu *c, uint32_t a, uint32_t v, int n) {
    uint8_t *p = ram(c, a, n);
    if (p) { p[0] = v; if (n > 1) p[1] = v >> 8; if (n > 2) { p[2] = v >> 16; p[3] = v >> 24; } return; }
    if (n != 4) { die(c, "byte/half store to I/O"); return; }
    io_write(c, a, v);
}

// ---------------- float helpers ----------------
static inline float F(uint32_t b) { float f; memcpy(&f, &b, 4); return f; }
static inline uint32_t B(float f) { uint32_t b; memcpy(&b, &f, 4); return b; }
static inline uint32_t canon(float f) { return isnan(f) ? 0x7FC00000u : B(f); }
static int setrm(Cpu *c, int rm) {
    if (rm == 7) rm = (c->fcsr >> 5) & 7;
    static const int m[] = {FE_TONEAREST, FE_TOWARDZERO, FE_DOWNWARD, FE_UPWARD, FE_TONEAREST};
    fesetround(m[rm > 4 ? 0 : rm]);
    return rm;
}
static uint32_t fclass(uint32_t b) {
    float f = F(b); int s = b >> 31;
    if (isinf(f)) return s ? 1 : 1 << 7;
    if (isnan(f)) return (b & 0x00400000) ? 1 << 9 : 1 << 8;
    if (f == 0) return s ? 1 << 3 : 1 << 4;
    if (fpclassify(f) == FP_SUBNORMAL) return s ? 1 << 2 : 1 << 5;
    return s ? 1 << 1 : 1 << 6;
}

// ---------------- the core ----------------
static void step(Cpu *c) {
    uint32_t pc = c->pc, *x = c->x;
    uint8_t *p = ram(c, pc, 4);
    if (!p) { die(c, "fetch outside RAM"); return; }
    uint32_t in = p[0] | p[1] << 8 | p[2] << 16 | (uint32_t)p[3] << 24;
    uint32_t op = in & 0x7F, rd = (in >> 7) & 31, f3 = (in >> 12) & 7, rs1 = (in >> 15) & 31, rs2 = (in >> 20) & 31, f7 = in >> 25;
    int32_t ii = (int32_t)in >> 20;
    int32_t si = ((int32_t)in >> 25 << 5) | rd;
    int32_t bi = (((int32_t)in >> 31) << 12) | ((in >> 7 & 1) << 11) | ((in >> 25 & 0x3F) << 5) | ((in >> 8 & 0xF) << 1);
    int32_t ji = (((int32_t)in >> 31) << 20) | (in & 0xFF000) | ((in >> 20 & 1) << 11) | ((in >> 21 & 0x3FF) << 1);
    uint32_t a = x[rs1], b = x[rs2], r = 0, npc = pc + 4;
    int wr = 1;
    switch (op) {
    case 0x37: r = in & 0xFFFFF000; break;
    case 0x17: r = pc + (in & 0xFFFFF000); break;
    case 0x6F: r = pc + 4; npc = pc + ji; break;
    case 0x67: r = pc + 4; npc = (a + ii) & ~1u; break;
    case 0x63: {
        int t = 0;
        switch (f3) { case 0: t = a == b; break; case 1: t = a != b; break; case 4: t = (int32_t)a < (int32_t)b; break;
        case 5: t = (int32_t)a >= (int32_t)b; break; case 6: t = a < b; break; case 7: t = a >= b; break; default: die(c, "bad branch"); }
        if (t) npc = pc + bi; wr = 0; break;
    }
    case 0x03: {
        uint32_t ad = a + ii;
        switch (f3) { case 0: r = ld(c, ad, 1, 1); break; case 1: r = ld(c, ad, 2, 1); break; case 2: r = ld(c, ad, 4, 0); break;
        case 4: r = ld(c, ad, 1, 0); break; case 5: r = ld(c, ad, 2, 0); break; default: die(c, "bad load"); }
        break;
    }
    case 0x23: { uint32_t ad = a + si; st(c, ad, b, f3 == 0 ? 1 : f3 == 1 ? 2 : 4); wr = 0; break; }
    case 0x13: {
        int sh = rs2;
        switch (f3) { case 0: r = a + ii; break; case 2: r = (int32_t)a < ii; break; case 3: r = a < (uint32_t)ii; break;
        case 4: r = a ^ ii; break; case 6: r = a | ii; break; case 7: r = a & ii; break; case 1: r = a << sh; break;
        case 5: r = (in >> 30 & 1) ? (uint32_t)((int32_t)a >> sh) : a >> sh; break; }
        break;
    }
    case 0x33:
        if (f7 == 1) {
            switch (f3) {
            case 0: r = a * b; break;
            case 1: r = (uint32_t)(((int64_t)(int32_t)a * (int64_t)(int32_t)b) >> 32); break;
            case 2: r = (uint32_t)(((int64_t)(int32_t)a * (int64_t)(uint64_t)b) >> 32); break;
            case 3: r = (uint32_t)(((uint64_t)a * (uint64_t)b) >> 32); break;
            case 4: r = b == 0 ? 0xFFFFFFFF : (a == 0x80000000 && b == 0xFFFFFFFF) ? a : (uint32_t)((int32_t)a / (int32_t)b); break;
            case 5: r = b == 0 ? 0xFFFFFFFF : a / b; break;
            case 6: r = b == 0 ? a : (a == 0x80000000 && b == 0xFFFFFFFF) ? 0 : (uint32_t)((int32_t)a % (int32_t)b); break;
            case 7: r = b == 0 ? a : a % b; break;
            }
        } else {
            switch (f3) { case 0: r = f7 ? a - b : a + b; break; case 1: r = a << (b & 31); break; case 2: r = (int32_t)a < (int32_t)b; break;
            case 3: r = a < b; break; case 4: r = a ^ b; break; case 5: r = f7 ? (uint32_t)((int32_t)a >> (b & 31)) : a >> (b & 31); break;
            case 6: r = a | b; break; case 7: r = a & b; break; }
        }
        break;
    case 0x0F: wr = 0; break;
    case 0x73: {
        if (f3 == 0) {
            if (in == 0x10500073) { wr = 0; break; }       // wfi
            die(c, in == 0x00100073 ? "ebreak" : "ecall/mret"); return;
        }
        uint32_t csr = in >> 20, old = 0, src = (f3 & 4) ? rs1 : a;
        switch (csr) {
        case 0x001: old = c->fcsr & 0x1F; break; case 0x002: old = (c->fcsr >> 5) & 7; break; case 0x003: old = c->fcsr; break;
        case 0x300: old = c->mstatus; break;
        case 0xB00: case 0xC00: old = (uint32_t)c->cyc; break; case 0xB80: case 0xC80: old = (uint32_t)(c->cyc >> 32); break;
        case 0xB02: case 0xC02: old = (uint32_t)c->cyc; break;
        default: fprintf(stderr, "[%c] csr %03x at %08x\n", c->name, csr, pc);
        }
        uint32_t nv = old; int w = 1;
        switch (f3 & 3) { case 1: nv = src; break; case 2: nv = old | src; w = rs1 != 0; break; case 3: nv = old & ~src; w = rs1 != 0; break; }
        if (w) switch (csr) {
            case 0x001: c->fcsr = (c->fcsr & ~0x1F) | (nv & 0x1F); break; case 0x002: c->fcsr = (c->fcsr & 0x1F) | ((nv & 7) << 5); break;
            case 0x003: c->fcsr = nv & 0xFF; break; case 0x300: c->mstatus = nv; break;
        }
        r = old; break;
    }
    case 0x07: c->f[rd] = ld(c, a + ii, 4, 0); wr = 0; break;
    case 0x27: st(c, a + si, c->f[rs2], 4); wr = 0; break;
    case 0x43: case 0x47: case 0x4B: case 0x4F: {
        float fa = F(c->f[rs1]), fb = F(c->f[rs2]), fc = F(c->f[(in >> 27) & 31]); setrm(c, f3);
        float v = op == 0x43 ? fmaf(fa, fb, fc) : op == 0x47 ? fmaf(fa, fb, -fc) : op == 0x4B ? fmaf(-fa, fb, fc) : fmaf(-fa, fb, -fc);
        fesetround(FE_TONEAREST); c->f[rd] = canon(v); wr = 0; break;
    }
    case 0x53: {
        uint32_t ua = c->f[rs1], ub = c->f[rs2]; float fa = F(ua), fb = F(ub); wr = 0;
        switch (f7) {
        case 0x00: setrm(c, f3); c->f[rd] = canon(fa + fb); break;
        case 0x04: setrm(c, f3); c->f[rd] = canon(fa - fb); break;
        case 0x08: setrm(c, f3); c->f[rd] = canon(fa * fb); break;
        case 0x0C: setrm(c, f3); c->f[rd] = canon(fa / fb); break;
        case 0x2C: setrm(c, f3); c->f[rd] = canon(sqrtf(fa)); break;
        case 0x10: c->f[rd] = f3 == 0 ? (ua & 0x7FFFFFFF) | (ub & 0x80000000) : f3 == 1 ? (ua & 0x7FFFFFFF) | (~ub & 0x80000000)
                                                                       : ua ^ (ub & 0x80000000); break;
        case 0x14:
            if (isnan(fa) && isnan(fb)) c->f[rd] = 0x7FC00000;
            else if (isnan(fa)) c->f[rd] = ub; else if (isnan(fb)) c->f[rd] = ua;
            else if (fa == fb) c->f[rd] = f3 == 0 ? (ua | ub) : (ua & ub);
            else c->f[rd] = f3 == 0 ? (fa < fb ? ua : ub) : (fa > fb ? ua : ub);
            break;
        case 0x60: {
            int rm = setrm(c, f3); (void)rm;
            if (rs2 == 0) { r = isnan(fa) || fa >= 2147483648.0f ? 0x7FFFFFFF : fa <= -2147483649.0f ? 0x80000000 : (uint32_t)(int32_t)lrintf(fa); }
            else { r = isnan(fa) || fa >= 4294967296.0f ? 0xFFFFFFFF : fa <= -1.0f ? 0 : (uint32_t)llrintf(fa); }
            fesetround(FE_TONEAREST); wr = 1; break;
        }
        case 0x68: setrm(c, f3); c->f[rd] = B(rs2 == 0 ? (float)(int32_t)a : (float)a); fesetround(FE_TONEAREST); break;
        case 0x70: r = f3 == 0 ? ua : fclass(ua); wr = 1; break;
        case 0x78: c->f[rd] = a; break;
        case 0x50: r = f3 == 2 ? fa == fb : f3 == 1 ? fa < fb : fa <= fb; wr = 1; break;
        default: die(c, "unknown float op");
        }
        break;
    }
    default: die(c, "illegal instruction"); fprintf(stderr, "    %08x\n", in); return;
    }
    if (wr && rd) x[rd] = r;
    c->pc = npc;
    c->cyc++;
}

static Ev *ev_add(Cpu *c, uint64_t ms, int kind) {
    Ev *e = calloc(1, sizeof *e); e->at = ms * CYC_PER_MS; e->kind = kind;
    Ev **pp = &c->ev; while (*pp && (*pp)->at <= e->at) pp = &(*pp)->next;
    e->next = *pp; *pp = e; return e;
}
static int unesc(const char *s, char *o) {
    int n = 0;
    for (; *s; s++) {
        if (*s != '\\') { o[n++] = *s; continue; }
        s++;
        if (*s == 'n') o[n++] = '\n'; else if (*s == 'r') o[n++] = '\r'; else if (*s == 't') o[n++] = '\t';
        else if (*s == 'x') { char h[3] = {s[1], s[2], 0}; o[n++] = (char)strtol(h, 0, 16); s += 2; }
        else o[n++] = *s;
    }
    return n;
}

static void events(Cpu *c) {
    while (c->ev && c->ev->at <= c->cyc) {
        Ev *e = c->ev; c->ev = e->next;
        if (e->kind == EV_UART) {
            if (c->inpos == c->inlen) c->inpos = c->inlen = 0;
            memcpy(c->inbuf + c->inlen, e->data, e->len); c->inlen += e->len;
        } else if (e->kind == EV_PKT || e->kind == EV_PKTCRC) {
            printf("   [test -> %c] injected packet:", c->name);
            for (int i = 0; i < e->len; i++) printf(" %02x", (uint8_t)e->data[i]);
            printf("\n");
            sx_deliver(c, (uint8_t *)e->data, e->len, e->kind == EV_PKTCRC, 0);
        } else if (e->kind == EV_UNPLUG) { c->sx.unplugged = 1; printf("   [test] %c: SX1278 unplugged\n", c->name); }
        else if (e->kind == EV_SNAP) lcd_snap(c, e->file);
        else if (e->kind == EV_REPLUG) { c->sx.unplugged = 0; sx_reset(&c->sx); printf("   [test] %c: SX1278 plugged in again (power-on reset)\n", c->name); }
    }
}

static int load(Cpu *c, const char *fn) {
    FILE *f = fopen(fn, "rb"); if (!f) { perror(fn); return 0; }
    static uint8_t buf[16 << 20]; size_t n = fread(buf, 1, sizeof buf, f); fclose(f);
    if (n < 0x100010 || memcmp(buf + 0x100000, "MPY1", 4)) { fprintf(stderr, "%s: no MPY1 header\n", fn); return 0; }
    uint32_t len, sum, la; memcpy(&len, buf + 0x100004, 4); memcpy(&sum, buf + 0x100008, 4); memcpy(&la, buf + 0x10000C, 4);
    uint32_t h = 0;
    for (uint32_t i = 0; i < len; i += 4) { uint32_t w; memcpy(&w, buf + 0x100010 + i, 4); h = (h << 1 | h >> 31) ^ w; }
    printf("   [%c] %s: image %u bytes, checksum %08x (%s), load %08x\n", c->name, fn, len, sum, h == sum ? "ok" : "BAD", la);
    if (h != sum) return 0;
    memcpy(c->mem, buf + 0x100010, len);
    c->pc = la;
    return 1;
}

int main(int argc, char **argv) {
    static Cpu cpu[2];
    uint64_t tend = 30000;
    const char *img[2] = {0, 0}; int ni = 0;
    for (int k = 0; k < 2; k++) {
        Cpu *c = &cpu[k]; c->name = 'A' + k; c->mem = calloc(1, MEMSZ); c->peer = &cpu[1 - k];
        sx_reset(&c->sx); c->i2c.mscl = c->i2c.msda = c->i2c.sscl = c->i2c.ssda = 1;
        c->i2c.t = 23.45; c->i2c.rh = 56.7; c->i2c.lux_hi = 0x66; c->i2c.lux_lo = 0x0C;
        c->minx = c->miny = 9999; c->maxx = c->maxy = -1;
    }
    for (int i = 1; i < argc; i++) {
        char *s = argv[i];
        if (s[0] != '-') { if (ni < 2) img[ni++] = s; continue; }
        char *v = argv[++i];
        if (s[1] == 't') { tend = strtoull(v, 0, 10); continue; }
        if (s[1] == 'r') { rssi_dbm = atoi(v); snr_db = atof(strchr(v, ':') + 1); continue; }
        if (s[1] == 'T' || s[1] == 'H' || s[1] == 'L') {
            for (int k = 0; k < 2; k++) {
                if (s[1] == 'T') cpu[k].i2c.t = atof(v); else if (s[1] == 'H') cpu[k].i2c.rh = atof(v);
                else { cpu[k].i2c.lux_hi = strtol(v, 0, 16); cpu[k].i2c.lux_lo = strtol(strchr(v, ':') + 1, 0, 16); }
            }
            continue;
        }
        Cpu *c = &cpu[v[0] == 'B'];
        if (s[1] == 'i') { c->i2c.on = 1; continue; }
        char *p1 = strchr(v, ':'); uint64_t ms = strtoull(p1 + 1, 0, 10); char *p2 = strchr(p1 + 1, ':');
        if (s[1] == 'u') { Ev *e = ev_add(c, ms, EV_UART); e->data = malloc(strlen(p2)); e->len = unesc(p2 + 1, e->data); }
        else if (s[1] == 'p' || s[1] == 'e') {
            Ev *e = ev_add(c, ms, s[1] == 'p' ? EV_PKT : EV_PKTCRC); int L = strlen(p2 + 1) / 2; e->data = malloc(L + 1); e->len = L;
            for (int j = 0; j < L; j++) { char h[3] = {p2[1 + 2 * j], p2[2 + 2 * j], 0}; e->data[j] = (char)strtol(h, 0, 16); }
        } else if (s[1] == 'd') ev_add(c, ms, EV_UNPLUG);
        else if (s[1] == 'D') ev_add(c, ms, EV_REPLUG);
        else if (s[1] == 's') { Ev *e = ev_add(c, ms, EV_SNAP); e->file = p2 + 1; }
    }
    int active = 0;
    for (int k = 0; k < ni; k++) active |= load(&cpu[k], img[k]) << k;
    if (!active) return 1;
    for (int k = 0; k < 2; k++) if (!(active >> k & 1)) cpu[k].halted = 1;
    uint64_t end = tend * CYC_PER_MS, q = 2500;
    for (uint64_t t = 0; t < end; t += q) {
        for (int k = 0; k < 2; k++) {
            Cpu *c = &cpu[k];
            if (c->halted) continue;
            events(c);
            while (c->cyc < t + q && !c->halted) step(c);
            sx_tick(c);
        }
        if ((active & 1 ? cpu[0].halted : 1) && (active & 2 ? cpu[1].halted : 1)) break;
    }
    for (int k = 0; k < 2; k++) if (active >> k & 1) {
        Cpu *c = &cpu[k];
        if (c->linelen) { c->line[c->linelen] = 0; printf("%c| %s\n", c->name, c->line); }
        events(c);
        printf("   [%c] end: %.1f s simulated, LED %d\n", c->name, c->cyc / (double)HZ, c->led);
    }
    fflush(stdout);
    return 0;
}
