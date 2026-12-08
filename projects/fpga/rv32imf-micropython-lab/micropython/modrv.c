// The "rv" module: the RV32IMF core itself, from the MicroPython prompt.
//
//   counters  rv.cycles(), rv.instret()            the 64-bit mcycle and minstret CSRs
//             rv.bench(f, *args)                   (f(*args), cycles, instructions) of one call
//   M         rv.mul mulh mulhsu mulhu div divu rem remu (a, b)          one instruction each
//   F         rv.fadd fsub fmul fdiv (a, b, rm=7), fsqrt(a, rm=7), fmadd fmsub fnmadd fnmsub (a, b, c, rm=7),
//             fmin fmax fsgnj fsgnjn fsgnjx (a, b), feq flt fle (a, b), fclass(a),
//             fcvt_w_s fcvt_wu_s (x, rm=7), fcvt_s_w fcvt_s_wu (n, rm=7), bits(x) (FMV.X.W), float(n) (FMV.W.X)
//             rv.flags(): the exception flags (NV DZ OF UF NX = 16 8 4 2 1) raised by the last F function above
//             rv.frm([m]), rv.fflags([v]): the rounding-mode and accrued-flags CSRs (read, or write and read the old)
//   memory    rv.peek(addr, size=4), rv.poke(addr, value, size=4), rv.addr(buffer), rv.fun_addr(builtin function)
//   code      rv.exec(code, *args, ret='i', timeout=10000): runs machine code (bytes, up to 16 KiB, data may follow).
//             Integer and buffer arguments go to a0..a7 (a buffer as its address), floats to fa0..fa7. ret: 'i' a0
//             signed, 'u' a0 unsigned, 'l' / 'L' a1:a0 as a signed / unsigned 64-bit integer, 'f' fa0, 'n' None. The code ends with ret
//             (jalr x0, 0(ra)). Ctrl-C stops it; so does the time-out (ms, 0: none). A trap (illegal instruction,
//             misaligned access, ...) raises RuntimeError with the cause and the place.
//             ECALL services (a7): 1 print a0, 2 print fa0, 4 print the string at a0, 11 print the character a0,
//             34 print a0 in hex, 10 end (as ret). EBREAK prints the registers and goes on.
//             rv.stats(): (cycles, instructions) of the last rv.exec, from its first instruction to its return.
#include <stdint.h>
#include <string.h>
#include "py/runtime.h"
#include "py/objint.h"
#include "py/formatfloat.h"
#include "py/mphal.h"
#include <stdio.h>

#define UART_STATUS (*(volatile uint32_t *)0x10000008)
#define UART_RX     (*(volatile uint32_t *)0x1000000c)
#define MTIMECMP_LO (*(volatile uint32_t *)0x02004000)
#define MTIMECMP_HI (*(volatile uint32_t *)0x02004004)
#define SDRAM_BASE  0x80000000u
#define SDRAM_SIZE  (32u << 20)

void board_kept_push(int c);

// ---------------------------------------------------------------------------------------------------- counters

static uint64_t read_cycles(void) {
    uint32_t hi, lo, hi2;
    do {
        __asm__ volatile ("csrr %0, mcycleh\n\tcsrr %1, mcycle\n\tcsrr %2, mcycleh" : "=r" (hi), "=r" (lo), "=r" (hi2));
    } while (hi != hi2);
    return ((uint64_t)hi << 32) | lo;
}

static uint64_t read_instret(void) {
    uint32_t hi, lo, hi2;
    do {
        __asm__ volatile ("csrr %0, minstreth\n\tcsrr %1, minstret\n\tcsrr %2, minstreth" : "=r" (hi), "=r" (lo), "=r" (hi2));
    } while (hi != hi2);
    return ((uint64_t)hi << 32) | lo;
}

static mp_obj_t rv_cycles(void) { return mp_obj_new_int_from_ull(read_cycles()); }
static MP_DEFINE_CONST_FUN_OBJ_0(rv_cycles_obj, rv_cycles);

static mp_obj_t rv_instret(void) { return mp_obj_new_int_from_ull(read_instret()); }
static MP_DEFINE_CONST_FUN_OBJ_0(rv_instret_obj, rv_instret);

// bench(f, *args): (result, cycles, instructions) of f(*args), the call itself included
static mp_obj_t rv_bench(size_t n_args, const mp_obj_t *args) {
    uint64_t c0 = read_cycles(), i0 = read_instret();
    mp_obj_t r = mp_call_function_n_kw(args[0], n_args - 1, 0, args + 1);
    uint64_t c1 = read_cycles(), i1 = read_instret();
    mp_obj_t t[3] = { r, mp_obj_new_int_from_ull(c1 - c0), mp_obj_new_int_from_ull(i1 - i0) };
    return mp_obj_new_tuple(3, t);
}
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(rv_bench_obj, 1, 9, rv_bench);

// ---------------------------------------------------------------------------------------------------- M

static uint32_t u32(mp_obj_t o) { return (uint32_t)mp_obj_int_get_truncated(o); }   // -2^31 .. 2^32-1 (mod 2^32)
static mp_obj_t sres(uint32_t v) { return mp_obj_new_int((int32_t)v); }
static mp_obj_t ures(uint32_t v) { return mp_obj_new_int_from_uint(v); }

#define MOP(name, signed_result) \
    static mp_obj_t rv_##name(mp_obj_t a, mp_obj_t b) { \
        uint32_t r, x = u32(a), y = u32(b); \
        __asm__ volatile (#name " %0, %1, %2" : "=r" (r) : "r" (x), "r" (y)); \
        return signed_result ? sres(r) : ures(r); \
    } \
    static MP_DEFINE_CONST_FUN_OBJ_2(rv_##name##_obj, rv_##name);
MOP(mul, 1)
MOP(mulh, 1)
MOP(mulhsu, 1)
MOP(mulhu, 0)
MOP(div, 1)
MOP(divu, 0)
MOP(rem, 1)
MOP(remu, 0)

// ---------------------------------------------------------------------------------------------------- F

static uint32_t last_flags;

static uint32_t get_frm(void) { uint32_t v; __asm__ volatile ("frrm %0" : "=r" (v)); return v; }
static void set_frm(uint32_t v) { __asm__ volatile ("fsrm %0" : : "r" (v)); }

// the rounding mode for one instruction: 0 RNE, 1 RTZ, 2 RDN, 3 RUP, 4 RMM, 7 the frm CSR (the instructions are
// run with the dynamic mode, frm set for the time of the instruction: the same as the static mode)
static uint32_t enter_rm(size_t n_args, const mp_obj_t *args, size_t at) {
    uint32_t old = get_frm();
    if (n_args > at) {
        mp_int_t rm = mp_obj_get_int(args[at]);
        if (!(rm >= 0 && rm <= 4) && rm != 7) {
            mp_raise_ValueError(MP_ERROR_TEXT("rm: 0 RNE, 1 RTZ, 2 RDN, 3 RUP, 4 RMM, 7 frm"));
        }
        if (rm != 7) set_frm(rm);
    }
    return old;
}

static float fl(mp_obj_t o) { return mp_obj_get_float(o); }
static mp_obj_t fres(float f) { return mp_obj_new_float(f); }

// One FP instruction between "clear the flags" and "read the flags", in one asm statement (nothing moves between).
#define FOP2(name, insn) \
    static mp_obj_t rv_##name(size_t n_args, const mp_obj_t *args) { \
        float a = fl(args[0]), b = fl(args[1]), r; uint32_t f; \
        uint32_t old = enter_rm(n_args, args, 2); \
        __asm__ volatile ("fsflags zero\n\t" insn " %0, %2, %3\n\tfrflags %1" : "=&f" (r), "=&r" (f) : "f" (a), "f" (b)); \
        set_frm(old); last_flags = f; return fres(r); \
    } \
    static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(rv_##name##_obj, 2, 3, rv_##name);
FOP2(fadd, "fadd.s")
FOP2(fsub, "fsub.s")
FOP2(fmul, "fmul.s")
FOP2(fdiv, "fdiv.s")

#define FOP3(name, insn) \
    static mp_obj_t rv_##name(size_t n_args, const mp_obj_t *args) { \
        float a = fl(args[0]), b = fl(args[1]), c = fl(args[2]), r; uint32_t f; \
        uint32_t old = enter_rm(n_args, args, 3); \
        __asm__ volatile ("fsflags zero\n\t" insn " %0, %2, %3, %4\n\tfrflags %1" : "=&f" (r), "=&r" (f) : "f" (a), "f" (b), "f" (c)); \
        set_frm(old); last_flags = f; return fres(r); \
    } \
    static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(rv_##name##_obj, 3, 4, rv_##name);
FOP3(fmadd, "fmadd.s")
FOP3(fmsub, "fmsub.s")
FOP3(fnmadd, "fnmadd.s")
FOP3(fnmsub, "fnmsub.s")

static mp_obj_t rv_fsqrt(size_t n_args, const mp_obj_t *args) {
    float a = fl(args[0]), r; uint32_t f;
    uint32_t old = enter_rm(n_args, args, 1);
    __asm__ volatile ("fsflags zero\n\tfsqrt.s %0, %2\n\tfrflags %1" : "=&f" (r), "=&r" (f) : "f" (a));
    set_frm(old); last_flags = f; return fres(r);
}
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(rv_fsqrt_obj, 1, 2, rv_fsqrt);

// no rounding: min, max, sign injection
#define FOPN(name, insn) \
    static mp_obj_t rv_##name(mp_obj_t ao, mp_obj_t bo) { \
        float a = fl(ao), b = fl(bo), r; uint32_t f; \
        __asm__ volatile ("fsflags zero\n\t" insn " %0, %2, %3\n\tfrflags %1" : "=&f" (r), "=&r" (f) : "f" (a), "f" (b)); \
        last_flags = f; return fres(r); \
    } \
    static MP_DEFINE_CONST_FUN_OBJ_2(rv_##name##_obj, rv_##name);
FOPN(fmin, "fmin.s")
FOPN(fmax, "fmax.s")
FOPN(fsgnj, "fsgnj.s")
FOPN(fsgnjn, "fsgnjn.s")
FOPN(fsgnjx, "fsgnjx.s")

// comparisons: a bool
#define FCMP(name, insn) \
    static mp_obj_t rv_##name(mp_obj_t ao, mp_obj_t bo) { \
        float a = fl(ao), b = fl(bo); uint32_t r, f; \
        __asm__ volatile ("fsflags zero\n\t" insn " %0, %2, %3\n\tfrflags %1" : "=&r" (r), "=&r" (f) : "f" (a), "f" (b)); \
        last_flags = f; return mp_obj_new_bool(r); \
    } \
    static MP_DEFINE_CONST_FUN_OBJ_2(rv_##name##_obj, rv_##name);
FCMP(feq, "feq.s")
FCMP(flt, "flt.s")
FCMP(fle, "fle.s")

static mp_obj_t rv_fclass(mp_obj_t ao) {
    float a = fl(ao); uint32_t r;
    __asm__ volatile ("fclass.s %0, %1" : "=r" (r) : "f" (a));
    return MP_OBJ_NEW_SMALL_INT(r);
}
static MP_DEFINE_CONST_FUN_OBJ_1(rv_fclass_obj, rv_fclass);

static mp_obj_t rv_fcvt_w_s(size_t n_args, const mp_obj_t *args) {
    float a = fl(args[0]); uint32_t r, f;
    uint32_t old = enter_rm(n_args, args, 1);
    __asm__ volatile ("fsflags zero\n\tfcvt.w.s %0, %2, dyn\n\tfrflags %1" : "=&r" (r), "=&r" (f) : "f" (a));
    set_frm(old); last_flags = f; return sres(r);
}
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(rv_fcvt_w_s_obj, 1, 2, rv_fcvt_w_s);

static mp_obj_t rv_fcvt_wu_s(size_t n_args, const mp_obj_t *args) {
    float a = fl(args[0]); uint32_t r, f;
    uint32_t old = enter_rm(n_args, args, 1);
    __asm__ volatile ("fsflags zero\n\tfcvt.wu.s %0, %2, dyn\n\tfrflags %1" : "=&r" (r), "=&r" (f) : "f" (a));
    set_frm(old); last_flags = f; return ures(r);
}
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(rv_fcvt_wu_s_obj, 1, 2, rv_fcvt_wu_s);

static mp_obj_t rv_fcvt_s_w(size_t n_args, const mp_obj_t *args) {
    uint32_t a = u32(args[0]), f; float r;
    uint32_t old = enter_rm(n_args, args, 1);
    __asm__ volatile ("fsflags zero\n\tfcvt.s.w %0, %2, dyn\n\tfrflags %1" : "=&f" (r), "=&r" (f) : "r" (a));
    set_frm(old); last_flags = f; return fres(r);
}
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(rv_fcvt_s_w_obj, 1, 2, rv_fcvt_s_w);

static mp_obj_t rv_fcvt_s_wu(size_t n_args, const mp_obj_t *args) {
    uint32_t a = u32(args[0]), f; float r;
    uint32_t old = enter_rm(n_args, args, 1);
    __asm__ volatile ("fsflags zero\n\tfcvt.s.wu %0, %2, dyn\n\tfrflags %1" : "=&f" (r), "=&r" (f) : "r" (a));
    set_frm(old); last_flags = f; return fres(r);
}
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(rv_fcvt_s_wu_obj, 1, 2, rv_fcvt_s_wu);

static mp_obj_t rv_bits(mp_obj_t ao) {
    float a = fl(ao); uint32_t r;
    __asm__ volatile ("fmv.x.w %0, %1" : "=r" (r) : "f" (a));
    return ures(r);
}
static MP_DEFINE_CONST_FUN_OBJ_1(rv_bits_obj, rv_bits);

static mp_obj_t rv_float(mp_obj_t ao) {
    uint32_t a = u32(ao); float r;
    __asm__ volatile ("fmv.w.x %0, %1" : "=f" (r) : "r" (a));
    return fres(r);
}
static MP_DEFINE_CONST_FUN_OBJ_1(rv_float_obj, rv_float);

static mp_obj_t rv_flags(void) { return MP_OBJ_NEW_SMALL_INT(last_flags); }
static MP_DEFINE_CONST_FUN_OBJ_0(rv_flags_obj, rv_flags);

static mp_obj_t rv_frm(size_t n_args, const mp_obj_t *args) {
    uint32_t old = get_frm();
    if (n_args) {
        mp_int_t m = mp_obj_get_int(args[0]);
        if (m < 0 || m > 4) mp_raise_ValueError(MP_ERROR_TEXT("frm: 0 RNE, 1 RTZ, 2 RDN, 3 RUP, 4 RMM"));
        set_frm(m);
    }
    return MP_OBJ_NEW_SMALL_INT(old);
}
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(rv_frm_obj, 0, 1, rv_frm);

static mp_obj_t rv_fflags(size_t n_args, const mp_obj_t *args) {
    uint32_t old;
    __asm__ volatile ("frflags %0" : "=r" (old));
    if (n_args) {
        uint32_t v = mp_obj_get_int(args[0]) & 31;
        __asm__ volatile ("fsflags %0" : : "r" (v));
    }
    return MP_OBJ_NEW_SMALL_INT(old);
}
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(rv_fflags_obj, 0, 1, rv_fflags);

// ---------------------------------------------------------------------------------------------------- memory

static uint32_t check_addr(mp_obj_t a, mp_int_t size) {
    uint32_t addr = u32(a);
    if (size != 1 && size != 2 && size != 4) mp_raise_ValueError(MP_ERROR_TEXT("size: 1, 2 or 4"));
    if (addr & (size - 1)) mp_raise_ValueError(MP_ERROR_TEXT("address not aligned (the core would trap)"));
    return addr;
}

static mp_obj_t rv_peek(size_t n_args, const mp_obj_t *args) {
    mp_int_t size = n_args > 1 ? mp_obj_get_int(args[1]) : 4;
    uint32_t a = check_addr(args[0], size);
    uint32_t v = size == 4 ? *(volatile uint32_t *)a : size == 2 ? *(volatile uint16_t *)a : *(volatile uint8_t *)a;
    return ures(v);
}
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(rv_peek_obj, 1, 2, rv_peek);

static mp_obj_t rv_poke(size_t n_args, const mp_obj_t *args) {
    mp_int_t size = n_args > 2 ? mp_obj_get_int(args[2]) : 4;
    uint32_t a = check_addr(args[0], size), v = u32(args[1]);
    if (size == 4) *(volatile uint32_t *)a = v;
    else if (size == 2) *(volatile uint16_t *)a = v;
    else *(volatile uint8_t *)a = v;
    return mp_const_none;
}
static MP_DEFINE_CONST_FUN_OBJ_VAR_BETWEEN(rv_poke_obj, 2, 3, rv_poke);

static mp_obj_t rv_addr(mp_obj_t buf) {
    mp_buffer_info_t b;
    mp_get_buffer_raise(buf, &b, MP_BUFFER_READ);
    return ures((uint32_t)b.buf);
}
static MP_DEFINE_CONST_FUN_OBJ_1(rv_addr_obj, rv_addr);

// fun_addr(f): the address of the C function behind a built-in function (rv.fsqrt, len, ...): for asm.dis_at
static mp_obj_t rv_fun_addr(mp_obj_t f) {
    const mp_obj_type_t *t = mp_obj_get_type(f);
    if (t == &mp_type_fun_builtin_0 || t == &mp_type_fun_builtin_1 || t == &mp_type_fun_builtin_2 ||
        t == &mp_type_fun_builtin_3) {
        return ures((uint32_t)((const mp_obj_fun_builtin_fixed_t *)MP_OBJ_TO_PTR(f))->fun._0);
    }
    if (t == &mp_type_fun_builtin_var) {
        return ures((uint32_t)((const mp_obj_fun_builtin_var_t *)MP_OBJ_TO_PTR(f))->fun.var);
    }
    mp_raise_TypeError(MP_ERROR_TEXT("a built-in function (written in C)"));
}
static MP_DEFINE_CONST_FUN_OBJ_1(rv_fun_addr_obj, rv_fun_addr);

// ---------------------------------------------------------------------------------------------------- exec

typedef struct { uint32_t x[8]; float f[8]; } rv_args_t;
typedef struct { uint32_t x[32]; uint32_t f[32]; uint32_t fcsr, pc, cause, tval; } rv_frame_t;
extern rv_frame_t rv_frame;
int rv_call(void *code, rv_args_t *args);
void rv_icache_flush(void);

#define CODE_MAX 16384
static uint32_t code_buf[CODE_MAX / 4] __attribute__((aligned(16)));
static uint32_t code_len;

enum { STOP_NONE, STOP_TRAP, STOP_TIMEOUT, STOP_CTRL_C, STOP_EXIT };
static volatile int rv_stop;
static uint64_t deadline;                   // mtime (µs) of the time-out, 0: none
static uint64_t last_cycles, last_instret;

static uint64_t mtime64(void) {
    uint32_t hi, lo;
    do {
        hi = *(volatile uint32_t *)0x0200bffc;
        lo = *(volatile uint32_t *)0x0200bff8;
    } while (hi != *(volatile uint32_t *)0x0200bffc);
    return ((uint64_t)hi << 32) | lo;
}

static void set_timer(uint64_t t) {
    MTIMECMP_HI = 0xffffffff;
    MTIMECMP_LO = (uint32_t)t;
    MTIMECMP_HI = (uint32_t)(t >> 32);
}

static const char *const reg_names[32] = {
    "zero", "ra", "sp", "gp", "tp", "t0", "t1", "t2", "s0", "s1", "a0", "a1", "a2", "a3", "a4", "a5",
    "a6", "a7", "s2", "s3", "s4", "s5", "s6", "s7", "s8", "s9", "s10", "s11", "t3", "t4", "t5", "t6",
};
static const char *const freg_names[32] = {
    "ft0", "ft1", "ft2", "ft3", "ft4", "ft5", "ft6", "ft7", "fs0", "fs1", "fa0", "fa1", "fa2", "fa3", "fa4", "fa5",
    "fa6", "fa7", "fs2", "fs3", "fs4", "fs5", "fs6", "fs7", "fs8", "fs9", "fs10", "fs11", "ft8", "ft9", "ft10", "ft11",
};

static void print_float_bits(uint32_t bits) {
    union { uint32_t u; float f; } v = { bits };
    char buf[24];
    mp_format_float(v.f, buf, sizeof(buf), 'g', 7, '\0');
    mp_printf(&mp_plat_print, "%s", buf);
}

static uint32_t code_off(uint32_t pc) { return pc - (uint32_t)code_buf; }
static int in_code(uint32_t pc) { return code_off(pc) < code_len; }

// EBREAK: the registers (those not zero), then the code goes on
static void dump_regs(rv_frame_t *fr) {
    if (in_code(fr->pc)) mp_printf(&mp_plat_print, "ebreak at code+0x%x:", (unsigned)code_off(fr->pc));
    else mp_printf(&mp_plat_print, "ebreak at 0x%08x:", (unsigned)fr->pc);
    int n = 0;
    for (int i = 1; i < 32; i++) {
        if (i == 1 || i == 2 || fr->x[i] == 0) continue;            // (ra and sp: rv.exec's own)
        mp_printf(&mp_plat_print, "%s%s=%d", n++ % 6 ? "  " : "\n  ", reg_names[i], (int)fr->x[i]);
        if (fr->x[i] > 9 && fr->x[i] < 0xfffffff7u) mp_printf(&mp_plat_print, "(0x%x)", (unsigned)fr->x[i]);
    }
    n = 0;
    for (int i = 0; i < 32; i++) {
        if (fr->f[i] == 0) continue;
        mp_printf(&mp_plat_print, "%s%s=", n++ % 6 ? "  " : "\n  ", freg_names[i]);
        print_float_bits(fr->f[i]);
    }
    mp_printf(&mp_plat_print, "\n  fflags=0x%02x frm=%d\n", (unsigned)(fr->fcsr & 31), (unsigned)((fr->fcsr >> 5) & 7));
}

// The trap handler's C part (start.S rv_trap), on the C stack, interrupts off. 0: go on at fr->pc; 1: end rv.exec.
int rv_trap_c(rv_frame_t *fr) {
    if (fr->cause == 0x80000007u) {                                   // the timer tick, every 10 ms
        while (UART_STATUS & 2) {
            uint32_t c = UART_RX & 0xff;
            if (c == 3) { rv_stop = STOP_CTRL_C; return 1; }
            board_kept_push(c);
        }
        uint64_t now = mtime64();
        if (deadline && now >= deadline) { rv_stop = STOP_TIMEOUT; return 1; }
        set_timer(now + 10000);
        return 0;
    }
    if (fr->cause == 11) {                                            // ECALL from machine mode: a service
        uint32_t a0 = fr->x[10];
        switch (fr->x[17]) {
            case 1: mp_printf(&mp_plat_print, "%d", (int)a0); break;
            case 2: print_float_bits(fr->f[10]); break;
            case 4:
                for (uint32_t k = 0; k < 4096 && a0 - SDRAM_BASE < SDRAM_SIZE; k++, a0++) {
                    char ch = *(const char *)a0;
                    if (!ch) break;
                    mp_hal_stdout_tx_strn(&ch, 1);
                }
                break;
            case 11: { char ch = a0; mp_hal_stdout_tx_strn(&ch, 1); break; }
            case 34: mp_printf(&mp_plat_print, "0x%08x", (unsigned)a0); break;
            case 10: rv_stop = STOP_EXIT; return 1;
            default: rv_stop = STOP_TRAP; return 1;
        }
        fr->pc += 4;
        return 0;
    }
    if (fr->cause == 3) {                                             // EBREAK
        dump_regs(fr);
        fr->pc += 4;
        return 0;
    }
    rv_stop = STOP_TRAP;
    return 1;
}

static const char *cause_text(uint32_t c) {
    switch (c) {
        case 0: return "instruction address misaligned";
        case 1: return "instruction access fault";
        case 2: return "illegal instruction";
        case 4: return "load address misaligned";
        case 5: return "load access fault";
        case 6: return "store address misaligned";
        case 7: return "store access fault";
        case 11: return "ecall with an unknown service (a7)";
        default: return "trap";
    }
}

static mp_obj_t rv_exec(size_t n_args, const mp_obj_t *pos, mp_map_t *kw) {
    enum { ARG_ret, ARG_timeout };
    static const mp_arg_t allowed[] = {
        { MP_QSTR_ret, MP_ARG_KW_ONLY | MP_ARG_OBJ, { .u_rom_obj = MP_ROM_QSTR(MP_QSTR_i) } },
        { MP_QSTR_timeout, MP_ARG_KW_ONLY | MP_ARG_INT, { .u_int = 10000 } },
    };
    mp_arg_val_t kv[2];
    mp_arg_parse_all(0, NULL, kw, 2, allowed, kv);
    const char *ret = mp_obj_str_get_str(kv[ARG_ret].u_obj);

    mp_buffer_info_t b;
    mp_get_buffer_raise(pos[0], &b, MP_BUFFER_READ);
    if (b.len == 0 || b.len > CODE_MAX) {
        mp_raise_ValueError(MP_ERROR_TEXT("code: 1 to 16384 bytes"));
    }
    rv_args_t a;
    memset(&a, 0, sizeof(a));
    size_t nx = 0, nf = 0;
    for (size_t i = 1; i < n_args; i++) {
        mp_obj_t o = pos[i];
        mp_buffer_info_t ab;
        if (mp_obj_is_float(o)) {
            if (nf == 8) mp_raise_ValueError(MP_ERROR_TEXT("more than 8 float arguments"));
            a.f[nf++] = mp_obj_get_float(o);
        } else {
            if (nx == 8) mp_raise_ValueError(MP_ERROR_TEXT("more than 8 integer arguments"));
            if (mp_obj_is_int(o) || mp_obj_is_bool(o)) a.x[nx++] = u32(o);
            else if (mp_get_buffer(o, &ab, MP_BUFFER_READ)) a.x[nx++] = (uint32_t)ab.buf;
            else mp_raise_TypeError(MP_ERROR_TEXT("arguments: int, float or a buffer"));
        }
    }
    memcpy(code_buf, b.buf, b.len);
    code_len = b.len;
    rv_icache_flush();                       // the new code from the SDRAM, not old lines from the instruction cache

    rv_stop = STOP_NONE;
    uint64_t now = mtime64();
    deadline = kv[ARG_timeout].u_int > 0 ? now + (uint64_t)kv[ARG_timeout].u_int * 1000 : 0;
    set_timer(now + 10000);
    uint64_t c0 = read_cycles(), i0 = read_instret();
    int r = rv_call(code_buf, &a);
    last_cycles = read_cycles() - c0;
    last_instret = read_instret() - i0;
    set_timer(~0ull);

    if (r) {
        rv_frame_t *fr = &rv_frame;
        if (rv_stop == STOP_EXIT) {
            a.x[0] = fr->x[10];
            a.x[1] = fr->x[11];
            union { uint32_t u; float f; } v = { fr->f[10] };
            a.f[0] = v.f;
        } else if (rv_stop == STOP_CTRL_C) {
            mp_raise_type(&mp_type_KeyboardInterrupt);
        } else {
            char where[40];
            if (in_code(fr->pc)) snprintf(where, sizeof(where), "code+0x%x", (unsigned)code_off(fr->pc));
            else snprintf(where, sizeof(where), "0x%08x", (unsigned)fr->pc);
            if (rv_stop == STOP_TIMEOUT) {
                mp_raise_msg_varg(&mp_type_RuntimeError, MP_ERROR_TEXT("time-out after %d ms, at %s"),
                    (int)kv[ARG_timeout].u_int, where);
            }
            mp_raise_msg_varg(&mp_type_RuntimeError, MP_ERROR_TEXT("%s at %s (mcause %d, mtval 0x%08x)"),
                cause_text(fr->cause), where, (int)fr->cause, (unsigned)fr->tval);
        }
    }
    switch (ret[0]) {
        case 'u': return ures(a.x[0]);
        case 'l': return mp_obj_new_int_from_ll((int64_t)(((uint64_t)a.x[1] << 32) | a.x[0]));
        case 'L': return mp_obj_new_int_from_ull(((uint64_t)a.x[1] << 32) | a.x[0]);
        case 'f': return fres(a.f[0]);
        case 'n': return mp_const_none;
        default: return sres(a.x[0]);
    }
}
static MP_DEFINE_CONST_FUN_OBJ_KW(rv_exec_obj, 1, rv_exec);

static mp_obj_t rv_stats(void) {
    mp_obj_t t[2] = { mp_obj_new_int_from_ull(last_cycles), mp_obj_new_int_from_ull(last_instret) };
    return mp_obj_new_tuple(2, t);
}
static MP_DEFINE_CONST_FUN_OBJ_0(rv_stats_obj, rv_stats);

static mp_obj_t rv_code_addr(void) { return ures((uint32_t)code_buf); }
static MP_DEFINE_CONST_FUN_OBJ_0(rv_code_addr_obj, rv_code_addr);

// ---------------------------------------------------------------------------------------------------- module

#define F(n) { MP_ROM_QSTR(MP_QSTR_##n), MP_ROM_PTR(&rv_##n##_obj) }
static const mp_rom_map_elem_t rv_globals_table[] = {
    { MP_ROM_QSTR(MP_QSTR___name__), MP_ROM_QSTR(MP_QSTR_rv) },
    F(cycles), F(instret), F(bench),
    F(mul), F(mulh), F(mulhsu), F(mulhu), F(div), F(divu), F(rem), F(remu),
    F(fadd), F(fsub), F(fmul), F(fdiv), F(fsqrt), F(fmadd), F(fmsub), F(fnmadd), F(fnmsub),
    F(fmin), F(fmax), F(fsgnj), F(fsgnjn), F(fsgnjx), F(feq), F(flt), F(fle), F(fclass),
    F(fcvt_w_s), F(fcvt_wu_s), F(fcvt_s_w), F(fcvt_s_wu), F(bits), F(float),
    F(flags), F(frm), F(fflags),
    F(peek), F(poke), F(addr), F(fun_addr),
    F(exec), F(stats), F(code_addr),
};
static MP_DEFINE_CONST_DICT(rv_globals, rv_globals_table);

const mp_obj_module_t rv_module = {
    .base = { &mp_type_module },
    .globals = (mp_obj_dict_t *)&rv_globals,
};
MP_REGISTER_MODULE(MP_QSTR_rv, rv_module);
