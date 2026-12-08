    .section .text.start, "ax"
    .global _start
_start:
    li    sp, 0x81fffff0          /* the stack at the top of the SDRAM */
    call  main
1:  j     1b
