/* FreeRTOS application for the RV32IM core on the iCESugar-Pro: the user types n on a terminal (the board's USB
 * serial port, 115200 baud, 8N1); the firmware computes n! exactly and shows it on the terminal and on the
 * PMOD-LCD 0.96 inch v1.0 (Muse Lab: 0.96-inch 160 x 80 IPS TFT, ST7735S controller, SPI) plugged into header P3.
 *
 *     > 20                   20! = 2432902008176640000            (19 digits)
 *     > 100                  100! = 93326215443944152681...       (158 digits)
 *     > 999                  the largest: 2,565 digits
 *     > pos 4                use LCD placement 4 (the default: where the module was found on the board)
 *     > search               search for the LCD (if the module is moved)
 *     > turn                 turn the picture by 180 degrees
 *     > help                 the list of commands
 *
 * Backspace / DEL delete the last character, Ctrl-U the whole line; the line ends with CR, LF or CR LF.
 *
 * Two tasks:
 *
 *  - console (priority 1): owns the UART. The system has no UART interrupt and the receiver holds one byte, so this
 *    task polls the UART all the time. It edits the line being typed (echo, backspace), passes each finished line to
 *    the worker through a queue, and sends the worker's replies.
 *  - worker (priority 2): owns the LCD. It searches for the LCD (below), and executes the lines: for n it computes
 *    n!, hands the text to the console piece by piece (waiting for each piece to go out, since the text is in its own
 *    buffers), draws the result on the LCD and finally sends the prompt.
 *
 * Exact n!: a big number in base 10,000 (four decimal digits per 32-bit word), multiplied by 2, 3, ..., n with MUL,
 * and split with DIVU / REMU. n <= 999 keeps every product below 2^32: 9,999 * 999 + carry < 10^7.
 *
 * The LCD: the module can sit in the left or the right half of P3, with its signal row (CS, SDA, DC, SCK) on either
 * row of the header: four placements (placements.h, src/main/scala/rv32i/Lcd.scala). On the board it was found at
 * placement 4 (P3 right, signal row on row B), so the worker starts the display there (DEFAULT_PLACE). In one half,
 * the SCK pin of one orientation is the RESET pin of the other, so the placements cannot be served together: the
 * "search" command tries them one at a time (hardware reset, sleep out, set-up, a screen saying "This is placement
 * k" for 3 s), round and round, until the user types "pos <k>" with the number seen. The set-up sequence is the one of Muse
 * Lab's demo program for this panel (ST7735S-0.96-IPS-LCD-STM32F103C8T6_SPI, lcd_init.c), including its address
 * offsets (+1 for columns, +26 for rows in landscape).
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
#define UART_RX      ( *( volatile uint32_t * ) ( IO_BASE + 0x0c ) )   /* reading it clears status bit 1 */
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

#define N_MAX        999u
#define LIMBS        ( 2568u / 4u + 1u )   /* 999! has 2,565 digits */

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

/* ================================================================================================ the factorial */

/* n! in base 10,000 (least significant limb first), then, converted in place, in decimal: the two never exist at
 * the same time, and sharing the memory saves 2.5 KiB of the 32 KiB RAM. */
static uint32_t ulLimb[ LIMBS + 1u ];
#define pcDigits     ( ( char * ) ulLimb )      /* char may alias any type */
static uint32_t ulDigits;                 /* its number of digits */
static uint32_t ulN;                      /* the n shown, or N_MAX + 1 for the welcome screen */
static uint32_t ulComputeUs;

static inline uint32_t prvCycles( void )
{
    uint32_t c;
    __asm volatile ( "csrr %0, mcycle" : "=r" ( c ) );
    return c;
}

static void prvFactorial( uint32_t n )
{
    const uint32_t t0 = prvCycles();
    uint32_t len = 1;
    ulLimb[ 0 ] = 1;
    for( uint32_t k = 2; k <= n; k++ )
    {
        uint32_t carry = 0;
        for( uint32_t i = 0; i < len; i++ )
        {
            const uint32_t v = ulLimb[ i ] * k + carry;      /* < 10^7 */
            ulLimb[ i ] = v % 10000u;
            carry = v / 10000u;
        }
        while( carry != 0 )
        {
            ulLimb[ len++ ] = carry % 10000u;
            carry /= 10000u;
        }
    }
    /* to decimal, in place: each limb becomes its own four bytes, digits least significant first (the word is read
     * before its bytes are written); then the leading zeros of the top limb go, and the string is reversed. */
    char * const d = pcDigits;
    for( uint32_t i = 0; i < len; i++ )
    {
        uint32_t v = ulLimb[ i ];
        for( uint32_t k = 0; k < 4; k++ ) { d[ 4 * i + k ] = ( char ) ( '0' + v % 10u ); v /= 10u; }
    }
    uint32_t nd = 4 * len;
    while( nd > 1 && d[ nd - 1 ] == '0' ) nd--;
    for( uint32_t i = 0, j = nd - 1; i < j; i++, j-- ) { const char c = d[ i ]; d[ i ] = d[ j ]; d[ j ] = c; }
    d[ nd ] = 0;
    ulDigits = nd;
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

/* 160 x 80, the 8 x 16 font: 20 columns, 5 lines. Line 0 the title bar, lines 1-3 the digits, line 4 the status. */
#define AREA_Y       16
#define AREA_H       48
#define STATUS_Y     64

static void prvDrawWelcome( void )
{
    static char line[ 24 ];
    prvLcdFill( 0, 0, LCD_W, 16, NAVY );
    prvLcdText( 0, 0, "    Factorial n!", 1, YELLOW, NAVY );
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
    prvLcdText( 0, 64, "Type n on terminal", 1, WHITE, BLACK );
}

/* The largest text size at which all the digits fit in the result area; 1 if they never do. */
static uint32_t prvScaleFor( uint32_t digits )
{
    for( uint32_t s = 3; s > 1; s-- )
    {
        if( digits <= ( LCD_W / ( 8 * s ) ) * ( AREA_H / ( 16 * s ) ) ) return s;
    }
    return 1;
}

static void prvDrawResult( void )
{
    static char line[ 24 ];

    char * e = prvPutUint( line, ulN );                   /* title: "123! =" */
    prvPutStr( e, "! =" );
    prvLcdFill( 0, 0, LCD_W, 16, NAVY );
    prvLcdText( 0, 0, line, 1, YELLOW, NAVY );
    prvLcdFill( 0, 16, LCD_W, LCD_H - 16, BLACK );

    const uint32_t s = prvScaleFor( ulDigits );
    const uint32_t cols = LCD_W / ( 8 * s ), rows = AREA_H / ( 16 * s );
    const uint32_t x0 = ( LCD_W - cols * 8 * s ) / 2;
    uint32_t shown = ulDigits;
    if( shown > cols * rows ) shown = cols * ( rows - 1 );   /* too long: the last row says so */
    for( uint32_t i = 0; i < shown; i++ )
    {
        prvLcdChar( x0 + ( i % cols ) * 8 * s, AREA_Y + ( i / cols ) * 16 * s, pcDigits[ i ], s, WHITE, BLACK );
    }
    if( shown < ulDigits )
    {
        e = prvPutStr( line, "+" );
        e = prvPutUint( e, ulDigits - shown );
        prvPutStr( e, " more: terminal" );
        prvLcdText( 0, AREA_Y + ( rows - 1 ) * 16, line, 1, ORANGE, BLACK );
    }

    e = prvPutUint( line, ulDigits );                     /* status: "2565 dig, 155.392 ms" */
    e = prvPutStr( e, " dig, " );
    prvPutMs( e, ulComputeUs );
    prvLcdText( 0, STATUS_Y, line, 1, GREEN, BLACK );
}

static void prvRedraw( void )
{
    if( ulN > N_MAX ) prvDrawWelcome(); else prvDrawResult();
    prvLcdWaitIdle();
}

/* ================================================================================================ worker task */

static QueueHandle_t xLineQueue;    /* console -> worker: index of a finished line in pcLines (uint8_t) */
static QueueHandle_t xReplyQueue;   /* worker -> console: pointer to a piece of text */
static TaskHandle_t xWorkerTask;
static char pcLines[ LINE_BUFS ][ LINE_LEN ];

#define PROMPT       "> "

static const char pcHelp[] =
    "Commands:\r\n"
    "  <n>         compute n! (n from 0 to 999), show it here and on the LCD\r\n"
    "  pos <k>     use LCD placement k (1 to 4): the number the LCD showed while searching\r\n"
    "  pos         show the placement in use\r\n"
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
static void prvExecute( char * pcLine )
{
    static char reply[ 160 ];
    char * r;

    for( char * p = pcLine; *p != 0; p++ ) *p = prvLower( *p );
    while( *pcLine == ' ' || *pcLine == '\t' ) pcLine++;
    char * e = pcLine;
    while( *e != 0 ) e++;
    while( e > pcLine && ( e[ -1 ] == ' ' || e[ -1 ] == '\t' ) ) *--e = 0;

    if( *pcLine == 0 ) return;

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
        ulN = N_MAX + 1u;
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

    /* a number, optionally followed by '!' */
    uint32_t n = 0, nd = 0;
    const char * p = pcLine;
    for( ; *p >= '0' && *p <= '9'; p++, nd++ )
    {
        if( n <= N_MAX ) n = n * 10u + ( uint32_t ) ( *p - '0' );   /* stops growing once too large */
    }
    if( *p == '!' ) p++;
    if( nd == 0 || *p != 0 )
    {
        r = prvPutStr( reply, "not a number or a command: '" );
        r = prvPutStr( r, pcLine );
        prvPutStr( r, "' (type help)\r\n" );
        prvSay( reply );
        return;
    }
    if( n > N_MAX )
    {
        prvSay( "n must be between 0 and 999\r\n" );
        return;
    }

    LED = LED_BLUE;                                        /* blue while working */
    prvFactorial( n );
    if( !iSearching ) ulN = n;                             /* while searching, the LCD keeps its search screen */

    r = prvPutUint( reply, n );
    prvPutStr( r, "! = " );
    prvSay( reply );
    prvSay( pcDigits );
    r = prvPutStr( reply, "\r\n(" );
    r = prvPutUint( r, ulDigits );
    r = prvPutStr( r, ulDigits == 1 ? " digit, computed in " : " digits, computed in " );
    r = prvPutMs( r, ulComputeUs );
    prvPutStr( r, ")\r\n" );
    prvSay( reply );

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
    LED = LED_GREEN;                                       /* green: done */
}

static void vWorkerTask( void * pvParameters )
{
    uint8_t ucIndex;
    uint32_t next = 0;                                     /* the next placement to try while searching */
    ( void ) pvParameters;

    /* start the display at the default placement, then the prompt */
    LED = LED_BLUE;
    ulN = N_MAX + 1u;
    prvLcdStart( DEFAULT_PLACE );
    prvRedraw();
    LED = LED_GREEN;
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
                ulN = N_MAX + 1u;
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
        prvExecute( pcLines[ ucIndex ] );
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
    "\r\nFreeRTOS " tskKERNEL_VERSION_NUMBER " on RV32IM (5-stage pipeline, Chisel) on iCESugar-Pro: "
    "factorial on the 0.96-inch LCD\r\n"
    "LCD on P3, placement 4 (P3 right, CS row B). Type n (0 to 999) and Enter. help for more.\r\n"
    "(If the module is moved: search, then pos and the number the LCD shows.)\r\n";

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

    for( ; ; )
    {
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
