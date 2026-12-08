/* FreeRTOS application for the RV32IMF core (5-stage pipeline, FPU) on the iCESugar-Pro: the throw of an object.
 * The user types the speed V (m/s) and the angle A (degrees above the horizontal) on a terminal (the board's USB
 * serial port, 115200 baud, 8N1); the firmware computes, in IEEE 754 single precision on the FPU, for a throw from
 * flat ground without air drag (g = 9.81 m/s^2):
 *
 *     distance  R = V^2 sin(2A) / g = 2 V^2 sin(A) cos(A) / g
 *     time      T = 2 V sin(A) / g
 *     height    H = V^2 sin(A)^2 / (2 g)
 *
 * and shows them on the terminal and on the PMOD-LCD 0.96 inch (ST7735S, 160 x 80) on header P3:
 *
 *     > 20 45                V = 20.00 m/s, A = 45.00 deg: R = 40.77 m, T = 2.88 s, H = 10.19 m
 *     > 12.5, 30.25          V and A with up to 2 decimals, separated by a space or a comma
 *     > help                 the list of commands (also pos, search, turn for the LCD)
 *
 * The computation is the one of the earlier RV32IMF throw program (rv32imf-pipe5-icesugar-pro-throw), in the same
 * order of single-precision operations: sin and cos are polynomials (Taylor series to x^9 and x^10, Horner's scheme)
 * on [0, pi/4]; the angle is reduced exactly in integer hundredths of a degree, with sin(A) = cos(90 - A) and
 * cos(A) = sin(90 - A) above 45 degrees. The file is compiled with -ffp-contract=off so that the compiler does not
 * fuse a multiply and an add into one FMADD (one rounding instead of two): every result is the same, bit for bit, as
 * the earlier program's. Results are printed rounded half up to 2 decimals, from the exact value of the float, with
 * integer arithmetic only (prvPutFix2).
 *
 * WiFi: an ESP32 on header P2 (UART1, 115200 baud) runs a WiFi access point with a web page (esp32/throw_ap).
 * The page sends "V A" lines; the worker computes them like typed lines (shown on the terminal as "[web] V A" and on
 * the LCD) and answers the ESP32 with "RES web ..." (see prvEspPuts). Throws typed on the terminal are sent to the
 * ESP32 too ("RES usb ..."), so the page lists every throw.
 *
 * Backspace / DEL delete the last character, Ctrl-U the whole line; the line ends with CR, LF or CR LF.
 *
 * Two tasks:
 *
 *  - console (priority 1): owns the UART. The system has no UART interrupt and the receiver holds one byte, so this
 *    task polls the UART all the time. It edits the line being typed (echo, backspace), passes each finished line to
 *    the worker through a queue, and sends the worker's replies.
 *  - worker (priority 2): owns the LCD and does the floating point. Each task switch saves and restores the f
 *    registers and fcsr (see FreeRTOS-Kernel/portable/GCC/RISC-V/chip_specific_extensions/RISCV_MTIME_CLINT_rv32f).
 *
 * The LCD: the module can sit in the left or the right half of P3, with its signal row (CS, SDA, DC, SCK) on either
 * row of the header: four placements (placements.h, src/main/scala/rv32i/Lcd.scala). On the board it was found at
 * placement 4 (P3 right, signal row on row B), so the worker starts the display there (DEFAULT_PLACE). "search"
 * tries the placements one at a time (hardware reset, sleep out, set-up, a screen saying "This is placement k" for
 * 3 s) until the user types "pos <k>". The set-up sequence is the one of Muse Lab's demo program for this panel.
 */
#include <stdint.h>
#include "FreeRTOS.h"
#include "task.h"
#include "queue.h"
#include "font8x16.h"

#define IO_BASE      0x10000000UL
#define LED          ( *( volatile uint32_t * ) ( IO_BASE + 0x00 ) )   /* bits 2:0 = {blue, green, red} */
#define UART_TX      ( *( volatile uint32_t * ) ( IO_BASE + 0x04 ) )
#define UART_STATUS  ( *( volatile uint32_t * ) ( IO_BASE + 0x08 ) )   /* bit 0: TX ready, bit 1: byte received */
#define UART_RX      ( *( volatile uint32_t * ) ( IO_BASE + 0x0c ) )   /* the oldest byte of the 256-byte FIFO */
#define UART1_TX     ( *( volatile uint32_t * ) ( IO_BASE + 0x20 ) )   /* UART1: the ESP32 (WiFi web page) on P2 */
#define UART1_STATUS ( *( volatile uint32_t * ) ( IO_BASE + 0x24 ) )   /* same bits as UART_STATUS */
#define UART1_RX     ( *( volatile uint32_t * ) ( IO_BASE + 0x28 ) )
#define LCD_TX       ( *( volatile uint32_t * ) ( IO_BASE + 0x10 ) )   /* bit 8: RS (1 = data), bits 7:0: byte */
#define LCD_CTRL     ( *( volatile uint32_t * ) ( IO_BASE + 0x14 ) )   /* bit 0: CS, bit 1: RESET, bits 3:2: placement */
#define LCD_STATUS   ( *( volatile uint32_t * ) ( IO_BASE + 0x18 ) )   /* bit 0: can take a byte, bit 1: idle */

#define TX_READY     1u
#define RX_FULL      2u
#define LCD_READY    1u
#define LCD_IDLE     2u
#define LCD_CS       1u
#define LCD_RST      2u

#define LED_RED      1u
#define LED_GREEN    2u
#define LED_BLUE     4u

#define LINE_LEN     40u            /* longest command line, including the terminating 0 */
#define LINE_QUEUE   8u             /* lines typed ahead before the worker has handled them */
#define ECHO_SIZE    256u           /* echo characters waiting while a reply is being sent (power of two) */
#define LINE_BUFS    ( LINE_QUEUE + 2u )   /* in the queue + being handled by the worker + being typed */

#define V_MAX        999999u        /* V and A are read in hundredths: V up to 9999.99 m/s */
#define A_MAX        9000u          /* A up to 90.00 degrees */

#define CLOCK_HZ     25000000u

/* ================================================================================================ the LCD driver */

#define LCD_W        160            /* landscape */
#define LCD_H        80
#define X_OFFSET     1              /* this panel's 160 x 80 window inside the controller's 162 x 132 memory */
#define Y_OFFSET     26

/* RGB565 colours */
#define BLACK        0x0000u
#define WHITE        0xffffu
#define YELLOW       0xffe0u
#define CYAN         0x07ffu
#define GREEN        0x07e0u
#define ORANGE       0xfd20u
#define NAVY         0x0010u
#define GREY         0x8410u

/* MADCTL for the two landscape orientations of the demo program (USE_HORIZONTAL 2 and 3): same offsets. */
static const uint8_t ucMadctl[ 2 ] = { 0x78, 0xa8 };
static uint32_t ulTurn = 0;

#include "placements.h"                /* N_PLACE, pcPlaceName: generated by tools/headers.py */
static uint32_t ulPlace;              /* the placement in use (0 .. N_PLACE - 1) */
static volatile uint32_t ulTyping;    /* set by the console: characters in the line being typed (the search waits) */
#define DEFAULT_PLACE 3u              /* placement 4 (P3 right, CS row B): where the module was found on the board */
static int iSearching = 0;            /* 1: trying the placements in turn ("search"); 0: one placement in use */

static __attribute__( ( noinline ) ) void prvLcdByte( uint32_t v )   /* v: bit 8 = DC (1 = data) */
{
    while( ( LCD_STATUS & LCD_READY ) == 0 ) { }
    LCD_TX = v;
}

static inline void prvLcdCmd( uint8_t c )   { prvLcdByte( c ); }
static inline void prvLcdData( uint8_t d )  { prvLcdByte( 0x100u | d ); }

static __attribute__( ( noinline ) ) void prvLcdPixel( uint16_t c )
{
    prvLcdByte( 0x100u | ( c >> 8 ) );
    prvLcdByte( 0x100u | ( c & 0xffu ) );
}

static void prvLcdCmdData( uint8_t c, const uint8_t * d, uint32_t n )
{
    prvLcdCmd( c );
    while( n-- != 0 ) prvLcdData( *d++ );
}

static void prvLcdWaitIdle( void )
{
    while( ( LCD_STATUS & LCD_IDLE ) == 0 ) { }
}

/* The rectangle [x0, x1] x [y0, y1] of the 160 x 80 picture receives the next pixels (left to right, top to bottom). */
static void prvLcdWindow( uint32_t x0, uint32_t y0, uint32_t x1, uint32_t y1 )
{
    x0 += X_OFFSET; x1 += X_OFFSET; y0 += Y_OFFSET; y1 += Y_OFFSET;
    prvLcdCmd( 0x2a );                                     /* column address set */
    prvLcdData( x0 >> 8 ); prvLcdData( x0 ); prvLcdData( x1 >> 8 ); prvLcdData( x1 );
    prvLcdCmd( 0x2b );                                     /* row address set */
    prvLcdData( y0 >> 8 ); prvLcdData( y0 ); prvLcdData( y1 >> 8 ); prvLcdData( y1 );
    prvLcdCmd( 0x2c );                                     /* memory write */
}

static void prvLcdFill( uint32_t x, uint32_t y, uint32_t w, uint32_t h, uint16_t c )
{
    prvLcdWindow( x, y, x + w - 1, y + h - 1 );
    for( uint32_t n = w * h; n != 0; n-- ) prvLcdPixel( c );
}

/* One character, `s` times the 8 x 16 font size, at (x, y). */
static void prvLcdChar( uint32_t x, uint32_t y, char ch, uint32_t s, uint16_t fg, uint16_t bg )
{
    if( ch < FONT_FIRST || ch > FONT_LAST ) ch = '?';
    const unsigned char * g = ucFont8x16[ ch - FONT_FIRST ];
    prvLcdWindow( x, y, x + 8 * s - 1, y + 16 * s - 1 );
    for( uint32_t row = 0; row < 16 * s; row++ )
    {
        const uint32_t bits = g[ row / s ];
        for( uint32_t col = 0; col < 8 * s; col++ )
        {
            prvLcdPixel( ( bits & ( 0x80u >> ( col / s ) ) ) ? fg : bg );
        }
    }
}

/* A string from (x, y); returns the x after it. */
static uint32_t prvLcdText( uint32_t x, uint32_t y, const char * t, uint32_t s, uint16_t fg, uint16_t bg )
{
    for( ; *t != 0 && x + 8 * s <= LCD_W; t++, x += 8 * s ) prvLcdChar( x, y, *t, s, fg, bg );
    return x;
}

/* ST7735S set-up after sleep out, from Muse Lab's demo for this panel (lcd_init.c). */
static const uint8_t ucInit[] =
{
    /* command, number of data bytes, data ... */
    0xb1, 3, 0x05, 0x3c, 0x3c,                          /* frame rate, normal mode */
    0xb2, 3, 0x05, 0x3c, 0x3c,                          /* frame rate, idle mode */
    0xb3, 6, 0x05, 0x3c, 0x3c, 0x05, 0x3c, 0x3c,        /* frame rate, partial mode */
    0xb4, 1, 0x03,                                      /* dot inversion */
    0xc0, 3, 0xab, 0x0b, 0x04,                          /* power: AVDD, GVDD */
    0xc1, 1, 0xc5,                                      /* power: VGH, VGL */
    0xc2, 2, 0x0d, 0x00,                                /* power, normal mode */
    0xc3, 2, 0x8d, 0x6a,                                /* power, idle mode */
    0xc4, 2, 0x8d, 0xee,                                /* power, partial + full */
    0xc5, 1, 0x0f,                                      /* VCOM */
    0xe0, 16, 0x07, 0x0e, 0x08, 0x07, 0x10, 0x07, 0x02, 0x07, 0x09, 0x0f, 0x25, 0x36, 0x00, 0x08, 0x04, 0x10,
    0xe1, 16, 0x0a, 0x0d, 0x08, 0x07, 0x0f, 0x07, 0x02, 0x07, 0x09, 0x0f, 0x25, 0x35, 0x00, 0x09, 0x04, 0x10,
    0xfc, 1, 0x80,
    0x3a, 1, 0x05                                       /* 16 bits per pixel (RGB565) */
};

/* Starts the display at placement p and leaves its CS active: hardware reset, sleep out, set-up, orientation,
 * colour inversion (IPS panel), display on. Blocks for about 0.3 s (task delays). */
static void prvLcdStart( uint32_t p )
{
    ulPlace = p;
#ifdef NO_LCD                                              /* test build for the cycle-accurate simulation */
    return;
#endif
    LCD_CTRL = ( p << 2 ) | LCD_RST;                       /* RESET low, CS high */
    vTaskDelay( pdMS_TO_TICKS( 20 ) );
    LCD_CTRL = p << 2;                                     /* RESET high */
    vTaskDelay( pdMS_TO_TICKS( 120 ) );
    LCD_CTRL = ( p << 2 ) | LCD_CS;                        /* select */
    prvLcdCmd( 0x11 );                                     /* sleep out */
    prvLcdWaitIdle();
    vTaskDelay( pdMS_TO_TICKS( 120 ) );
    for( uint32_t i = 0; i < sizeof( ucInit ); i += 2u + ucInit[ i + 1 ] )
    {
        prvLcdCmdData( ucInit[ i ], &ucInit[ i + 2 ], ucInit[ i + 1 ] );
    }
    prvLcdCmdData( 0x36, &ucMadctl[ ulTurn ], 1 );        /* memory access control: orientation */
    prvLcdCmd( 0x21 );                                     /* display inversion on (IPS) */
    prvLcdCmd( 0x29 );                                     /* display on */
}

/* ================================================================================================ the throw */

/* single-precision constants: exactly those of the earlier program */
#define G            9.81f
#define DEG_H        ( ( float ) ( 3.14159265358979323846 / 18000.0 ) )   /* radians per hundredth of a degree */
static const float fSinC[ 4 ] = { ( float ) ( -1.0 / 6 ), ( float ) ( 1.0 / 120 ), ( float ) ( -1.0 / 5040 ),
                                  ( float ) ( 1.0 / 362880 ) };                         /* x^3 .. x^9 */
static const float fCosC[ 5 ] = { ( float ) ( -1.0 / 2 ), ( float ) ( 1.0 / 24 ), ( float ) ( -1.0 / 720 ),
                                  ( float ) ( 1.0 / 40320 ), ( float ) ( -1.0 / 3628800 ) }; /* x^2 .. x^10 */

static uint32_t ulV100, ulA100;            /* the throw shown: V and A in hundredths */
static float fR, fT, fH;                   /* its results */
static int iShown;                         /* 0: the start screen, 1: a result */
static uint32_t ulComputeUs;

static inline uint32_t prvCycles( void )
{
    uint32_t c;
    __asm volatile ( "csrr %0, mcycle" : "=r" ( c ) );
    return c;
}

/* sin and cos on [0, pi/4], Horner's scheme in x^2 */
static float prvSin( float x )
{
    const float x2 = x * x;
    float p = fSinC[ 3 ];
    p = p * x2 + fSinC[ 2 ];
    p = p * x2 + fSinC[ 1 ];
    p = p * x2 + fSinC[ 0 ];
    return ( p * x2 + 1.0f ) * x;
}

static float prvCos( float x )
{
    const float x2 = x * x;
    float p = fCosC[ 4 ];
    p = p * x2 + fCosC[ 3 ];
    p = p * x2 + fCosC[ 2 ];
    p = p * x2 + fCosC[ 1 ];
    p = p * x2 + fCosC[ 0 ];
    return p * x2 + 1.0f;
}

/* R, T, H for V and A in hundredths (A100 <= 9000), in the order of operations of the earlier program */
static void prvThrow( uint32_t v100, uint32_t a100 )
{
    const uint32_t t0 = prvCycles();
    const float v = ( float ) v100 / 100.0f;
    float s, c;
    if( a100 <= 4500u )
    {
        const float x = ( float ) a100 * DEG_H;
        s = prvSin( x ); c = prvCos( x );
    }
    else
    {
        const float x = ( float ) ( 9000u - a100 ) * DEG_H;
        s = prvCos( x ); c = prvSin( x );
    }
    const float v2 = v * v;
    const float sc = s * c;
    fR = v2 * ( sc + sc ) / G;
    const float vs = v * s;
    fT = ( vs + vs ) / G;
    fH = v2 * ( s * s ) / ( G + G );
    ulComputeUs = ( prvCycles() - t0 ) / ( CLOCK_HZ / 1000000u );
}

/* ================================================================================================= text helpers */

static char * prvPutStr( char * d, const char * s )
{
    while( *s != 0 ) *d++ = *s++;
    *d = 0;
    return d;
}

static char * prvPutUint( char * d, uint32_t v )
{
    char tmp[ 10 ];
    uint32_t t = 0;
    do { tmp[ t++ ] = ( char ) ( '0' + v % 10u ); v /= 10u; } while( v != 0 );
    while( t != 0 ) *d++ = tmp[ --t ];
    *d = 0;
    return d;
}

/* hundredths as "12.34" */
static char * prvPutHundredths( char * d, uint32_t v100 )
{
    d = prvPutUint( d, v100 / 100u );
    *d++ = '.';
    *d++ = ( char ) ( '0' + v100 / 10u % 10u );
    *d++ = ( char ) ( '0' + v100 % 10u );
    *d = 0;
    return d;
}

/* A float >= 0 rounded half up to 2 decimals, from its exact value: f = m * 2^e; hundredths = floor(f * 100 + 1/2),
 * computed with integers only. */
static char * prvPutFix2( char * d, float f )
{
    union { float f; uint32_t u; } bits = { f };
    const uint32_t u = bits.u & 0x7fffffffu;               /* (|f|: the results are never negative) */
    const uint32_t ex = u >> 23;
    if( ex == 0xffu ) return prvPutStr( d, "inf" );
    uint32_t m = u & 0x7fffffu;
    int32_t e;
    if( ex == 0u ) { e = -149; } else { m |= 0x800000u; e = ( int32_t ) ex - 150; }
    uint32_t whole, cents;
    if( e >= 0 )
    {
        if( e > 7 ) return prvPutStr( d, "(too large)" );   /* >= 2^31: not reachable with V <= 9999.99 */
        whole = m << e; cents = 0;
    }
    else
    {
        const uint32_t k = ( uint32_t ) -e;
        if( k > 40u ) { whole = 0; cents = 0; }             /* f < 2^-16: 0.00 */
        else
        {
            whole = ( k >= 32u ) ? 0u : m >> k;
            const uint64_t frac = ( k >= 32u ) ? m : ( m & ( ( 1u << k ) - 1u ) );   /* < 2^24 */
            cents = ( uint32_t ) ( ( frac * 100u + ( ( uint64_t ) 1 << ( k - 1u ) ) ) >> k );   /* <= 100 */
            if( cents == 100u ) { whole++; cents = 0; }
        }
    }
    return prvPutHundredths( d, whole * 100u + cents );
}

/* microseconds as "12.345 ms" */
static char * prvPutMs( char * d, uint32_t us )
{
    d = prvPutUint( d, us / 1000u );
    *d++ = '.';
    *d++ = ( char ) ( '0' + us / 100u % 10u );
    *d++ = ( char ) ( '0' + us / 10u % 10u );
    *d++ = ( char ) ( '0' + us % 10u );
    return prvPutStr( d, " ms" );
}

/* ================================================================================================= the screens */

/* 160 x 80, the 8 x 16 font: 20 columns, 5 lines. Line 0 the title bar, lines 1-3 R, T, H, line 4 the status. */

static void prvDrawWelcome( void )
{
    static char line[ 24 ];
    prvLcdFill( 0, 0, LCD_W, 16, NAVY );
    prvLcdText( 0, 0, "  Throw: R, T, H", 1, YELLOW, NAVY );
    prvLcdFill( 0, 16, LCD_W, LCD_H - 16, BLACK );
    char * e = prvPutStr( line, "This is placement " );
    prvPutUint( e, ulPlace + 1 );
    prvLcdText( 0, 16, line, 1, ORANGE, BLACK );
    prvLcdText( 0, 32, pcPlaceName[ ulPlace ], 1, GREY, BLACK );
    if( iSearching )
    {
        e = prvPutStr( line, "Type: pos " );
        prvPutUint( e, ulPlace + 1 );
        prvLcdText( 0, 48, line, 1, CYAN, BLACK );
    }
    else
    {
        prvLcdText( 0, 48, "LCD ready.", 1, CYAN, BLACK );
    }
    prvLcdText( 0, 64, "Type V A, e.g. 20 45", 1, WHITE, BLACK );
}

static void prvDrawResult( void )
{
    static char line[ 24 ];
    char * e = prvPutStr( line, "V=" );                    /* title: "V=20.00 A=45.00" */
    e = prvPutHundredths( e, ulV100 );
    e = prvPutStr( e, " A=" );
    prvPutHundredths( e, ulA100 );
    prvLcdFill( 0, 0, LCD_W, 16, NAVY );
    prvLcdText( 0, 0, line, 1, YELLOW, NAVY );
    prvLcdFill( 0, 16, LCD_W, LCD_H - 16, BLACK );
    e = prvPutStr( line, "R = " ); e = prvPutFix2( e, fR ); prvPutStr( e, " m" );
    prvLcdText( 0, 16, line, 1, WHITE, BLACK );
    e = prvPutStr( line, "T = " ); e = prvPutFix2( e, fT ); prvPutStr( e, " s" );
    prvLcdText( 0, 32, line, 1, WHITE, BLACK );
    e = prvPutStr( line, "H = " ); e = prvPutFix2( e, fH ); prvPutStr( e, " m" );
    prvLcdText( 0, 48, line, 1, WHITE, BLACK );
    e = prvPutStr( line, "computed in " );
    prvPutMs( e, ulComputeUs );
    prvLcdText( 0, 64, line, 1, GREEN, BLACK );
}

static void prvRedraw( void )
{
#ifdef NO_LCD
    return;
#endif
    if( iShown ) prvDrawResult(); else prvDrawWelcome();
    prvLcdWaitIdle();
}

/* ================================================================================================ worker task */

static QueueHandle_t xLineQueue;    /* console -> worker: index of a finished line in pcLines (uint8_t) */
static QueueHandle_t xReplyQueue;   /* worker -> console: pointer to a piece of text */
static TaskHandle_t xWorkerTask;
static char pcLines[ LINE_BUFS ][ LINE_LEN ];
#define WEB_BUFS     4u                     /* lines from the ESP32 */
#define WEB_FLAG     0x80u                  /* in the line queue: the index is in pcWebLines */
static char pcWebLines[ WEB_BUFS ][ LINE_LEN ];

/* ---------------------------------------------------------------------------------------- the ESP32 link (UART1)
 * One line per message, ASCII, LF at the end. ESP32 -> FPGA: a command line, e.g. "20 45" (the web form). FPGA ->
 * ESP32 (written only by the worker):
 *   HELLO RV32IMF throw               at start-up
 *   RES <src> <V> <A> <R> <T> <H> <us> for every throw: src = web or usb; numbers as printed on the terminal; us = the
 *                                     computing time in microseconds
 *   ERR <src> <message>               a line that is not a valid throw */
static void prvEspPuts( const char * s )
{
    for( ; *s != 0; s++ )
    {
        while( ( UART1_STATUS & TX_READY ) == 0 ) { }
        UART1_TX = ( uint8_t ) *s;
    }
}

static void prvEspErr( int iWeb, const char * msg )
{
    static char line[ 96 ];
    char * r = prvPutStr( line, iWeb ? "ERR web " : "ERR usb " );
    r = prvPutStr( r, msg );
    prvPutStr( r, "\n" );
    prvEspPuts( line );
}

#define PROMPT       "> "

static const char pcHelp[] =
    "Commands:\r\n"
    "  V A         a throw: speed V in m/s (0 to 9999.99), angle A in degrees (0 to 90), up to 2 decimals,\r\n"
    "              separated by a space or a comma, e.g. 20 45 or 12.5, 30.25\r\n"
    "  pos <k>     use LCD placement k (1 to 4); pos alone shows the placement in use\r\n"
    "  search      search for the LCD (each placement in turn, 3 s each), if the module was moved\r\n"
    "  turn        turn the LCD picture by 180 degrees\r\n"
    "  help or ?   this list\r\n";

/* Hands one piece of text to the console and waits until it has gone out (the text may be in our buffers). */
static void prvSay( const char * s )
{
    if( *s == 0 ) return;
    while( xQueueSend( xReplyQueue, &s, portMAX_DELAY ) != pdPASS ) { }
    while( ulTaskNotifyTake( pdTRUE, portMAX_DELAY ) == 0 ) { }
}

static char prvLower( char c )
{
    return ( c >= 'A' && c <= 'Z' ) ? ( char ) ( c + 'a' - 'A' ) : c;
}

static int prvStrEq( const char * a, const char * b )
{
    while( *a != 0 && *a == *b ) { a++; b++; }
    return *a == *b;
}

/* Executes one command line; all output goes through prvSay. */
static void prvExecute( char * pcLine, int iWeb )
{
    static char reply[ 256 ];
    char * r;

    for( char * p = pcLine; *p != 0; p++ ) *p = prvLower( *p );
    while( *pcLine == ' ' || *pcLine == '\t' ) pcLine++;
    char * e = pcLine;
    while( *e != 0 ) e++;
    while( e > pcLine && ( e[ -1 ] == ' ' || e[ -1 ] == '\t' ) ) *--e = 0;

    if( *pcLine == 0 ) return;
    if( iWeb && ( pcLine[ 0 ] < '0' || pcLine[ 0 ] > '9' ) )
    {
        prvSay( "(only throws are accepted from the web page)\r\n" );
        prvEspErr( 1, "only throws: V A" );
        return;
    }

    if( prvStrEq( pcLine, "help" ) || prvStrEq( pcLine, "?" ) )
    {
        prvSay( pcHelp );
        return;
    }

    if( prvStrEq( pcLine, "turn" ) )
    {
        ulTurn ^= 1u;
        if( !iSearching )
        {
            prvLcdCmdData( 0x36, &ucMadctl[ ulTurn ], 1 );
            prvRedraw();
        }
        prvSay( ulTurn ? "LCD picture: turned by 180 degrees\r\n" : "LCD picture: normal\r\n" );
        return;
    }

    if( prvStrEq( pcLine, "search" ) )
    {
        iSearching = 1;
        iShown = 0;
        prvSay( "LCD: searching; type pos <k> with the number the LCD shows\r\n" );
        return;
    }

    if( pcLine[ 0 ] == 'p' && pcLine[ 1 ] == 'o' && pcLine[ 2 ] == 's' && ( pcLine[ 3 ] == ' ' || pcLine[ 3 ] == 0 ) )
    {
        const char * a = pcLine + 3;
        while( *a == ' ' ) a++;
        if( *a == 0 )
        {
            if( iSearching )
            {
                r = prvPutStr( reply, "LCD: searching, now at placement " );
            }
            else
            {
                r = prvPutStr( reply, "LCD: placement " );
            }
            r = prvPutUint( r, ulPlace + 1 );
            r = prvPutStr( r, " (" );
            r = prvPutStr( r, pcPlaceName[ ulPlace ] );
            prvPutStr( r, ")\r\n" );
        }
        else if( a[ 0 ] >= '1' && a[ 0 ] < '1' + N_PLACE && a[ 1 ] == 0 )
        {
            iSearching = 0;
            prvLcdStart( ( uint32_t ) ( a[ 0 ] - '1' ) );
            prvRedraw();
            r = prvPutStr( reply, "LCD: placement " );
            r = prvPutUint( r, ulPlace + 1 );
            r = prvPutStr( r, " (" );
            r = prvPutStr( r, pcPlaceName[ ulPlace ] );
            prvPutStr( r, ")\r\n" );
        }
        else
        {
            prvPutStr( reply, "pos takes a number from 1 to 4\r\n" );
        }
        prvSay( reply );
        return;
    }

    /* a throw: V and A, each with up to 4 digits before the point and 2 after */
    uint32_t vals[ 2 ];
    const char * p = pcLine;
    for( int k = 0; k < 2; k++ )
    {
        if( k == 1 )
        {
            int sep = 0;
            while( *p == ' ' || *p == ',' || *p == '\t' ) { p++; sep = 1; }
            if( !sep ) { p = pcLine; break; }               /* A missing: not a throw */
        }
        uint32_t v = 0, ni = 0, nf = 0;
        while( *p >= '0' && *p <= '9' ) { if( ni < 5 ) v = v * 10u + ( uint32_t ) ( *p - '0' ); ni++; p++; }
        if( *p == '.' )
        {
            p++;
            while( *p >= '0' && *p <= '9' ) { if( nf < 2 ) v = v * 10u + ( uint32_t ) ( *p - '0' ); nf++; p++; }
        }
        if( ni + nf == 0 || ni > 4 || nf > 2 ) { p = pcLine; vals[ 0 ] = 0; break; }
        for( uint32_t f = nf; f < 2u; f++ ) v *= 10u;    /* in hundredths */
        vals[ k ] = v;
    }
    if( p == pcLine || *p != 0 )
    {
        r = prvPutStr( reply, "type V and A, e.g. 20 45 (up to 4 digits and 2 decimals each), or help: '" );
        r = prvPutStr( r, pcLine );
        prvPutStr( r, "'\r\n" );
        prvSay( reply );
        if( iWeb ) prvEspErr( 1, "type V and A, e.g. 20 45 (up to 4 digits and 2 decimals each)" );
        LED = LED_RED;
        return;
    }
    if( vals[ 1 ] > A_MAX )
    {
        prvSay( "A must be 0 to 90 degrees\r\n" );
        prvEspErr( iWeb, "A must be 0 to 90 degrees" );
        LED = LED_RED;
        return;
    }

    LED = LED_BLUE;                                        /* blue while working */
    prvThrow( vals[ 0 ], vals[ 1 ] );
    if( !iSearching ) { ulV100 = vals[ 0 ]; ulA100 = vals[ 1 ]; iShown = 1; }

    r = prvPutStr( reply, "V = " ); r = prvPutHundredths( r, vals[ 0 ] );
    r = prvPutStr( r, " m/s, A = " ); r = prvPutHundredths( r, vals[ 1 ] );
    r = prvPutStr( r, " deg\r\ndistance  R = " ); r = prvPutFix2( r, fR );
    r = prvPutStr( r, " m\r\ntime      T = " ); r = prvPutFix2( r, fT );
    r = prvPutStr( r, " s\r\nheight    H = " ); r = prvPutFix2( r, fH );
    r = prvPutStr( r, " m\r\n(computed in " ); r = prvPutMs( r, ulComputeUs );
    prvPutStr( r, ")\r\n" );
    prvSay( reply );

    /* the result to the ESP32 (web page), whichever side asked */
    r = prvPutStr( reply, iWeb ? "RES web " : "RES usb " );
    r = prvPutHundredths( r, vals[ 0 ] ); r = prvPutStr( r, " " );
    r = prvPutHundredths( r, vals[ 1 ] ); r = prvPutStr( r, " " );
    r = prvPutFix2( r, fR ); r = prvPutStr( r, " " );
    r = prvPutFix2( r, fT ); r = prvPutStr( r, " " );
    r = prvPutFix2( r, fH ); r = prvPutStr( r, " " );
    r = prvPutUint( r, ulComputeUs );
    prvPutStr( r, "\n" );
    prvEspPuts( reply );

    if( iSearching )
    {
        prvSay( "(not on the LCD yet: first type pos <k> with the number the LCD shows)\r\n" );
    }
    else
    {
        const uint32_t t0 = prvCycles();
        prvRedraw();
        const uint32_t us = ( prvCycles() - t0 ) / ( CLOCK_HZ / 1000000u );
        r = prvPutStr( reply, "(LCD drawn in " );
        r = prvPutMs( r, us );
        prvPutStr( r, ")\r\n" );
        prvSay( reply );
    }
    LED = ( vals[ 1 ] == 4500u ) ? LED_BLUE : LED_GREEN;   /* blue: 45 degrees, the longest throw for a given V */
}



static void vWorkerTask( void * pvParameters )
{
    uint8_t ucIndex;
    uint32_t next = 0;                                     /* the next placement to try while searching */
    ( void ) pvParameters;

    /* start the display at the default placement, then the prompt */
    LED = LED_BLUE;
    iShown = 0;
    prvLcdStart( DEFAULT_PLACE );
    prvRedraw();
    LED = LED_GREEN;
    prvEspPuts( "HELLO RV32IMF throw\n" );
    prvSay( PROMPT );

    for( ; ; )
    {
        if( iSearching )
        {
            /* show "This is placement k" at placement k, then wait 3 s for a command. Not while the user is typing a
             * line: starting a placement takes 0.3 s, during which the keyboard is not read. */
            if( ulTyping == 0 )
            {
                LED = LED_BLUE;
                iShown = 0;
                prvLcdStart( next );
                prvRedraw();
                LED = 0;
                next = ( next + 1u ) % N_PLACE;
            }
            if( xQueueReceive( xLineQueue, &ucIndex, pdMS_TO_TICKS( 3000 ) ) != pdPASS ) continue;
        }
        else
        {
            /* (portMAX_DELAY is a very long finite wait here, hence the loop.) */
            while( xQueueReceive( xLineQueue, &ucIndex, portMAX_DELAY ) != pdPASS ) { }
        }
        if( ucIndex & WEB_FLAG )
        {
            static char head[ LINE_LEN + 16 ];
            char * w = pcWebLines[ ucIndex & ~WEB_FLAG ];
            char * r = prvPutStr( head, "[web] " );
            r = prvPutStr( r, w );
            prvPutStr( r, "\r\n" );
            prvSay( head );
            prvExecute( w, 1 );
        }
        else
        {
            prvExecute( pcLines[ ucIndex ], 0 );
        }
        prvSay( PROMPT );
    }
}

/* ================================================================================================= console task */

static char pcEcho[ ECHO_SIZE ];
static uint32_t ulEchoHead, ulEchoTail;    /* used by the console task only: no locking needed */

static void prvEcho( const char * s )
{
    for( ; *s != 0; s++ )
    {
        if( ulEchoHead - ulEchoTail < ECHO_SIZE )         /* full (only when far too much is pasted): drop */
        {
            pcEcho[ ulEchoHead++ % ECHO_SIZE ] = *s;
        }
    }
}

static const char pcBanner[] =
    "\r\nFreeRTOS " tskKERNEL_VERSION_NUMBER " on RV32IMF (5-stage pipeline, FPU, Chisel) on iCESugar-Pro: "
    "the throw of an object\r\n"
    "Flat ground, no air drag, g = 9.81 m/s^2. Type V (m/s) and A (degrees), e.g. 20 45, and Enter.\r\n"
    "Results here and on the LCD (P3, placement 4). help for more.\r\n"
    "WiFi: join the ESP32 access point iCESugar-Throw and open http://192.168.4.1 to throw from a browser.\r\n";

/* The receiver holds one byte, so the loop must come back to it within one byte time (10 bits: 2170 cycles at
 * 115200 baud and 25 MHz) whenever the worker is waiting. Everything between two looks is short: one byte of
 * output, one character of line editing, a tick interrupt, or the worker taking a line (a pointer and an index:
 * nothing is copied). While the worker computes or draws, nobody reads: the prompt comes back when it is done. */
static void vConsoleTask( void * pvParameters )
{
    uint8_t ucCur = 0;                    /* the line buffer being typed into */
    char * pcLine = pcLines[ 0 ];
    uint32_t ulLen = 0;
    int lastWasCR = 0;
    int escape = 0;                       /* 1: after ESC, 2: inside ESC [ ... (arrow keys etc.): ignored */
    const char * pcReply = pcBanner;      /* the text being sent, NULL: none */
    int fromWorker = 0;                   /* 1: pcReply is the worker's: tell it when it has gone out */
    ( void ) pvParameters;

    uint8_t ucWebCur = 0;                 /* the ESP32 line buffer being filled */
    uint32_t ulWebLen = 0;

    for( ; ; )
    {
        /* a byte from the ESP32: no echo, no editing; LF (or CR) ends the line */
        if( UART1_STATUS & RX_FULL )
        {
            const char c = ( char ) UART1_RX;
            char * const w = pcWebLines[ ucWebCur ];
            if( c == '\n' || c == '\r' )
            {
                if( ulWebLen > 0 )
                {
                    w[ ulWebLen ] = 0;
                    ulWebLen = 0;
                    const uint8_t item = ( uint8_t ) ( WEB_FLAG | ucWebCur );
                    if( xQueueSend( xLineQueue, &item, 0 ) == pdPASS ) ucWebCur = ( uint8_t ) ( ( ucWebCur + 1u ) % WEB_BUFS );
                }
            }
            else if( c >= 0x20 && c <= 0x7e && ulWebLen < LINE_LEN - 1 )
            {
                w[ ulWebLen++ ] = c;
            }
            continue;
        }

        const uint32_t st = UART_STATUS;

        if( st & RX_FULL )
        {
            const char c = ( char ) UART_RX;
            const int cr = ( c == '\r' );
            const int afterCR = lastWasCR;
            lastWasCR = cr;

            if( escape == 1 )
            {
                escape = ( c == '[' || c == 'O' ) ? 2 : 0;
            }
            else if( escape == 2 )
            {
                if( c >= 0x40 && c <= 0x7e ) escape = 0;   /* final byte of the sequence */
            }
            else if( c == 0x1b )
            {
                escape = 1;
            }
            else if( cr || c == '\n' )
            {
                if( !( c == '\n' && afterCR ) )              /* CR LF counts once */
                {
                    prvEcho( "\r\n" );
                    pcLine[ ulLen ] = 0;
                    ulLen = 0;
                    if( xQueueSend( xLineQueue, &ucCur, 0 ) == pdPASS )
                    {
                        ucCur = ( uint8_t ) ( ( ucCur + 1u ) % LINE_BUFS );   /* this one now belongs to the worker */
                        pcLine = pcLines[ ucCur ];
                    }
                    else
                    {
                        prvEcho( "(too many lines waiting, line dropped)\r\n" );
                    }
                }
            }
            else if( c == 0x08 || c == 0x7f )               /* backspace, DEL */
            {
                if( ulLen > 0 ) { ulLen--; prvEcho( "\b \b" ); }
            }
            else if( c == 0x15 )                             /* Ctrl-U: delete the line */
            {
                while( ulLen > 0 ) { ulLen--; prvEcho( "\b \b" ); }
            }
            else if( c >= 0x20 && c <= 0x7e )
            {
                if( ulLen < LINE_LEN - 1 )
                {
                    const char s[ 2 ] = { c, 0 };
                    pcLine[ ulLen++ ] = c;
                    prvEcho( s );
                }
                else
                {
                    prvEcho( "\a" );                         /* line full: bell */
                }
            }
            ulTyping = ulLen;                                /* the search waits while a line is being typed */
            continue;                                        /* look at the receiver again first */
        }

        if( st & TX_READY )
        {
            if( pcReply != NULL )                            /* a piece of text goes out in one go */
            {
                if( *pcReply != 0 ) UART_TX = ( uint8_t ) *pcReply++;
                if( *pcReply == 0 )
                {
                    pcReply = NULL;
                    if( fromWorker )                         /* its buffer is free again */
                    {
                        fromWorker = 0;
                        xTaskNotifyGive( xWorkerTask );
                    }
                }
            }
            else if( ulEchoTail != ulEchoHead )
            {
                UART_TX = ( uint8_t ) pcEcho[ ulEchoTail++ % ECHO_SIZE ];
            }
            else if( xQueueReceive( xReplyQueue, &pcReply, 0 ) == pdPASS )
            {
                fromWorker = 1;
            }
        }
    }
}

/* ===================================================================================================== start-up */

/* Faults: stop everything and show it on the LED (all three colours blink fast). */
static void prvFault( void )
{
    __asm volatile ( "csrc mstatus, 8" );           /* interrupts off */
    for( ; ; )
    {
        LED = LED_RED | LED_GREEN | LED_BLUE;
        for( volatile uint32_t i = 0; i < 200000u; i++ ) { }
        LED = 0;
        for( volatile uint32_t i = 0; i < 200000u; i++ ) { }
    }
}

void vAssertCalled( const char * file, int line )                      { ( void ) file; ( void ) line; prvFault(); }
void vApplicationMallocFailedHook( void )                               { prvFault(); }
void vApplicationStackOverflowHook( TaskHandle_t xTask, char * pcName ) { ( void ) xTask; ( void ) pcName; prvFault(); }
/* Exceptions other than ECALL (illegal instruction, misaligned access, ...) and unexpected interrupts. */
void freertos_risc_v_application_exception_handler( void )              { prvFault(); }
void freertos_risc_v_application_interrupt_handler( void )              { prvFault(); }

extern void freertos_risc_v_trap_handler( void );

int main( void )
{
    LED = 0;
    LCD_CTRL = 0;                                    /* all CS lines inactive */
    __asm volatile ( "csrw mtvec, %0" : : "r" ( freertos_risc_v_trap_handler ) );

    xLineQueue  = xQueueCreate( LINE_QUEUE, sizeof( uint8_t ) );
    xReplyQueue = xQueueCreate( 1, sizeof( const char * ) );
    configASSERT( xLineQueue != NULL && xReplyQueue != NULL );

    xTaskCreate( vWorkerTask,  "worker",  256, NULL, 2, &xWorkerTask );
    xTaskCreate( vConsoleTask, "console", 192, NULL, 1, NULL );

    vTaskStartScheduler();          /* does not return */
    prvFault();
    return 0;
}
