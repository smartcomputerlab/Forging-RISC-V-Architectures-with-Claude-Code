/* FreeRTOS chip-specific extension for this RV32IMF core: the SiFive-style CLINT (mtime / mtimecmp), and the
 * floating-point context. Every task switch saves f0..f31 and fcsr on the task's stack and restores them, so that
 * several tasks may use floating point (here the worker computes the throw in single precision).
 *
 * The port calls portasmSAVE_ADDITIONAL_REGISTERS after it has pushed the integer context, and stores mepc at 0(sp)
 * afterwards: the area reserved here keeps word 0 for that. Words 1..32: f0..f31; word 33: fcsr. 34 words (an even
 * number, as the port asks for). pxPortInitialiseStack fills the area of a new task with zeros: all f registers
 * +0.0, fcsr 0 (round to nearest, no flags). Interrupt handlers (the tick) use no floating point. */
#ifndef __FREERTOS_RISC_V_EXTENSIONS_H__
#define __FREERTOS_RISC_V_EXTENSIONS_H__

#define portasmHAS_SIFIVE_CLINT           1
#define portasmHAS_MTIME                  1
#define portasmADDITIONAL_CONTEXT_SIZE    34

.macro portasmSAVE_ADDITIONAL_REGISTERS
    addi sp, sp, -( portasmADDITIONAL_CONTEXT_SIZE * portWORD_SIZE )
    fsw f0, 1 * portWORD_SIZE( sp )
    fsw f1, 2 * portWORD_SIZE( sp )
    fsw f2, 3 * portWORD_SIZE( sp )
    fsw f3, 4 * portWORD_SIZE( sp )
    fsw f4, 5 * portWORD_SIZE( sp )
    fsw f5, 6 * portWORD_SIZE( sp )
    fsw f6, 7 * portWORD_SIZE( sp )
    fsw f7, 8 * portWORD_SIZE( sp )
    fsw f8, 9 * portWORD_SIZE( sp )
    fsw f9, 10 * portWORD_SIZE( sp )
    fsw f10, 11 * portWORD_SIZE( sp )
    fsw f11, 12 * portWORD_SIZE( sp )
    fsw f12, 13 * portWORD_SIZE( sp )
    fsw f13, 14 * portWORD_SIZE( sp )
    fsw f14, 15 * portWORD_SIZE( sp )
    fsw f15, 16 * portWORD_SIZE( sp )
    fsw f16, 17 * portWORD_SIZE( sp )
    fsw f17, 18 * portWORD_SIZE( sp )
    fsw f18, 19 * portWORD_SIZE( sp )
    fsw f19, 20 * portWORD_SIZE( sp )
    fsw f20, 21 * portWORD_SIZE( sp )
    fsw f21, 22 * portWORD_SIZE( sp )
    fsw f22, 23 * portWORD_SIZE( sp )
    fsw f23, 24 * portWORD_SIZE( sp )
    fsw f24, 25 * portWORD_SIZE( sp )
    fsw f25, 26 * portWORD_SIZE( sp )
    fsw f26, 27 * portWORD_SIZE( sp )
    fsw f27, 28 * portWORD_SIZE( sp )
    fsw f28, 29 * portWORD_SIZE( sp )
    fsw f29, 30 * portWORD_SIZE( sp )
    fsw f30, 31 * portWORD_SIZE( sp )
    fsw f31, 32 * portWORD_SIZE( sp )
    csrr t0, fcsr
    sw t0, 33 * portWORD_SIZE( sp )
    .endm

.macro portasmRESTORE_ADDITIONAL_REGISTERS
    lw t0, 33 * portWORD_SIZE( sp )
    csrw fcsr, t0
    flw f0, 1 * portWORD_SIZE( sp )
    flw f1, 2 * portWORD_SIZE( sp )
    flw f2, 3 * portWORD_SIZE( sp )
    flw f3, 4 * portWORD_SIZE( sp )
    flw f4, 5 * portWORD_SIZE( sp )
    flw f5, 6 * portWORD_SIZE( sp )
    flw f6, 7 * portWORD_SIZE( sp )
    flw f7, 8 * portWORD_SIZE( sp )
    flw f8, 9 * portWORD_SIZE( sp )
    flw f9, 10 * portWORD_SIZE( sp )
    flw f10, 11 * portWORD_SIZE( sp )
    flw f11, 12 * portWORD_SIZE( sp )
    flw f12, 13 * portWORD_SIZE( sp )
    flw f13, 14 * portWORD_SIZE( sp )
    flw f14, 15 * portWORD_SIZE( sp )
    flw f15, 16 * portWORD_SIZE( sp )
    flw f16, 17 * portWORD_SIZE( sp )
    flw f17, 18 * portWORD_SIZE( sp )
    flw f18, 19 * portWORD_SIZE( sp )
    flw f19, 20 * portWORD_SIZE( sp )
    flw f20, 21 * portWORD_SIZE( sp )
    flw f21, 22 * portWORD_SIZE( sp )
    flw f22, 23 * portWORD_SIZE( sp )
    flw f23, 24 * portWORD_SIZE( sp )
    flw f24, 25 * portWORD_SIZE( sp )
    flw f25, 26 * portWORD_SIZE( sp )
    flw f26, 27 * portWORD_SIZE( sp )
    flw f27, 28 * portWORD_SIZE( sp )
    flw f28, 29 * portWORD_SIZE( sp )
    flw f29, 30 * portWORD_SIZE( sp )
    flw f30, 31 * portWORD_SIZE( sp )
    flw f31, 32 * portWORD_SIZE( sp )
    addi sp, sp, ( portasmADDITIONAL_CONTEXT_SIZE * portWORD_SIZE )
    .endm

#endif /* __FREERTOS_RISC_V_EXTENSIONS_H__ */
