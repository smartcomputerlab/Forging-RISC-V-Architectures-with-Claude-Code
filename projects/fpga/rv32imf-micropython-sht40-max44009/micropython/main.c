// MicroPython on the iCESugar-Pro: start-up, the application (app.py, built in), then the REPL.
#include <stdint.h>
#include <string.h>
#include "py/builtin.h"
#include "py/compile.h"
#include "py/gc.h"
#include "py/lexer.h"
#include "py/mperrno.h"
#include "py/runtime.h"
#include "py/stackctrl.h"
#include "py/builtin.h"
#include "shared/runtime/gchelper.h"
#include "shared/runtime/pyexec.h"
#include "app_py.h"                                    // const char app_py[]: app.py (made by the Makefile)

extern uint8_t _heap_start[], _heap_end[], _stack_top[], _stack_bottom[];

const char icesugar_help_text[] =
    "MicroPython on the RV32IMF core (Chisel) on the iCESugar-Pro, from the SDRAM.\n"
    "  app.run()          the station: T, RH and light every 10 s on the LCD, here and to ThingSpeak (Ctrl-C stops it)\n"
    "  app.read()         the SHT40: (T, RH); app.read_lux(): the MAX44009 (GY-49): lux\n"
    "  app.esp('text')    one line to the ESP32-C3 (UART1, P2 column 1); board.esp_send(b'..'): raw bytes\n"
    "  board.led(c)       RGB LED, bits 2:0 = blue, green, red\n"
    "  board.lcd_text(x, y, 'text', scale, fg, bg), board.lcd_fill(x, y, w, h, colour)  (160 x 80, RGB565)\n"
    "  board.i2c_write(addr, b'..'), board.i2c_read(addr, n), board.sleep_ms(n), board.ticks_ms()\n"
    "  board.i2c_rd(addr, b'reg', n, stop=True): write, repeated START, read n bytes (stop=False: no STOP)\n"
    "  board.i2c_speed(khz)  the I2C clock (default 25, about 23 kHz); board.i2c_lines(): SCL, SDA, rise times (ns)\n"
    "  Ctrl-D: soft reset (the application starts again)\n";

// app.py becomes the module "app" (compiled at start-up from its source, kept in the image), and "app" and
// "board" are put in the REPL's namespace; then app.run() starts. Errors and Ctrl-C end up in the REPL.
static void start_app(void) {
    nlr_buf_t nlr;
    if (nlr_push(&nlr) == 0) {
        mp_lexer_t *lex = mp_lexer_new_from_str_len(MP_QSTR_app, app_py, strlen(app_py), 0);
        mp_obj_t mod = mp_obj_new_module(MP_QSTR_app);              // (also registered as an imported module)
        mp_obj_dict_t *globals = mp_obj_module_get_globals(mod);
        qstr src = lex->source_name;
        mp_obj_dict_t *old = mp_globals_get(), *oldl = mp_locals_get();
        mp_globals_set(globals);                              // module code: globals and locals = the module's dict
        mp_locals_set(globals);
        mp_parse_tree_t pt = mp_parse(lex, MP_PARSE_FILE_INPUT);
        mp_obj_t f = mp_compile(&pt, src, false);
        mp_call_function_0(f);
        mp_globals_set(old);
        mp_locals_set(oldl);
        mp_store_global(MP_QSTR_app, mod);
        mp_store_global(MP_QSTR_board, mp_import_name(MP_QSTR_board, mp_const_none, MP_OBJ_NEW_SMALL_INT(0)));
        mp_call_function_0(mp_load_attr(mod, MP_QSTR_run));
        nlr_pop();
    } else {
        mp_obj_print_exception(&mp_plat_print, MP_OBJ_FROM_PTR(nlr.ret_val));
    }
}

int main(void) {
    mp_stack_set_top(_stack_top);
    mp_stack_set_limit(_stack_top - _stack_bottom - 1024);
    for (;;) {
        gc_init(_heap_start, _heap_end);
        mp_init();
        mp_printf(&mp_plat_print, "\nMicroPython " MICROPY_VERSION_STRING " on the " MICROPY_HW_BOARD_NAME
            " (" MICROPY_HW_MCU_NAME "), heap %u KiB in the SDRAM\n", (unsigned)((_heap_end - _heap_start) >> 10));
        start_app();
        int ret = pyexec_friendly_repl();
        mp_deinit();
        if (ret != PYEXEC_FORCED_EXIT) {
            break;
        }
        mp_printf(&mp_plat_print, "soft reset\n");             // Ctrl-D at the prompt: everything again
    }
    for (;;) { }
}

void gc_collect(void) {
    gc_collect_start();
    gc_helper_collect_regs_and_stack();
    gc_collect_end();
}

mp_lexer_t *mp_lexer_new_from_file(qstr filename) { mp_raise_OSError(MP_ENOENT); }
mp_import_stat_t mp_import_stat(const char *path) { return MP_IMPORT_STAT_NO_EXIST; }
void nlr_jump_fail(void *val) { for (;;) { } }
void NORETURN __fatal_error(const char *msg) { for (;;) { } }

// no file system: open() raises OSError
mp_obj_t mp_builtin_open(size_t n_args, const mp_obj_t *args, mp_map_t *kwargs) { mp_raise_OSError(MP_ENOENT); }
MP_DEFINE_CONST_FUN_OBJ_KW(mp_builtin_open_obj, 1, mp_builtin_open);
