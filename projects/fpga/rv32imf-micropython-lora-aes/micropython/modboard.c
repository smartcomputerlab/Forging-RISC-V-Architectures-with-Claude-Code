// The "board" module: the iCESugar-Pro hardware for MicroPython (LED, time, I2C, the PMOD-LCD 0.96 inch, the SPI
// port of the SX1278 LoRa modem on P2: the modem's driver is in Python, lora.py).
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
#define LORA_DATA    IO(0x2c)              // W: starts an SPI byte; R: the byte received
#define LORA_STATUS  IO(0x30)              // bit 0: no transfer running, bit 1: DIO0
#define LORA_CTRL    IO(0x34)              // bit 0: NSS active (low), bit 1: RESET active (low)

static inline uint32_t cycles(void) { uint32_t c; __asm volatile ("csrr %0, mcycle" : "=r" (c)); return c; }

// ---------------------------------------------------------------------------------------------------- time

// Waits n ms; Ctrl-C on the terminal raises KeyboardInterrupt (the only place it is noticed).
static void sleep_ms(uint32_t n) {
    uint32_t t0 = MP_HAL_MTIME;
    while (MP_HAL_MTIME - t0 < n * 1000u) {
        if ((UART_STATUS & 2) && (UART_RX & 0xff) == 3) {
            mp_raise_type(&mp_type_KeyboardInterrupt);
        }
    }
}

static mp_obj_t board_sleep_ms(mp_obj_t ms) { sleep_ms(mp_obj_get_int(ms)); return mp_const_none; }
static MP_DEFINE_CONST_FUN_OBJ_1(board_sleep_ms_obj, board_sleep_ms);

static mp_obj_t board_ticks_ms(void) { return MP_OBJ_NEW_SMALL_INT((MP_HAL_MTIME / 1000) & 0x3fffffff); }
static MP_DEFINE_CONST_FUN_OBJ_0(board_ticks_ms_obj, board_ticks_ms);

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

// ------------------------------------------------------------------------- SX1278 LoRa: SPI on P2 (3.125 MHz)

static uint32_t lora_ctrl = 0;
static uint32_t lora_byte(uint32_t b) {
    LORA_DATA = b;
    while ((LORA_STATUS & 1) == 0) { }
    return LORA_DATA & 0xff;
}

// lora_xfer(data): NSS low, the bytes out (one byte in for each), NSS high; returns the bytes read
static mp_obj_t board_lora_xfer(mp_obj_t data) {
    mp_buffer_info_t b;
    mp_get_buffer_raise(data, &b, MP_BUFFER_READ);
    vstr_t v;
    vstr_init_len(&v, b.len);
    LORA_CTRL = lora_ctrl | 1;
    for (size_t i = 0; i < b.len; i++) v.buf[i] = (char)lora_byte(((const uint8_t *)b.buf)[i]);
    LORA_CTRL = lora_ctrl;
    return mp_obj_new_bytes_from_vstr(&v);
}
static MP_DEFINE_CONST_FUN_OBJ_1(board_lora_xfer_obj, board_lora_xfer);

// lora_reset(on): True holds the modem's RESET pin low, False releases it
static mp_obj_t board_lora_reset(mp_obj_t on) {
    lora_ctrl = mp_obj_is_true(on) ? 2 : 0;
    LORA_CTRL = lora_ctrl;
    return mp_const_none;
}
static MP_DEFINE_CONST_FUN_OBJ_1(board_lora_reset_obj, board_lora_reset);

// lora_dio0(): the level of DIO0 (TxDone when mapped so)
static mp_obj_t board_lora_dio0(void) { return mp_obj_new_bool((LORA_STATUS & 2) != 0); }
static MP_DEFINE_CONST_FUN_OBJ_0(board_lora_dio0_obj, board_lora_dio0);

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
    { MP_ROM_QSTR(MP_QSTR_lora_xfer), MP_ROM_PTR(&board_lora_xfer_obj) },
    { MP_ROM_QSTR(MP_QSTR_lora_reset), MP_ROM_PTR(&board_lora_reset_obj) },
    { MP_ROM_QSTR(MP_QSTR_lora_dio0), MP_ROM_PTR(&board_lora_dio0_obj) },
};
static MP_DEFINE_CONST_DICT(board_globals, board_globals_table);

const mp_obj_module_t board_module = {
    .base = { &mp_type_module },
    .globals = (mp_obj_dict_t *)&board_globals,
};
MP_REGISTER_MODULE(MP_QSTR_board, board_module);
