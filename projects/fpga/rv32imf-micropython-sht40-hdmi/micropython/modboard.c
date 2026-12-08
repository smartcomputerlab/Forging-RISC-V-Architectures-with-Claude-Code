// The "board" module: the iCESugar-Pro hardware for MicroPython (LED, time, I2C, the PMOD-LCD 0.96 inch, the HDMI
// screen (720p), the USB terminal byte by byte, UART1 to and from the ESP32-C3).
// The drivers are those of the FreeRTOS projects (same registers, same timing), with busy waits on mtime.
#include <stdint.h>
#include <string.h>
#include "py/runtime.h"
#include "py/objstr.h"
#include "py/mperrno.h"
#include "mphalport.h"
#include "font8x16.h"

#define IO(o)        (*(volatile uint32_t *)(0x10000000UL + (o)))
#define LED          IO(0x00)
#define UART_STATUS  IO(0x08)
#define UART_RX      IO(0x0c)
#define LCD_TX       IO(0x10)              // bit 8: DC (1 = data), bits 7:0: the byte
#define LCD_CTRL     IO(0x14)              // bit 0: CS, bit 1: RESET, bits 3:2: placement
#define LCD_STATUS   IO(0x18)              // bit 0: can take a byte, bit 1: idle
#define I2C          IO(0x1c)              // write: bit 0 SCL, bit 1 SDA (1 = released); read bits 3:2: the pins
#define UART_TX      IO(0x04)
#define UART1_TX     IO(0x2c)              // to the ESP32 (P2 column 1, row A), 115200 baud
#define UART1_STATUS IO(0x30)              // bit 0: transmitter ready, bit 1: a byte is waiting, bit 2: one was lost
#define UART1_RX     IO(0x34)              // the oldest byte of the 256-byte receive FIFO (P2 column 2, row A)

static inline uint32_t cycles(void) { uint32_t c; __asm volatile ("csrr %0, mcycle" : "=r" (c)); return c; }

// ---------------------------------------------------------------------------------------------------- time

// Bytes typed while sleep_ms looked for Ctrl-C: kept here, read first by usb_read and by the REPL
// (mp_hal_stdin_rx_chr), so that nothing typed during a wait (e.g. the LCD's start) is lost.
static uint8_t kept[256];
static uint32_t kept_head, kept_tail;
int board_kept_pop(void) {
    if (kept_head == kept_tail) return -1;
    return kept[kept_tail++ % sizeof(kept)];
}

// Waits n ms; Ctrl-C on the terminal raises KeyboardInterrupt.
static void sleep_ms(uint32_t n) {
    uint32_t t0 = MP_HAL_MTIME;
    while (MP_HAL_MTIME - t0 < n * 1000u) {
        if (UART_STATUS & 2) {
            uint32_t c = UART_RX & 0xff;
            if (c == 3) {
                kept_head = kept_tail;
                mp_raise_type(&mp_type_KeyboardInterrupt);
            }
            if (kept_head - kept_tail < sizeof(kept)) kept[kept_head++ % sizeof(kept)] = (uint8_t)c;
        }
    }
}

static mp_obj_t board_sleep_ms(mp_obj_t ms) { sleep_ms(mp_obj_get_int(ms)); return mp_const_none; }
static MP_DEFINE_CONST_FUN_OBJ_1(board_sleep_ms_obj, board_sleep_ms);

static mp_obj_t board_ticks_ms(void) { return MP_OBJ_NEW_SMALL_INT((MP_HAL_MTIME / 1000) & 0x3fffffff); }
static MP_DEFINE_CONST_FUN_OBJ_0(board_ticks_ms_obj, board_ticks_ms);

static mp_obj_t board_ticks_us(void) { return MP_OBJ_NEW_SMALL_INT(MP_HAL_MTIME & 0x3fffffff); }
static MP_DEFINE_CONST_FUN_OBJ_0(board_ticks_us_obj, board_ticks_us);

static mp_obj_t board_led(mp_obj_t v) { LED = mp_obj_get_int(v) & 7; return mp_const_none; }
static MP_DEFINE_CONST_FUN_OBJ_1(board_led_obj, board_led);

// ----------------------------------------------------------------------------------- I2C, bit by bit (23 kHz)

// The bus timing, in clock cycles (25 MHz): board.i2c_speed(khz) changes it (default: 20 us half periods, about
// 23 kHz with the program's own time; a 2 us hold after SCL falls before SDA changes)
static uint32_t i2c_half = 500u;
static uint32_t i2c_hold = 50u;
#define I2C_HALF i2c_half
#define I2C_HOLD i2c_hold
static uint32_t i2c_out = 3;
static void i2c_wait(uint32_t n) { uint32_t t0 = cycles(); while (cycles() - t0 < n) { } }
static void sda(int high) { i2c_out = high ? (i2c_out | 2) : (i2c_out & ~2u); I2C = i2c_out; }
static void scl_low(void) { i2c_out &= ~1u; I2C = i2c_out; i2c_wait(I2C_HOLD); }
static int scl_high(void) {
    i2c_out |= 1; I2C = i2c_out;
    uint32_t t0 = cycles();
    while ((I2C & 4) == 0) { if (cycles() - t0 > 25000u) return 0; }   // clock stretching: up to 1 ms
    return 1;
}
static int i2c_start(void) {
    sda(1); if (!scl_high()) return 0;
    i2c_wait(I2C_HALF);
    if ((I2C & 8) == 0) return 0;
    sda(0); i2c_wait(I2C_HALF); scl_low(); i2c_wait(I2C_HALF);
    return 1;
}
static void i2c_stop(void) { sda(0); i2c_wait(I2C_HALF); scl_high(); i2c_wait(I2C_HALF); sda(1); i2c_wait(I2C_HALF); }
static int i2c_write_byte(uint32_t b) {
    for (uint32_t m = 0x80; m; m >>= 1) {
        sda(b & m); i2c_wait(I2C_HALF);
        if (!scl_high()) return 0;
        i2c_wait(I2C_HALF); scl_low();
    }
    sda(1); i2c_wait(I2C_HALF);
    if (!scl_high()) return 0;
    i2c_wait(I2C_HALF);
    int ack = (I2C & 8) == 0;
    scl_low(); i2c_wait(I2C_HALF);
    return ack;
}
static int i2c_read_byte(int ack) {
    uint32_t b = 0;
    sda(1);
    for (int k = 0; k < 8; k++) {
        i2c_wait(I2C_HALF);
        if (!scl_high()) return -1;
        i2c_wait(I2C_HALF);
        b = (b << 1) | ((I2C & 8) ? 1 : 0);
        scl_low();
    }
    sda(!ack); i2c_wait(I2C_HALF);
    if (!scl_high()) return -1;
    i2c_wait(I2C_HALF); scl_low(); sda(1); i2c_wait(I2C_HALF);
    return (int)b;
}
static void i2c_recover(void) {             // a device left in the middle of a byte: clock it out
    sda(1);
    for (int k = 0; k < 9 && (I2C & 8) == 0; k++) { scl_low(); i2c_wait(I2C_HALF); scl_high(); i2c_wait(I2C_HALF); }
    i2c_stop();
}

// i2c_speed(khz): the bus clock, about khz kHz (1 to 100); the hold after each falling SCL edge grows with it (a tenth
// of a half period, at least 2 us). Returns the half period in microseconds.
static mp_obj_t board_i2c_speed(mp_obj_t khz_in) {
    mp_int_t khz = mp_obj_get_int(khz_in);
    if (khz < 1) khz = 1;
    if (khz > 100) khz = 100;
    i2c_half = 12500u / (uint32_t)khz;
    i2c_hold = i2c_half / 10u < 50u ? 50u : i2c_half / 10u;
    return MP_OBJ_NEW_SMALL_INT(i2c_half / 25u);
}
static MP_DEFINE_CONST_FUN_OBJ_1(board_i2c_speed_obj, board_i2c_speed);

// How long a line takes to come back high after it is released (the pull-ups charging the wire): ns, or -1 if it
// stays low for 10 ms. drive: the I2C register bit to pull low (1 SCL, 2 SDA); sense: the level bit (4 SCL, 8 SDA).
static mp_int_t rise_ns(uint32_t drive, uint32_t sense) {
    I2C = 3u & ~drive;
    i2c_wait(250u);                                    // 10 us low
    uint32_t t0 = cycles();
    I2C = 3u;
    while ((I2C & sense) == 0) {
        if (cycles() - t0 > 250000u) {
            return -1;
        }
    }
    return (mp_int_t)((cycles() - t0) * 40u);          // 40 ns per cycle
}

// i2c_lines(): (SCL level, SDA level, SCL rise time ns, SDA rise time ns), both lines released (high through the
// pull-ups when all is well). The rise times include about 0.1 us of the FPGA's own input path. (Pulling SDA low
// with SCL high and releasing it is a START and a STOP on the bus: harmless.)
static mp_obj_t board_i2c_lines(void) {
    I2C = 3u;
    i2c_out = 3u;
    i2c_wait(1250u);                                   // 50 us released
    uint32_t lv = I2C;
    mp_int_t scl_ns = rise_ns(1u, 4u);
    i2c_wait(1250u);
    mp_int_t sda_ns = rise_ns(2u, 8u);
    I2C = 3u;
    mp_obj_t t[4] = { MP_OBJ_NEW_SMALL_INT((lv >> 2) & 1), MP_OBJ_NEW_SMALL_INT((lv >> 3) & 1),
                      MP_OBJ_NEW_SMALL_INT(scl_ns), MP_OBJ_NEW_SMALL_INT(sda_ns) };
    return mp_obj_new_tuple(4, t);
}
static MP_DEFINE_CONST_FUN_OBJ_0(board_i2c_lines_obj, board_i2c_lines);

// i2c_write(addr, data): START, address (write), the bytes, STOP. True if every byte was acknowledged.
// i2c_write(addr, b'') only checks that the device answers its address.
static mp_obj_t board_i2c_write(mp_obj_t addr, mp_obj_t data) {
    mp_buffer_info_t buf;
    mp_get_buffer_raise(data, &buf, MP_BUFFER_READ);
    if (!i2c_start()) { i2c_recover(); if (!i2c_start()) mp_raise_OSError(MP_EIO); }
    int ok = i2c_write_byte(mp_obj_get_int(addr) << 1);
    for (size_t k = 0; ok && k < buf.len; k++) ok = i2c_write_byte(((uint8_t *)buf.buf)[k]);
    i2c_stop();
    return mp_obj_new_bool(ok);
}
static MP_DEFINE_CONST_FUN_OBJ_2(board_i2c_write_obj, board_i2c_write);

// i2c_read(addr, n): START, address (read), n bytes, STOP. The bytes, or None if the address is not acknowledged
// (e.g. the SHT40 still measuring).
static mp_obj_t board_i2c_read(mp_obj_t addr, mp_obj_t n_in) {
    size_t n = mp_obj_get_int(n_in);
    if (!i2c_start()) { i2c_recover(); if (!i2c_start()) mp_raise_OSError(MP_EIO); }
    if (!i2c_write_byte((mp_obj_get_int(addr) << 1) | 1)) { i2c_stop(); return mp_const_none; }
    vstr_t v;
    vstr_init_len(&v, n);
    for (size_t k = 0; k < n; k++) {
        int b = i2c_read_byte(k + 1 < n);
        if (b < 0) { i2c_stop(); vstr_clear(&v); mp_raise_OSError(MP_EIO); }
        v.buf[k] = (char)b;
    }
    i2c_stop();
    return mp_obj_new_bytes_from_vstr(&v);
}
static MP_DEFINE_CONST_FUN_OBJ_2(board_i2c_read_obj, board_i2c_read);

// i2c_rd(addr, wdata, n, stop=True): START, address (write), the bytes of wdata (e.g. a register number), repeated
// START, address (read), n bytes, then STOP, or no STOP with stop=False: the next transfer then begins with a
// repeated START, and the bus stays with this device (the MAX44009 wants its two lux registers read so, so that no
// new measurement lands between the two bytes). The bytes, or None if an address or a byte is not acknowledged
// (then always with a STOP).
static mp_obj_t board_i2c_rd(size_t n_args, const mp_obj_t *args) {
    mp_int_t a = mp_obj_get_int(args[0]);
    mp_buffer_info_t w;
    mp_get_buffer_raise(args[1], &w, MP_BUFFER_READ);
    size_t n = mp_obj_get_int(args[2]);
    int stop = n_args > 3 ? mp_obj_is_true(args[3]) : 1;
    if (!i2c_start()) { i2c_recover(); if (!i2c_start()) mp_raise_OSError(MP_EIO); }
    int ok = i2c_write_byte(a << 1);
    for (size_t k = 0; ok && k < w.len; k++) ok = i2c_write_byte(((uint8_t *)w.buf)[k]);
    if (!ok || !i2c_start() || !i2c_write_byte((a << 1) | 1)) { i2c_stop(); return mp_const_none; }
    vstr_t v;
    vstr_init_len(&v, n);
    for (size_t k = 0; k < n; k++) {
        int b = i2c_read_byte(k + 1 < n);
        if (b < 0) { i2c_stop(); vstr_clear(&v); mp_raise_OSError(MP_EIO); }
        v.buf[k] = (char)b;
    }
    if (stop) i2c_stop();
    return mp_obj_new_bytes_from_vstr(&v);
}
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(board_i2c_rd_obj, 3, 4, board_i2c_rd);

// ------------------------------------------------------------------------------- the LCD (ST7735S, 160 x 80)

#define LCD_W 160
#define LCD_H 80
static void lcd_byte(uint32_t v) { while ((LCD_STATUS & 1) == 0) { } LCD_TX = v; }
static void lcd_cmd(uint32_t c) { lcd_byte(c); }
static void lcd_data(uint32_t d) { lcd_byte(0x100u | (d & 0xff)); }
static void lcd_idle(void) { while ((LCD_STATUS & 2) == 0) { } }
static void wait_ms(uint32_t n) { uint32_t t0 = MP_HAL_MTIME; while (MP_HAL_MTIME - t0 < n * 1000u) { } }

static const uint8_t lcd_init_seq[] = {             // Muse Lab's demo for this panel (lcd_init.c)
    0xb1, 3, 0x05, 0x3c, 0x3c, 0xb2, 3, 0x05, 0x3c, 0x3c, 0xb3, 6, 0x05, 0x3c, 0x3c, 0x05, 0x3c, 0x3c,
    0xb4, 1, 0x03, 0xc0, 3, 0xab, 0x0b, 0x04, 0xc1, 1, 0xc5, 0xc2, 2, 0x0d, 0x00, 0xc3, 2, 0x8d, 0x6a,
    0xc4, 2, 0x8d, 0xee, 0xc5, 1, 0x0f,
    0xe0, 16, 0x07, 0x0e, 0x08, 0x07, 0x10, 0x07, 0x02, 0x07, 0x09, 0x0f, 0x25, 0x36, 0x00, 0x08, 0x04, 0x10,
    0xe1, 16, 0x0a, 0x0d, 0x08, 0x07, 0x0f, 0x07, 0x02, 0x07, 0x09, 0x0f, 0x25, 0x35, 0x00, 0x09, 0x04, 0x10,
    0xfc, 1, 0x80, 0x3a, 1, 0x05
};

// lcd_init(place=3, turn=0): hardware reset, set-up, display on, at placement place (0..3; 3 = placement 4, where
// the module works on the board); turn=1: the picture turned by 180 degrees.
// lcd_turn(turn): the picture turned by 180 degrees (1) or not (0), at once (MADCTL only; redraw afterwards)
static mp_obj_t board_lcd_turn(mp_obj_t t) {
    lcd_cmd(0x36); lcd_data(mp_obj_is_true(t) ? 0xa8 : 0x78);
    lcd_idle();
    return mp_const_none;
}
static MP_DEFINE_CONST_FUN_OBJ_1(board_lcd_turn_obj, board_lcd_turn);

static mp_obj_t board_lcd_init(size_t n_args, const mp_obj_t *args) {
    uint32_t p = n_args > 0 ? mp_obj_get_int(args[0]) & 3 : 3;
    uint32_t turn = n_args > 1 ? mp_obj_is_true(args[1]) : 0;
    LCD_CTRL = (p << 2) | 2; wait_ms(20);             // RESET low
    LCD_CTRL = p << 2; wait_ms(120);                  // RESET high
    LCD_CTRL = (p << 2) | 1;                          // CS
    lcd_cmd(0x11); lcd_idle(); wait_ms(120);          // sleep out
    for (size_t i = 0; i < sizeof(lcd_init_seq); i += 2 + lcd_init_seq[i + 1]) {
        lcd_cmd(lcd_init_seq[i]);
        for (int k = 0; k < lcd_init_seq[i + 1]; k++) lcd_data(lcd_init_seq[i + 2 + k]);
    }
    lcd_cmd(0x36); lcd_data(turn ? 0xa8 : 0x78);      // landscape
    lcd_cmd(0x21);                                    // inversion on (IPS)
    lcd_cmd(0x29);                                    // display on
    lcd_idle();
    return mp_const_none;
}
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(board_lcd_init_obj, 0, 2, board_lcd_init);

static void lcd_window(uint32_t x0, uint32_t y0, uint32_t x1, uint32_t y1) {
    x0 += 1; x1 += 1; y0 += 26; y1 += 26;             // this panel's window in the controller's memory
    lcd_cmd(0x2a); lcd_data(x0 >> 8); lcd_data(x0); lcd_data(x1 >> 8); lcd_data(x1);
    lcd_cmd(0x2b); lcd_data(y0 >> 8); lcd_data(y0); lcd_data(y1 >> 8); lcd_data(y1);
    lcd_cmd(0x2c);
}
static void lcd_pixel(uint32_t c) { lcd_byte(0x100u | ((c >> 8) & 0xff)); lcd_byte(0x100u | (c & 0xff)); }

// lcd_fill(x, y, w, h, colour): a rectangle in RGB565, clipped to the screen
static mp_obj_t board_lcd_fill(size_t n_args, const mp_obj_t *args) {
    int x = mp_obj_get_int(args[0]), y = mp_obj_get_int(args[1]), w = mp_obj_get_int(args[2]), h = mp_obj_get_int(args[3]);
    uint32_t c = mp_obj_get_int(args[4]);
    if (x < 0) { w += x; x = 0; }
    if (y < 0) { h += y; y = 0; }
    if (x + w > LCD_W) w = LCD_W - x;
    if (y + h > LCD_H) h = LCD_H - y;
    if (w <= 0 || h <= 0) return mp_const_none;
    lcd_window(x, y, x + w - 1, y + h - 1);
    for (int n = w * h; n; n--) lcd_pixel(c);
    lcd_idle();
    return mp_const_none;
}
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(board_lcd_fill_obj, 5, 5, board_lcd_fill);

static const unsigned char degree[16] = { 0x00, 0x00, 0x30, 0x48, 0x48, 0x30 };

// lcd_text(x, y, text, scale=1, fg=0xffff, bg=0): the 8 x 16 font times scale; '\x7f' (or the degree sign) draws
// a degree sign. Returns the x after the text.
static mp_obj_t board_lcd_text(size_t n_args, const mp_obj_t *args) {
    int x = mp_obj_get_int(args[0]), y = mp_obj_get_int(args[1]);
    size_t len;
    const char *t = mp_obj_str_get_data(args[2], &len);
    int s = n_args > 3 ? mp_obj_get_int(args[3]) : 1;
    uint32_t fg = n_args > 4 ? mp_obj_get_int(args[4]) : 0xffff, bg = n_args > 5 ? mp_obj_get_int(args[5]) : 0;
    if (s < 1) s = 1;
    if (s > 4) s = 4;
    for (size_t i = 0; i < len; i++) {
        unsigned char ch = t[i];
        if (ch == 0xc2 && i + 1 < len && (unsigned char)t[i + 1] == 0xb0) { ch = 0x7f; i++; }   // UTF-8 degree sign
        if (x < 0 || y < 0 || x + 8 * s > LCD_W || y + 16 * s > LCD_H) { x += 8 * s; continue; }
        const unsigned char *g = ch == 0x7f ? degree : ucFont8x16[(ch < FONT_FIRST || ch > FONT_LAST ? '?' : ch) - FONT_FIRST];
        lcd_window(x, y, x + 8 * s - 1, y + 16 * s - 1);
        for (int row = 0; row < 16 * s; row++) {
            uint32_t bits = g[row / s];
            for (int col = 0; col < 8 * s; col++) lcd_pixel((bits & (0x80u >> (col / s))) ? fg : bg);
        }
        x += 8 * s;
    }
    lcd_idle();
    return MP_OBJ_NEW_SMALL_INT(x);
}
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(board_lcd_text_obj, 3, 6, board_lcd_text);

// ------------------------------------------------------------------------------------------------- HDMI video
// The video (src/main/scala/rv32i/Hdmi.scala) shows a 320 x 180 framebuffer, each pixel 4 x 4 on the 1280 x 720
// screen, in 16 colours of a palette. The framebuffer is write-only (whole words, 8 pixels of 4 bits): the drawing
// is done in a copy here (in the SDRAM), and the words that changed are written out.
#define VID(o)       (*(volatile uint32_t *)(0x20000000UL + (o)))
#define VID_PAL(i)   VID(0x8000 + 4 * (i))
#define VID_CTRL     VID(0x8040)            // bit 0: picture on; read bit 1: in the vertical blank
#define VID_FRAMES   VID(0x8044)
#define VID_INFO     VID(0x8048)            // framebuffer width | height << 16
#define VID_MODE     VID(0x804c)            // screen width | height << 16
#define FB_W 320
#define FB_H 180
#define FB_WORDS (FB_W / 8)                 // words a row

static uint32_t fb[FB_H * FB_WORDS];        // the copy of the framebuffer, where the drawing is done
static uint32_t shown[FB_H * FB_WORDS];     // what the video's framebuffer holds (only changed words are written)
static int shown_valid;                     // 0 until hdmi_init has written every word
static int hold;                            // hdmi_hold(True): the drawing waits in the copy
static int dx0 = FB_W, dy0 = FB_H, dx1, dy1; // ... in this rectangle (x0 <= x < x1)

static const uint32_t default_palette[16] = {    // the 16 colours of the PC's EGA / CGA text mode
    0x000000, 0x0000aa, 0x00aa00, 0x00aaaa, 0xaa0000, 0xaa00aa, 0xaa5500, 0xaaaaaa,
    0x555555, 0x5555ff, 0x55ff55, 0x55ffff, 0xff5555, 0xff55ff, 0xffff55, 0xffffff };

static inline void fb_set(int x, int y, uint32_t c) {
    uint32_t *w = &fb[y * FB_WORDS + (x >> 3)];
    int sh = (x & 7) * 4;
    *w = (*w & ~(0xfu << sh)) | ((c & 0xf) << sh);
}

// the words of the rectangle that changed, out to the video (x, y, w, h already clipped); while held, the
// rectangle is only remembered
static void fb_flush(int x, int y, int w, int h) {
    if (hold) {
        if (x < dx0) dx0 = x;
        if (y < dy0) dy0 = y;
        if (x + w > dx1) dx1 = x + w;
        if (y + h > dy1) dy1 = y + h;
        return;
    }
    int w0 = x >> 3, w1 = (x + w - 1) >> 3;
    for (int r = y; r < y + h; r++) {
        for (int k = w0; k <= w1; k++) {
            int i = r * FB_WORDS + k;
            if (fb[i] != shown[i] || !shown_valid) {
                shown[i] = fb[i];
                VID(i * 4) = fb[i];
            }
        }
    }
}

static int clip(int *x, int *y, int *w, int *h) {
    if (*x < 0) { *w += *x; *x = 0; }
    if (*y < 0) { *h += *y; *y = 0; }
    if (*x + *w > FB_W) *w = FB_W - *x;
    if (*y + *h > FB_H) *h = FB_H - *y;
    return *w > 0 && *h > 0;
}

static void hdmi_fill(int x, int y, int w, int h, uint32_t c) {
    if (!clip(&x, &y, &w, &h)) return;
    uint32_t full = (c & 0xf) * 0x11111111u;
    for (int r = y; r < y + h; r++) {
        int i = x;
        for (; i < x + w && (i & 7); i++) fb_set(i, r, c);
        for (; i + 8 <= x + w; i += 8) fb[r * FB_WORDS + (i >> 3)] = full;
        for (; i < x + w; i++) fb_set(i, r, c);
    }
    fb_flush(x, y, w, h);
}

// hdmi_init(): the default palette, the screen black, the picture on
static mp_obj_t board_hdmi_init(void) {
    for (int i = 0; i < 16; i++) VID_PAL(i) = default_palette[i];
    hold = 0;
    shown_valid = 0;
    hdmi_fill(0, 0, FB_W, FB_H, 0);
    shown_valid = 1;
    VID_CTRL = 1;
    return mp_const_none;
}
static MP_DEFINE_CONST_FUN_OBJ_0(board_hdmi_init_obj, board_hdmi_init);

// hdmi_palette(i[, 0xRRGGBB]): colour i of the palette: set it, or read it
static mp_obj_t board_hdmi_palette(size_t n_args, const mp_obj_t *args) {
    int i = mp_obj_get_int(args[0]) & 15;
    if (n_args > 1) VID_PAL(i) = mp_obj_get_int(args[1]) & 0xffffff;
    return MP_OBJ_NEW_SMALL_INT(VID_PAL(i));
}
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(board_hdmi_palette_obj, 1, 2, board_hdmi_palette);

// hdmi_fill(x, y, w, h, c): a rectangle of colour c (0..15), clipped to the 320 x 180 framebuffer
static mp_obj_t board_hdmi_fill(size_t n_args, const mp_obj_t *args) {
    hdmi_fill(mp_obj_get_int(args[0]), mp_obj_get_int(args[1]), mp_obj_get_int(args[2]), mp_obj_get_int(args[3]),
              mp_obj_get_int(args[4]));
    return mp_const_none;
}
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(board_hdmi_fill_obj, 5, 5, board_hdmi_fill);

// hdmi_pixel(x, y[, c]): set a pixel, or read it (from the copy)
static mp_obj_t board_hdmi_pixel(size_t n_args, const mp_obj_t *args) {
    int x = mp_obj_get_int(args[0]), y = mp_obj_get_int(args[1]);
    if (x < 0 || y < 0 || x >= FB_W || y >= FB_H) return MP_OBJ_NEW_SMALL_INT(-1);
    if (n_args > 2) {
        fb_set(x, y, mp_obj_get_int(args[2]));
        fb_flush(x, y, 1, 1);
    }
    return MP_OBJ_NEW_SMALL_INT((fb[y * FB_WORDS + (x >> 3)] >> ((x & 7) * 4)) & 0xf);
}
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(board_hdmi_pixel_obj, 2, 3, board_hdmi_pixel);

// hdmi_text(x, y, text, scale=1, fg=15, bg=0): the 8 x 16 font times scale (1..8); bg -1: transparent. Returns the
// x after the text. '\x7f' (or the degree sign) draws a degree sign.
static mp_obj_t board_hdmi_text(size_t n_args, const mp_obj_t *args) {
    int x = mp_obj_get_int(args[0]), y = mp_obj_get_int(args[1]);
    size_t len;
    const char *t = mp_obj_str_get_data(args[2], &len);
    int s = n_args > 3 ? mp_obj_get_int(args[3]) : 1;
    int fg = n_args > 4 ? mp_obj_get_int(args[4]) : 15, bg = n_args > 5 ? mp_obj_get_int(args[5]) : 0;
    if (s < 1) s = 1;
    if (s > 8) s = 8;
    int x0 = x;
    for (size_t i = 0; i < len; i++) {
        unsigned char ch = t[i];
        if (ch == 0xc2 && i + 1 < len && (unsigned char)t[i + 1] == 0xb0) { ch = 0x7f; i++; }   // UTF-8 degree sign
        const unsigned char *g = ch == 0x7f ? degree : ucFont8x16[(ch < FONT_FIRST || ch > FONT_LAST ? '?' : ch) - FONT_FIRST];
        for (int row = 0; row < 16 * s; row++) {
            int py = y + row;
            if (py < 0 || py >= FB_H) continue;
            uint32_t bits = g[row / s];
            for (int col = 0; col < 8 * s; col++) {
                int px = x + col;
                if (px < 0 || px >= FB_W) continue;
                if (bits & (0x80u >> (col / s))) fb_set(px, py, fg);
                else if (bg >= 0) fb_set(px, py, bg);
            }
        }
        x += 8 * s;
    }
    int fx = x0, fy = y, fw = x - x0, fh = 16 * s;
    if (clip(&fx, &fy, &fw, &fh)) fb_flush(fx, fy, fw, fh);
    return MP_OBJ_NEW_SMALL_INT(x);
}
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(board_hdmi_text_obj, 3, 6, board_hdmi_text);

// hdmi_vsync(): waits for the start of the next vertical blank (at most 50 ms), for changes without tearing;
// returns the frame count
static mp_obj_t board_hdmi_vsync(void) {
    uint32_t f = VID_FRAMES, t0 = MP_HAL_MTIME;
    while (VID_FRAMES == f && MP_HAL_MTIME - t0 < 50000u) { }
    return mp_obj_new_int_from_uint(VID_FRAMES);
}
static MP_DEFINE_CONST_FUN_OBJ_0(board_hdmi_vsync_obj, board_hdmi_vsync);

// hdmi_hold(on): True: the drawing that follows stays in the copy; False: what was drawn since goes to the screen
// at once (only the words that changed). For a screen without half-drawn states: hold(True), draw, vsync(),
// hold(False).
static mp_obj_t board_hdmi_hold(mp_obj_t on) {
    if (mp_obj_is_true(on)) {
        if (!hold) { hold = 1; dx0 = FB_W; dy0 = FB_H; dx1 = dy1 = 0; }
    } else if (hold) {
        hold = 0;
        if (dx1 > dx0 && dy1 > dy0) fb_flush(dx0, dy0, dx1 - dx0, dy1 - dy0);
    }
    return mp_const_none;
}
static MP_DEFINE_CONST_FUN_OBJ_1(board_hdmi_hold_obj, board_hdmi_hold);

// hdmi_info(): (framebuffer width, height, screen width, height, frames shown since reset)
static mp_obj_t board_hdmi_info(void) {
    uint32_t i = VID_INFO, m = VID_MODE;
    mp_obj_t t[5] = { MP_OBJ_NEW_SMALL_INT(i & 0xffff), MP_OBJ_NEW_SMALL_INT(i >> 16),
                      MP_OBJ_NEW_SMALL_INT(m & 0xffff), MP_OBJ_NEW_SMALL_INT(m >> 16), mp_obj_new_int_from_uint(VID_FRAMES) };
    return mp_obj_new_tuple(5, t);
}
static MP_DEFINE_CONST_FUN_OBJ_0(board_hdmi_info_obj, board_hdmi_info);

// ------------------------------------------------------------------------------- UART1 to the ESP32-C3

// esp_send(text): the bytes out on UART1, each as soon as the transmitter takes it (about 87 us per byte)
// usb_read(): the next byte typed on the USB terminal, or -1 if none waits; Ctrl-C raises KeyboardInterrupt
static mp_obj_t board_usb_read(void) {
    int k = board_kept_pop();
    if (k >= 0) return MP_OBJ_NEW_SMALL_INT(k);
    if ((UART_STATUS & 2) == 0) return MP_OBJ_NEW_SMALL_INT(-1);
    uint32_t c = UART_RX & 0xff;
    if (c == 3) mp_raise_type(&mp_type_KeyboardInterrupt);
    return MP_OBJ_NEW_SMALL_INT(c);
}
static MP_DEFINE_CONST_FUN_OBJ_0(board_usb_read_obj, board_usb_read);

// write(text): the bytes on the USB terminal as they are (no line-end translation)
static mp_obj_t board_write(mp_obj_t data) {
    mp_buffer_info_t b;
    mp_get_buffer_raise(data, &b, MP_BUFFER_READ);
    for (size_t i = 0; i < b.len; i++) {
        while ((UART_STATUS & 1) == 0) { }
        UART_TX = ((const uint8_t *)b.buf)[i];
    }
    return mp_const_none;
}
static MP_DEFINE_CONST_FUN_OBJ_1(board_write_obj, board_write);

// esp_read(): the next byte from the ESP32 (UART1), or -1 if none waits
static mp_obj_t board_esp_read(void) {
    if ((UART1_STATUS & 2) == 0) return MP_OBJ_NEW_SMALL_INT(-1);
    return MP_OBJ_NEW_SMALL_INT(UART1_RX & 0xff);
}
static MP_DEFINE_CONST_FUN_OBJ_0(board_esp_read_obj, board_esp_read);

static mp_obj_t board_esp_send(mp_obj_t data) {
    mp_buffer_info_t b;
    mp_get_buffer_raise(data, &b, MP_BUFFER_READ);
    for (size_t i = 0; i < b.len; i++) {
        while ((UART1_STATUS & 1) == 0) { }
        UART1_TX = ((const uint8_t *)b.buf)[i];
    }
    return mp_const_none;
}
static MP_DEFINE_CONST_FUN_OBJ_1(board_esp_send_obj, board_esp_send);

static const mp_rom_map_elem_t board_globals_table[] = {
    { MP_ROM_QSTR(MP_QSTR___name__), MP_ROM_QSTR(MP_QSTR_board) },
    { MP_ROM_QSTR(MP_QSTR_led), MP_ROM_PTR(&board_led_obj) },
    { MP_ROM_QSTR(MP_QSTR_sleep_ms), MP_ROM_PTR(&board_sleep_ms_obj) },
    { MP_ROM_QSTR(MP_QSTR_ticks_ms), MP_ROM_PTR(&board_ticks_ms_obj) },
    { MP_ROM_QSTR(MP_QSTR_i2c_write), MP_ROM_PTR(&board_i2c_write_obj) },
    { MP_ROM_QSTR(MP_QSTR_i2c_read), MP_ROM_PTR(&board_i2c_read_obj) },
    { MP_ROM_QSTR(MP_QSTR_i2c_rd), MP_ROM_PTR(&board_i2c_rd_obj) },
    { MP_ROM_QSTR(MP_QSTR_i2c_speed), MP_ROM_PTR(&board_i2c_speed_obj) },
    { MP_ROM_QSTR(MP_QSTR_i2c_lines), MP_ROM_PTR(&board_i2c_lines_obj) },
    { MP_ROM_QSTR(MP_QSTR_lcd_init), MP_ROM_PTR(&board_lcd_init_obj) },
    { MP_ROM_QSTR(MP_QSTR_lcd_fill), MP_ROM_PTR(&board_lcd_fill_obj) },
    { MP_ROM_QSTR(MP_QSTR_lcd_text), MP_ROM_PTR(&board_lcd_text_obj) },
    { MP_ROM_QSTR(MP_QSTR_lcd_turn), MP_ROM_PTR(&board_lcd_turn_obj) },
    { MP_ROM_QSTR(MP_QSTR_esp_send), MP_ROM_PTR(&board_esp_send_obj) },
    { MP_ROM_QSTR(MP_QSTR_esp_read), MP_ROM_PTR(&board_esp_read_obj) },
    { MP_ROM_QSTR(MP_QSTR_usb_read), MP_ROM_PTR(&board_usb_read_obj) },
    { MP_ROM_QSTR(MP_QSTR_write), MP_ROM_PTR(&board_write_obj) },
    { MP_ROM_QSTR(MP_QSTR_ticks_us), MP_ROM_PTR(&board_ticks_us_obj) },
    { MP_ROM_QSTR(MP_QSTR_hdmi_init), MP_ROM_PTR(&board_hdmi_init_obj) },
    { MP_ROM_QSTR(MP_QSTR_hdmi_palette), MP_ROM_PTR(&board_hdmi_palette_obj) },
    { MP_ROM_QSTR(MP_QSTR_hdmi_fill), MP_ROM_PTR(&board_hdmi_fill_obj) },
    { MP_ROM_QSTR(MP_QSTR_hdmi_pixel), MP_ROM_PTR(&board_hdmi_pixel_obj) },
    { MP_ROM_QSTR(MP_QSTR_hdmi_text), MP_ROM_PTR(&board_hdmi_text_obj) },
    { MP_ROM_QSTR(MP_QSTR_hdmi_vsync), MP_ROM_PTR(&board_hdmi_vsync_obj) },
    { MP_ROM_QSTR(MP_QSTR_hdmi_hold), MP_ROM_PTR(&board_hdmi_hold_obj) },
    { MP_ROM_QSTR(MP_QSTR_hdmi_info), MP_ROM_PTR(&board_hdmi_info_obj) },
};
static MP_DEFINE_CONST_DICT(board_globals, board_globals_table);

const mp_obj_module_t board_module = {
    .base = { &mp_type_module },
    .globals = (mp_obj_dict_t *)&board_globals,
};
MP_REGISTER_MODULE(MP_QSTR_board, board_module);
