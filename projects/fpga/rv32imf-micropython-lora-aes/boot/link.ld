OUTPUT_ARCH( "riscv" )
ENTRY( _start )
MEMORY { ROM ( rx ) : ORIGIN = 0x00000000, LENGTH = 4K }
SECTIONS
{
    .text : { KEEP( *( .text.start ) ) *( .text .text.* ) } > ROM
    .rodata : ALIGN( 4 ) { *( .srodata .srodata.* .rodata .rodata.* ) } > ROM
    /DISCARD/ : { *( .data .data.* .sdata .sdata.* .bss .bss.* .sbss .sbss.* .comment ) }
}
