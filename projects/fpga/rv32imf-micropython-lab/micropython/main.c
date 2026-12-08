// MicroPython on the iCESugar-Pro: the REPL lab. Start-up, the built-in modules lab and asm, then the REPL.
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
#include "py/reader.h"
#include "lab_py.h"                                    // lab and asm as bytecode (made by the Makefile)

extern uint8_t _heap_start[], _heap_end[], _stack_top[], _stack_bottom[];

const char icesugar_help_text[] =
    "MicroPython on the RV32IMF core (Chisel, 5-stage pipeline, FPU) of the iCESugar-Pro: the REPL lab.\n"
    "  rv      the core: rv.cycles(), rv.instret(), rv.bench(f, *args); one instruction each: rv.mul, mulh, mulhsu,\n"
    "          mulhu, div, divu, rem, remu, fadd, fsub, fmul, fdiv, fsqrt, fmadd, fmsub, fnmadd, fnmsub, fmin, fmax,\n"
    "          fsgnj, fsgnjn, fsgnjx, feq, flt, fle, fclass, fcvt_w_s, fcvt_wu_s, fcvt_s_w, fcvt_s_wu, bits, float;\n"
    "          rv.flags(), rv.frm([m]), rv.fflags([v]); rv.peek, rv.poke, rv.addr; rv.exec(code, *args, ret='i')\n"
    "  import asm   an RV32IMF assembler and disassembler: asm.run('li a0, 42'), asm.asm(src), asm.dis(code)\n"
    "  import lab   the examples: lab.demo() lists them\n"
    "  board   board.led(c), board.lcd_init(), board.lcd_fill(x, y, w, h, c), board.lcd_text(x, y, s, scale, fg, bg),\n"
    "          board.lcd_blit(x, y, w, h, rgb565_buffer),\n"
    "          board.sleep_ms(n), board.ticks_ms(), board.ticks_us()\n"
    "  Integers: any size. Floats: single precision, on the FPU. Ctrl-C stops any loop; Ctrl-D: soft reset.\n";

// The built-in Python modules: lab.py and asm.py, compiled to bytecode on the PC (mpy-cross), kept in the image.
// "import lab" finds "lab.mpy" here (mp_import_stat) and loads the bytecode (mp_reader_new_file).
static const struct { const char *name; const unsigned char *data; const unsigned int *len; } builtin_mpy[] = {
    { "lab.mpy", lab_mpy, &lab_mpy_len },
    { "asm.mpy", asm_mpy, &asm_mpy_len },
};

static int builtin_find(const char *path) {
    for (size_t i = 0; i < MP_ARRAY_SIZE(builtin_mpy); i++) {
        if (strcmp(path, builtin_mpy[i].name) == 0) {
            return i;
        }
    }
    return -1;
}

mp_import_stat_t mp_import_stat(const char *path) {
    return builtin_find(path) >= 0 ? MP_IMPORT_STAT_FILE : MP_IMPORT_STAT_NO_EXIST;
}

void mp_reader_new_file(mp_reader_t *reader, qstr filename) {
    int i = builtin_find(qstr_str(filename));
    if (i < 0) {
        mp_raise_OSError(MP_ENOENT);
    }
    mp_reader_new_mem(reader, builtin_mpy[i].data, *builtin_mpy[i].len, 0);
}

mp_lexer_t *mp_lexer_new_from_file(qstr filename) {
    mp_raise_OSError(MP_ENOENT);
}

// "rv" and "board" are in the REPL's namespace from the start
static void start(void) {
    nlr_buf_t nlr;
    if (nlr_push(&nlr) == 0) {
        mp_store_global(MP_QSTR_rv, mp_import_name(MP_QSTR_rv, mp_const_none, MP_OBJ_NEW_SMALL_INT(0)));
        mp_store_global(MP_QSTR_board, mp_import_name(MP_QSTR_board, mp_const_none, MP_OBJ_NEW_SMALL_INT(0)));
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
        __asm__ volatile ("fscsr zero");                       // round to nearest, no flags
        mp_printf(&mp_plat_print, "RV32IMF REPL lab: help() for the modules rv, asm, lab and board; import lab; lab.demo()\n");
        start();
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

void nlr_jump_fail(void *val) { for (;;) { } }
void NORETURN __fatal_error(const char *msg) { for (;;) { } }

// no file system: open() raises OSError
mp_obj_t mp_builtin_open(size_t n_args, const mp_obj_t *args, mp_map_t *kwargs) { mp_raise_OSError(MP_ENOENT); }
MP_DEFINE_CONST_FUN_OBJ_KW(mp_builtin_open_obj, 1, mp_builtin_open);
