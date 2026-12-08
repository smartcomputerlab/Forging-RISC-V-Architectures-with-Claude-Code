/* MicroPython in the SDRAM: loaded at 0x80000000 by the boot ROM (code, read-only data, initial data: the image),
 * then .bss, a 1 MiB heap and a 64 KiB stack. */
OUTPUT_ARCH( "riscv" )
ENTRY( _start )
MEMORY { SDRAM ( rwx ) : ORIGIN = 0x80000000, LENGTH = 32M }
SECTIONS
{
    .text : { KEEP( *( .text.start ) ) *( .text .text.* ) } > SDRAM
    .rodata : ALIGN( 4 ) { *( .srodata .srodata.* .rodata .rodata.* ) } > SDRAM
    .data : ALIGN( 4 ) { *( .sdata .sdata.* .data .data.* ) . = ALIGN( 4 ); } > SDRAM
    _image_end = .;
    .bss ( NOLOAD ) : ALIGN( 4 ) { _bss_start = .; *( .sbss .sbss.* .bss .bss.* COMMON ) . = ALIGN( 4 ); _bss_end = .; } > SDRAM
    .heap ( NOLOAD ) : ALIGN( 16 ) { _heap_start = .; . += 1M; _heap_end = .; } > SDRAM
    .stack ( NOLOAD ) : ALIGN( 16 ) { _stack_bottom = .; . += 64K; _stack_top = .; } > SDRAM
}
