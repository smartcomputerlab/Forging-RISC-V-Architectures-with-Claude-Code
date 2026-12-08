/* Boot ROM of the MicroPython system (4 KiB of block RAM at 0x00000000, in the bitstream).
 *
 * 1. prints a line on the USB terminal (115200 baud);
 * 2. checks the SDRAM: every address line (a word at each power of two up to 32 MiB, so that a broken or swapped
 *    address line shows up as two addresses holding the same word) and the data lines (64 KiB of patterns);
 * 3. reads the MicroPython image from the SPI flash at FLASH_IMAGE (1 MiB, after the bitstream):
 *        word 0: magic 0x3159504d ("MPY1"), word 1: length in bytes, word 2: checksum, word 3: load and entry address
 *    then the image, copied to the SDRAM as it is read; the checksum is c = rotl(c, 1) ^ word over all its words;
 * 4. jumps to it.
 * On an error: a message, then the red LED blinks. The stack is in the SDRAM (the controller holds the accesses until
 * the SDRAM is initialised); there are no initialised variables (the ROM is read-only).
 */
#include <stdint.h>

#define IO(o)        ( *( volatile uint32_t * ) ( 0x10000000UL + ( o ) ) )
#define LED          IO( 0x00 )
#define UART_TX      IO( 0x04 )
#define UART_STATUS  IO( 0x08 )
#define FLASH_DATA   IO( 0x20 )
#define FLASH_STATUS IO( 0x24 )
#define FLASH_CTRL   IO( 0x28 )
#define MTIME        ( *( volatile uint32_t * ) 0x0200bff8UL )

#define SDRAM        0x80000000UL
#define SDRAM_SIZE   ( 32UL << 20 )
#define FLASH_IMAGE  0x100000UL
#define MAGIC        0x3159504dUL
#ifndef TEST_WORDS
#define TEST_WORDS   16384u                                    /* the data test: 64 KiB (boot_sim.hex: 1 KiB) */
#endif

static void putc_( char c ) { while( ( UART_STATUS & 1 ) == 0 ) { } UART_TX = ( uint8_t ) c; }
static void puts_( const char * s ) { while( *s ) putc_( *s++ ); }
static void hex( uint32_t v ) { puts_( "0x" ); for( int k = 28; k >= 0; k -= 4 ) putc_( "0123456789abcdef"[ ( v >> k ) & 15 ] ); }
static void dec( uint32_t v ) { char b[ 11 ]; int n = 0; do { b[ n++ ] = ( char ) ( '0' + v % 10 ); v /= 10; } while( v ); while( n ) putc_( b[ --n ] ); }

static void __attribute__( ( noreturn ) ) fail( const char * what, uint32_t a, uint32_t got, uint32_t want )
{
    puts_( "\r\nboot: " ); puts_( what ); puts_( " at " ); hex( a ); puts_( ": " ); hex( got );
    puts_( ", expected " ); hex( want ); puts_( "\r\n" );
    for( ; ; )
    {
        LED = 1;
        for( uint32_t t = MTIME; MTIME - t < 200000u; ) { }
        LED = 0;
        for( uint32_t t = MTIME; MTIME - t < 200000u; ) { }
    }
}

static uint32_t xfer( uint32_t b ) { FLASH_DATA = b; while( ( FLASH_STATUS & 1 ) == 0 ) { } return FLASH_DATA & 0xff; }
static uint32_t word( void ) { uint32_t w = xfer( 0 ); w |= xfer( 0 ) << 8; w |= xfer( 0 ) << 16; return w | ( xfer( 0 ) << 24 ); }

void main( void )
{
    LED = 4;                                                   /* blue: booting */
    puts_( "\r\niCESugar-Pro RV32IMF boot ROM: SDRAM " );

    /* address lines: a distinct word at 0 and at every power of two (word addresses), then read them all back */
    volatile uint32_t * const m = ( volatile uint32_t * ) SDRAM;
    /* (pattern 0xa5a50000 XOR k: different for every k; an OR would make some of them equal to word 0's) */
    m[ 0 ] = 0xa5a50000u;
    for( uint32_t k = 1; k < SDRAM_SIZE / 4; k <<= 1 ) m[ k ] = 0xa5a50000u ^ k;
    if( m[ 0 ] != 0xa5a50000u ) fail( "address test", SDRAM, m[ 0 ], 0xa5a50000u );
    for( uint32_t k = 1; k < SDRAM_SIZE / 4; k <<= 1 )
        if( m[ k ] != ( 0xa5a50000u ^ k ) ) fail( "address test", SDRAM + 4 * k, m[ k ], 0xa5a50000u ^ k );
    /* data lines and bytes: 64 KiB near the top (below the stack) */
    volatile uint32_t * const t = ( volatile uint32_t * ) ( SDRAM + SDRAM_SIZE - ( 128u << 10 ) );
    for( uint32_t k = 0; k < TEST_WORDS; k++ ) t[ k ] = ( k * 0x9e3779b9u ) ^ ( k << 16 );
    volatile uint8_t * const tb = ( volatile uint8_t * ) t;
    tb[ 1 ] = 0x5a; tb[ 6 ] = 0xc3;                              /* byte stores, with the byte masks */
    for( uint32_t k = 0; k < TEST_WORDS; k++ )
    {
        uint32_t want = ( k * 0x9e3779b9u ) ^ ( k << 16 );
        if( k == 0 ) want = ( want & ~0xff00u ) | 0x5a00u;
        if( k == 1 ) want = ( want & ~0xff0000u ) | 0xc30000u;
        if( t[ k ] != want ) fail( "data test", ( uint32_t ) &t[ k ], t[ k ], want );
    }
    puts_( "ok (32 MiB address lines, " ); dec( TEST_WORDS / 256 ); puts_( " KiB data); flash " );

    /* the image from the flash */
    FLASH_CTRL = 1; xfer( 0xab ); FLASH_CTRL = 0;                /* release from power-down (harmless otherwise) */
    for( uint32_t w = MTIME; MTIME - w < 50u; ) { }              /* tRES1: 3 us */
    FLASH_CTRL = 1;
    xfer( 0x03 ); xfer( ( FLASH_IMAGE >> 16 ) & 0xff ); xfer( ( FLASH_IMAGE >> 8 ) & 0xff ); xfer( FLASH_IMAGE & 0xff );
    const uint32_t magic = word(), len = word(), sum = word(), entry = word();
    if( magic != MAGIC ) { FLASH_CTRL = 0; fail( "no MicroPython image in the flash", FLASH_IMAGE, magic, MAGIC ); }
    if( len == 0 || len > ( 4u << 20 ) || ( len & 3 ) || entry != SDRAM ) { FLASH_CTRL = 0; fail( "bad image header", FLASH_IMAGE, len, entry ); }
    uint32_t c = 0;
    volatile uint32_t * dst = ( volatile uint32_t * ) entry;
    for( uint32_t k = 0; k < len / 4; k++ )
    {
        const uint32_t w = word();
        dst[ k ] = w;
        c = ( ( c << 1 ) | ( c >> 31 ) ) ^ w;
    }
    FLASH_CTRL = 0;
    if( c != sum ) fail( "image checksum", FLASH_IMAGE, c, sum );
    dec( len ); puts_( " bytes, checksum ok; starting MicroPython\r\n" );
    LED = 2;                                                   /* green */
    ( ( void ( * )( void ) ) entry )();
    for( ; ; ) { }
}
