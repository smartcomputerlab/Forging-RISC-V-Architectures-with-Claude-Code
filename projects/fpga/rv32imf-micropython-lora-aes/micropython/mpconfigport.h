// MicroPython on the RV32IMF core (Chisel, 5-stage pipeline, FPU) on the iCESugar-Pro, running from the SDRAM.
#include <stdint.h>

#define MICROPY_CONFIG_ROM_LEVEL          (MICROPY_CONFIG_ROM_LEVEL_CORE_FEATURES)

#define MICROPY_ENABLE_COMPILER           (1)
#define MICROPY_ENABLE_GC                 (1)
#define MICROPY_HELPER_REPL               (1)
#define MICROPY_REPL_AUTO_INDENT          (1)
#define MICROPY_REPL_EMACS_KEYS           (0)
#define MICROPY_ENABLE_EXTERNAL_IMPORT    (0)
#define MICROPY_ALLOC_PATH_MAX            (64)
#define MICROPY_ALLOC_PARSE_CHUNK_INIT    (32)
#define MICROPY_FLOAT_IMPL                (MICROPY_FLOAT_IMPL_FLOAT)    // single precision, on the core's FPU
#define MICROPY_PY_BUILTINS_FLOAT         (1)
#define MICROPY_PY_BUILTINS_COMPLEX       (0)
#define MICROPY_LONGINT_IMPL              (MICROPY_LONGINT_IMPL_NONE)   // integers up to 2^30
#define MICROPY_ERROR_REPORTING           (MICROPY_ERROR_REPORTING_TERSE)
#define MICROPY_KBD_EXCEPTION             (1)                           // Ctrl-C (checked by board.sleep_ms)
#define MICROPY_USE_INTERNAL_PRINTF       (1)
#define MICROPY_PY_MATH                   (1)
#define MICROPY_PY_GC                     (1)
#define MICROPY_PY_MICROPYTHON            (1)
#define MICROPY_PY_MICROPYTHON_MEM_INFO   (1)
#define MICROPY_PY_SYS                    (1)
#define MICROPY_PY_STRUCT                 (1)    // struct.pack: the LoRa packet ("<i16s3f")
#define MICROPY_FLOAT_USE_NATIVE_FLT16    (0)    // struct "e" (half float) in software: no _Float16 helpers here
#define MICROPY_PY_BUILTINS_BYTEARRAY     (1)
#define MICROPY_PY_BUILTINS_STR_OP_MODULO (1)
#define MICROPY_PY_BUILTINS_HELP          (1)
#define MICROPY_PY_BUILTINS_HELP_TEXT     icesugar_help_text
#define MICROPY_PY_BUILTINS_INPUT         (1)

typedef intptr_t mp_int_t;
typedef uintptr_t mp_uint_t;
typedef long mp_off_t;

#include <alloca.h>

#define MICROPY_HW_BOARD_NAME "iCESugar-Pro"
#define MICROPY_HW_MCU_NAME   "RV32IMF (Chisel, 5-stage pipeline, FPU)"

#define MP_STATE_PORT MP_STATE_VM
extern const char icesugar_help_text[];
