    .section .text.start, "ax"
    .global _start
_start:
    la    sp, _stack_top
    la    t0, _bss_start
    la    t1, _bss_end
1:  bgeu  t0, t1, 2f
    sw    zero, 0(t0)
    addi  t0, t0, 4
    j     1b
2:  li    t0, 0x6000          /* mstatus.FS: the FPU on */
    csrs  mstatus, t0
    call  main
3:  j     3b

/* ------------------------------------------------------------------------------------------------------------------
 * rv.exec: running machine code made at the prompt (modrv.c, asm.py).
 *
 *   int rv_call(void *code, rv_args_t *args)
 *     a0..a7 = args->x[0..7], fa0..fa7 = args->f[0..7], sp = a stack of its own (rv_stack, 16 KiB), t2 = the code's
 *     address, every other register 0, fflags 0; then jumps to the code (ra: the way back).
 *     It returns (ret) normally: args->x[0], x[1], f[0] = a0, a1, fa0; returns 0.
 *     A trap ends it when the C handler (rv_trap_c) says so: returns 1 (the reason in rv_stop, the registers in
 *     rv_frame). Either way the C registers (ra, sp, gp, tp, s0-s11, fs0-fs11) are restored from rv_ctx, so the code
 *     may change any register.
 *   rv_trap: mtvec while the code runs. All the code's registers go to rv_frame; rv_trap_c(&rv_frame) runs on the C
 *     stack; it returns 0: the code goes on at rv_frame.pc (ECALL services, EBREAK register dump, the 10 ms timer
 *     tick that looks for Ctrl-C and the time-out), or 1: rv_call ends.
 *   rv_icache_flush: 8 KiB of NOPs: running through them puts them in every line of the 8 KiB direct-mapped
 *     instruction cache (16-byte lines), so the next fetch of any other address comes from the SDRAM. The core has
 *     no FENCE.I; this does its work for code written by stores (the data cache is write-through).
 * ------------------------------------------------------------------------------------------------------------------ */
    .section .bss.rv, "aw", @nobits
    .balign 16
    .global rv_frame, rv_ctx
rv_frame: .space 272          /* x0..x31 (0..124), f0..f31 (128..252), fcsr 256, pc 260, mcause 264, mtval 268 */
rv_ctx:   .space 116          /* ra, sp, gp, tp, s0..s11 (0..60), fs0..fs11 (64..108), args 112 */
    .balign 16
rv_stack: .space 16384
rv_stack_top:

    .section .text.rv, "ax"
    .balign 4
    .global rv_call
rv_call:
    la    t0, rv_ctx
    sw    ra, 0(t0)
    sw    sp, 4(t0)
    sw    gp, 8(t0)
    sw    tp, 12(t0)
    sw    s0, 16(t0)
    sw    s1, 20(t0)
    sw    s2, 24(t0)
    sw    s3, 28(t0)
    sw    s4, 32(t0)
    sw    s5, 36(t0)
    sw    s6, 40(t0)
    sw    s7, 44(t0)
    sw    s8, 48(t0)
    sw    s9, 52(t0)
    sw    s10, 56(t0)
    sw    s11, 60(t0)
    fsw   fs0, 64(t0)
    fsw   fs1, 68(t0)
    fsw   fs2, 72(t0)
    fsw   fs3, 76(t0)
    fsw   fs4, 80(t0)
    fsw   fs5, 84(t0)
    fsw   fs6, 88(t0)
    fsw   fs7, 92(t0)
    fsw   fs8, 96(t0)
    fsw   fs9, 100(t0)
    fsw   fs10, 104(t0)
    fsw   fs11, 108(t0)
    sw    a1, 112(t0)
    la    t1, rv_trap
    csrw  mtvec, t1
    mv    t2, a0
    mv    t0, a1
    lw    a0, 0(t0)
    lw    a1, 4(t0)
    lw    a2, 8(t0)
    lw    a3, 12(t0)
    lw    a4, 16(t0)
    lw    a5, 20(t0)
    lw    a6, 24(t0)
    lw    a7, 28(t0)
    flw   fa0, 32(t0)
    flw   fa1, 36(t0)
    flw   fa2, 40(t0)
    flw   fa3, 44(t0)
    flw   fa4, 48(t0)
    flw   fa5, 52(t0)
    flw   fa6, 56(t0)
    flw   fa7, 60(t0)
    la    sp, rv_stack_top
    li    t0, 0x80                /* mie.MTIE (the timer tick: Ctrl-C, time-out) */
    csrs  mie, t0
    .irp  r, gp, tp, t0, t1, s0, s1, s2, s3, s4, s5, s6, s7, s8, s9, s10, s11, t3, t4, t5, t6
    li    \r, 0                   /* a clean start: only a0-a7, fa0-fa7, sp, ra and t2 (the code's address) */
    .endr
    .irp  n, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31
    fmv.w.x f\n, zero
    .endr
    fsflags zero                  /* no exception flags yet (frm stays) */
    csrsi mstatus, 8              /* mstatus.MIE */
    jalr  ra, t2, 0
    csrci mstatus, 8
    la    t0, rv_ctx
    lw    t1, 112(t0)
    sw    a0, 0(t1)
    sw    a1, 4(t1)
    fsw   fa0, 32(t1)
    li    a0, 0
    j     rv_restore

    .balign 4
rv_trap:
    csrw  mscratch, t0
    la    t0, rv_frame
    sw    x1, 4(t0)
    sw    x2, 8(t0)
    sw    x3, 12(t0)
    sw    x4, 16(t0)
    sw    x6, 24(t0)
    sw    x7, 28(t0)
    sw    x8, 32(t0)
    sw    x9, 36(t0)
    sw    x10, 40(t0)
    sw    x11, 44(t0)
    sw    x12, 48(t0)
    sw    x13, 52(t0)
    sw    x14, 56(t0)
    sw    x15, 60(t0)
    sw    x16, 64(t0)
    sw    x17, 68(t0)
    sw    x18, 72(t0)
    sw    x19, 76(t0)
    sw    x20, 80(t0)
    sw    x21, 84(t0)
    sw    x22, 88(t0)
    sw    x23, 92(t0)
    sw    x24, 96(t0)
    sw    x25, 100(t0)
    sw    x26, 104(t0)
    sw    x27, 108(t0)
    sw    x28, 112(t0)
    sw    x29, 116(t0)
    sw    x30, 120(t0)
    sw    x31, 124(t0)
    csrr  t1, mscratch
    sw    t1, 20(t0)
    .irp  n, 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31
    fsw   f\n, (128 + 4 * \n)(t0)
    .endr
    frcsr t1
    sw    t1, 256(t0)
    csrr  t1, mepc
    sw    t1, 260(t0)
    csrr  t1, mcause
    sw    t1, 264(t0)
    csrr  t1, mtval
    sw    t1, 268(t0)
    la    t1, rv_ctx
    lw    sp, 4(t1)               /* the C stack, as rv_call found it */
    lw    gp, 8(t1)
    lw    tp, 12(t1)
    mv    a0, t0
    call  rv_trap_c
    bnez  a0, 1f
    la    t0, rv_frame            /* go on: the code's registers back, then mret to rv_frame.pc */
    lw    t1, 260(t0)
    csrw  mepc, t1
    lw    t1, 256(t0)
    fscsr t1
    .irp  n, 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31
    flw   f\n, (128 + 4 * \n)(t0)
    .endr
    .irp  n, 1,2,3,4,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31
    lw    x\n, (4 * \n)(t0)
    .endr
    lw    t0, 20(t0)
    mret
1:  li    a0, 1

rv_restore:                       /* a0: the result of rv_call */
    li    t1, 0x80
    csrc  mie, t1
    csrw  mtvec, zero
    la    t0, rv_ctx
    lw    ra, 0(t0)
    lw    sp, 4(t0)
    lw    gp, 8(t0)
    lw    tp, 12(t0)
    lw    s0, 16(t0)
    lw    s1, 20(t0)
    lw    s2, 24(t0)
    lw    s3, 28(t0)
    lw    s4, 32(t0)
    lw    s5, 36(t0)
    lw    s6, 40(t0)
    lw    s7, 44(t0)
    lw    s8, 48(t0)
    lw    s9, 52(t0)
    lw    s10, 56(t0)
    lw    s11, 60(t0)
    flw   fs0, 64(t0)
    flw   fs1, 68(t0)
    flw   fs2, 72(t0)
    flw   fs3, 76(t0)
    flw   fs4, 80(t0)
    flw   fs5, 84(t0)
    flw   fs6, 88(t0)
    flw   fs7, 92(t0)
    flw   fs8, 96(t0)
    flw   fs9, 100(t0)
    flw   fs10, 104(t0)
    flw   fs11, 108(t0)
    ret

    .balign 16
    .global rv_icache_flush
rv_icache_flush:
    .rept 2048
    nop
    .endr
    ret
