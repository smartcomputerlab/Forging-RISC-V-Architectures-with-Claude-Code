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
#include "lora_py.h"                                   // const char lora_py[]: lora.py, the SX1278 driver

extern uint8_t _heap_start[], _heap_end[], _stack_top[], _stack_bottom[];

const char icesugar_help_text[] =
    "MicroPython on the RV32IMF core (Chisel) on the iCESugar-Pro, from the SDRAM.\n"
    "  app.run()          the station: T, RH, light every 10 s, LCD, here and encrypted by LoRa (Ctrl-C stops it)\n"
    "  app.read()         the SHT40: (T, RH); app.read_lux(): the MAX44009 (GY-49): lux\n"
    "  app.packet(n, lux, t, rh)  the 32-byte LoRa packet (struct '<i16s3f', AES-128 ECB); app.unpack(packet)\n"
    "  cryptolib.aes(key, 1).encrypt(data) / .decrypt(data)   AES-128 (mode 1 ECB, 2 CBC with an IV)\n"
    "  lora.begin()       reset and set up the SX1278 (P2); lora.send('text'): one packet, at most 64 bytes\n"
    "  lora.read(reg), lora.write(reg, v), board.lora_xfer(b'..'), board.lora_dio0(), board.lora_reset(on)\n"
    "  board.led(c)       RGB LED, bits 2:0 = blue, green, red\n"
    "  board.lcd_text(x, y, 'text', scale, fg, bg), board.lcd_fill(x, y, w, h, colour)  (160 x 80, RGB565)\n"
    "  board.i2c_write(addr, b'..'), board.i2c_read(addr, n), board.sleep_ms(n), board.ticks_ms()\n"
    "  Ctrl-D: soft reset (the application starts again)\n";

// A built-in Python source becomes a module (compiled at start-up from its source, kept in the image); it is
// registered as imported, so "import name" finds it.
static mp_obj_t load_module(qstr name, const char *text) {
    mp_lexer_t *lex = mp_lexer_new_from_str_len(name, text, strlen(text), 0);
    mp_obj_t mod = mp_obj_new_module(name);
    mp_obj_dict_t *globals = mp_obj_module_get_globals(mod);
    qstr src = lex->source_name;
    mp_obj_dict_t *old = mp_globals_get(), *oldl = mp_locals_get();
    mp_globals_set(globals);                                  // module code: globals and locals = the module's dict
    mp_locals_set(globals);
    mp_parse_tree_t pt = mp_parse(lex, MP_PARSE_FILE_INPUT);
    mp_obj_t f = mp_compile(&pt, src, false);
    mp_call_function_0(f);
    mp_globals_set(old);
    mp_locals_set(oldl);
    return mod;
}

// lora.py becomes the module "lora", app.py the module "app"; "app", "lora" and "board" are put in the REPL's
// namespace; then app.run() starts. Errors and Ctrl-C end up in the REPL.
static void start_app(void) {
    nlr_buf_t nlr;
    if (nlr_push(&nlr) == 0) {
        mp_store_global(MP_QSTR_lora, load_module(MP_QSTR_lora, lora_py));
        mp_obj_t mod = load_module(MP_QSTR_app, app_py);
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
