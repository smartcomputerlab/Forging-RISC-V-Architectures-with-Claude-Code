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
