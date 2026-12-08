/* FreeRTOS application for the RV32IMF core (5-stage pipeline, FPU) on the iCESugar-Pro: a temperature and humidity
 * station. Every 10 seconds the firmware reads the SHT40 sensor (Sensirion SHT4x) over I2C, computes the
 * temperature and the relative humidity in IEEE 754 single precision on the FPU:
 *
 *     T  = -45 + 175 * S_T  / 65535    (degrees Celsius)
 *     RH =  -6 + 125 * S_RH / 65535    (percent, limited to 0 .. 100)
 *
 * and shows them on the PMOD-LCD 0.96 inch (ST7735S, 160 x 80) on header P3 and on the terminal (the board's USB
 * serial port, 115200 baud, 8N1):
 *
 *     #3  0:00:20  T = 23.45 C  RH = 41.27 %
 *
 * Each reading is also transmitted by radio, as one text line, by an SX1278 LoRa modem on header P2 (SPI): 433.0 MHz,
 * spreading factor 7, 125 kHz, coding rate 4/5, sync word 0x12, CRC on, +17 dBm (the defaults of the usual Arduino
 * "LoRa" library, so that a standard receiver gets it):
 *
 *     HELLO SHT40                       at start
 *     SHT 3 20 23.45 41.27              reading number, seconds since start, T (C), RH (%)
 *     SHT 5 40 ERR no sensor            a failed reading
 *
 * Commands on the terminal (help lists them): read (measure now), period <s>, log on / log off, pos <k>, turn. Backspace / DEL delete the last character, Ctrl-U the whole line; the line ends with CR, LF or CR LF.
 *
 * The sensor: on header P5, left spot, row A: SCL on column 3, SDA on column 4, GND on column 2, 3V3 on column 1. The
 * FPGA has no I2C controller: register I2C drives the two open-drain lines (released or pulled low) and reads their
 * levels, and the firmware makes the I2C signals bit by bit at about 25 kHz (prvI2c...), slowly on purpose, with a
 * 2 us hold after each falling SCL edge and up to 3 attempts per reading: tolerant of long or poor wiring. At start
 * the firmware looks for the SHT40 at 0x44, 0x45 and 0x46 (its variants), resets it (0x94) and reads its serial
 * number (0x89). A reading is one command (0xFD, T and RH at high repeatability): the firmware sleeps (vTaskDelay)
 * the 8.3 ms the sensor needs, then reads T, CRC, RH, CRC (CRC-8, polynomial x^8 + x^5 + x^4 + 1, initial value
 * 0xFF). If the sensor is still busy it does not acknowledge its address: the firmware sleeps 10 ms more and asks
 * again.
 *
 * Three tasks:
 *
 *  - sensor  (priority 3): measures every PERIOD seconds (vTaskDelayUntil-like timing, `period` changes it), or at
 *    once when asked (`read`), and sends each result as an event to the display task.
 *  - display (priority 2): owns the LCD, executes the command lines, writes the results on the LCD and the reports
 *    on the terminal (through the console task).
 *  - console (priority 1): owns the UART. The system has no UART interrupt and the receiver holds one byte, so this
 *    task polls the UART all the time. It edits the line being typed (echo, backspace), passes each finished line to
 *    the display task as an event, and sends the display task's text.
 *
 * Both the sensor and the console send to one event queue (xEventQueue), so the display task waits in one place for
 * whatever comes first. Each task switch saves and restores the f registers and fcsr (see FreeRTOS-Kernel/portable/
 * GCC/RISC-V/chip_specific_extensions/RISCV_MTIME_CLINT_rv32f).
 *
 * The LCD: the module can sit in the left or the right half of P3, with its signal row (CS, SDA, DC, SCK) on either
 * row of the header: four placements (placements.h, src/main/scala/rv32i/Lcd.scala). On the board it was found at
 * placement 4 (P3 right, signal row on row B), so the display task starts it there (DEFAULT_PLACE). "search" tries
 * the placements one at a time until the user types "pos <k>". The set-up sequence is the one of Muse Lab's demo
 * program for this panel.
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
#define I2C          ( *( volatile uint32_t * ) ( IO_BASE + 0x1c ) )   /* see I2C_SCL ... below */
#define LORA_DATA    ( *( volatile uint32_t * ) ( IO_BASE + 0x20 ) )   /* SX1278 SPI: W starts a byte, R the byte received */
#define LORA_STATUS  ( *( volatile uint32_t * ) ( IO_BASE + 0x24 ) )   /* bit 0: transfer done, bit 1: DIO0 */
#define LORA_CTRL    ( *( volatile uint32_t * ) ( IO_BASE + 0x28 ) )   /* bit 0: NSS active, bit 1: RESET active */

#define TX_READY     1u
#define RX_FULL      2u
#define LCD_READY    1u
#define LCD_IDLE     2u
#define LCD_CS       1u
#define LCD_RST      2u

#define I2C_SCL      1u             /* written: 1 = SCL released (high through the pull-up), 0 = driven low */
#define I2C_SDA      2u             /* written: the same for SDA */
#define I2C_SCL_IN   4u             /* read: the level on the SCL pin */
#define I2C_SDA_IN   8u             /* read: the level on the SDA pin */

#define LED_RED      1u
#define LED_GREEN    2u
#define LED_BLUE     4u

#define LINE_LEN     40u            /* longest command line, including the terminating 0 */
#define LINE_QUEUE   8u             /* events waiting for the display task */
#define ECHO_SIZE    128u           /* echo characters waiting while a reply is being sent (power of two) */
#define LINE_BUFS    ( LINE_QUEUE + 2u )   /* in the queue + being handled + being typed */

#define CLOCK_HZ     25000000u
#define PERIOD_S     10u            /* default time between two measurements, in seconds */
#define PERIOD_MIN   2u             /* readings closer together would add little: the sensor responds in seconds */
#define PERIOD_MAX   3600u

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
#define RED          0xf800u

/* MADCTL for the two landscape orientations of the demo program (USE_HORIZONTAL 2 and 3): same offsets. */
static const uint8_t ucMadctl[ 2 ] = { 0x78, 0xa8 };
static uint32_t ulTurn = 0;

#include "placements.h"                /* N_PLACE, pcPlaceName: generated by tools/headers.py */
static uint32_t ulPlace;              /* the placement in use (0 .. N_PLACE - 1) */
static volatile uint32_t ulTyping;    /* set by the console: characters in the line being typed (the search waits) */
#define DEFAULT_PLACE 3u              /* placement 4 (P3 right, CS row B): where the module was found on the board */
#define iSearching   0                /* the "search" for the LCD placement is left out in this project, to make room
                                         * for the LoRa driver: the module sits at placement 4 (pos <k> still works) */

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
    static const unsigned char ucDegree[ 16 ] =           /* character 0x7f: the degree sign */
        { 0x00, 0x00, 0x30, 0x48, 0x48, 0x30, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 };
    if( ( ch < FONT_FIRST || ch > FONT_LAST ) && ch != 0x7f ) ch = '?';
    const unsigned char * g = ( ch == 0x7f ) ? ucDegree : ucFont8x16[ ch - FONT_FIRST ];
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

static char * prvPutHundredths( char * d, uint32_t v100 )
{
    d = prvPutUint( d, v100 / 100u );
    *d++ = '.';
    *d++ = ( char ) ( '0' + v100 / 10u % 10u );
    *d++ = ( char ) ( '0' + v100 % 10u );
    *d = 0;
    return d;
}

/* a value with 2 decimals and its sign, e.g. "-3.07", rounded half away from zero (on the FPU) */
static char * prvPutFix2( char * d, float f )
{
    if( f < 0.0f ) { *d++ = '-'; f = -f; }
    return prvPutHundredths( d, ( uint32_t ) ( f * 100.0f + 0.5f ) );
}

/* ===================================================================================== the I2C bus, bit by bit */

#ifndef I2C_HALF
#define I2C_HALF     500u           /* half an SCL period in clock cycles: 20 us, about 25 kHz (slow: long or poor
                                     * wires get 20 us to settle before a bit is clocked or sampled) */
#endif
#ifndef I2C_HOLD
#define I2C_HOLD     50u            /* after SCL falls, SDA stays put this long: 2 us (see prvSclLow) */
#endif
#define SHT_TRIES    3u             /* attempts per reading before an error is reported */
#define I2C_STRETCH  25000u         /* a device may hold SCL low ("clock stretching") up to 1 ms */

static inline uint32_t prvCycles( void )
{
    uint32_t c;
    __asm volatile ( "csrr %0, mcycle" : "=r" ( c ) );
    return c;
}

static uint32_t ulI2cOut = I2C_SCL | I2C_SDA;         /* what the port drives (bus idle: both released) */

static void prvI2cWait( void )
{
    const uint32_t t0 = prvCycles();
    while( prvCycles() - t0 < I2C_HALF ) { }
}

static void prvSda( uint32_t high )
{
    ulI2cOut = high ? ( ulI2cOut | I2C_SDA ) : ( ulI2cOut & ~I2C_SDA );
    I2C = ulI2cOut;
}

/* Pulls SCL low, then waits I2C_HOLD before anything may change SDA. Changing SDA at once is allowed by the I2C
 * standard (hold time 0), but on long wires the sensor may still see SCL high for a moment and take the SDA change
 * for a START or a STOP. */
static void prvSclLow( void )
{
    ulI2cOut &= ~I2C_SCL;
    I2C = ulI2cOut;
    const uint32_t t0 = prvCycles();
    while( prvCycles() - t0 < I2C_HOLD ) { }
}

/* Releases SCL and waits until it is really high (a slow device may hold it low). 0: it stayed low. */
static int prvSclHigh( void )
{
    ulI2cOut |= I2C_SCL;
    I2C = ulI2cOut;
    const uint32_t t0 = prvCycles();
    while( ( I2C & I2C_SCL_IN ) == 0 )
    {
        if( prvCycles() - t0 > I2C_STRETCH ) return 0;
    }
    return 1;
}

/* START: SDA falls while SCL is high. 0: the bus is not free (a line stays low). */
static int prvI2cStart( void )
{
    prvSda( 1 );
    if( !prvSclHigh() ) return 0;
    prvI2cWait();
    if( ( I2C & I2C_SDA_IN ) == 0 ) return 0;
    prvSda( 0 );
    prvI2cWait();
    prvSclLow();
    prvI2cWait();
    return 1;
}

/* STOP: SDA rises while SCL is high; the bus is left idle. */
static void prvI2cStop( void )
{
    prvSda( 0 );
    prvI2cWait();
    ( void ) prvSclHigh();
    prvI2cWait();
    prvSda( 1 );
    prvI2cWait();
}

/* Sends a byte, most significant bit first; returns 1 when the device acknowledged it (SDA low on the 9th clock). */
static __attribute__( ( noinline ) ) int prvI2cWrite( uint32_t b )
{
    for( uint32_t m = 0x80u; m != 0; m >>= 1 )
    {
        prvSda( b & m );
        prvI2cWait();
        if( !prvSclHigh() ) return 0;
        prvI2cWait();
        prvSclLow();
    }
    prvSda( 1 );                                          /* release SDA: the device answers */
    prvI2cWait();
    if( !prvSclHigh() ) return 0;
    prvI2cWait();
    const int ack = ( I2C & I2C_SDA_IN ) == 0;
    prvSclLow();
    prvI2cWait();
    return ack;
}

/* Receives a byte; ack = 1: acknowledge it (more bytes wanted), 0: not (the last one). -1: SCL held low. */
static __attribute__( ( noinline ) ) int32_t prvI2cRead( int ack )
{
    uint32_t b = 0;
    prvSda( 1 );
    for( int k = 0; k < 8; k++ )
    {
        prvI2cWait();
        if( !prvSclHigh() ) return -1;
        prvI2cWait();
        b = ( b << 1 ) | ( ( I2C & I2C_SDA_IN ) ? 1u : 0u );
        prvSclLow();
    }
    prvSda( !ack );
    prvI2cWait();
    if( !prvSclHigh() ) return -1;
    prvI2cWait();
    prvSclLow();
    prvSda( 1 );
    prvI2cWait();
    return ( int32_t ) b;
}

/* A device left in the middle of a byte (e.g. after a reset of the FPGA) may hold SDA low: up to 9 clocks let it
 * finish, then a STOP. Returns 1 when both lines are high afterwards. */
static int prvI2cRecover( void )
{
    prvSda( 1 );
    for( int k = 0; k < 9 && ( I2C & I2C_SDA_IN ) == 0; k++ )
    {
        prvSclLow();
        prvI2cWait();
        ( void ) prvSclHigh();
        prvI2cWait();
    }
    prvI2cStop();
    return ( I2C & ( I2C_SCL_IN | I2C_SDA_IN ) ) == ( I2C_SCL_IN | I2C_SDA_IN );
}

/* ======================================================================================================= SHT40 */

#define SHT_MEASURE    0xfdu        /* measure T and RH, high repeatability: 8.3 ms at most */
#define SHT_SERIAL     0x89u        /* read the serial number */
#define SHT_RESET      0x94u        /* soft reset: 1 ms at most */
#define SHT_ADDR_FIRST 0x44u        /* SHT40-AD1B: 0x44 (the usual one); -BD1B: 0x45; -CD1B: 0x46 */
#define SHT_ADDR_LAST  0x46u

static uint32_t ulShtAddr = SHT_ADDR_FIRST;   /* the address the sensor answered on */
static volatile uint32_t ulShtSerial;          /* its serial number, 0: not read */

/* the result of one reading, as sent to the display task */
enum { SHT_OK = 0, SHT_BUS, SHT_NO_ANSWER, SHT_TIMEOUT, SHT_CRC };
static const char * const pcShtShort[] = { "ok", "I2C bus stuck", "no sensor", "timeout", "CRC error" };

/* CRC-8 of the SHT4x: polynomial 0x31 (x^8 + x^5 + x^4 + 1), initial value 0xFF, over the two bytes of a word
 * (datasheet example: 0xBE 0xEF -> 0x92) */
static uint32_t prvCrc8( uint32_t msb, uint32_t lsb )
{
    uint32_t c = 0xffu;
    const uint32_t d[ 2 ] = { msb, lsb };
    for( int i = 0; i < 2; i++ )
    {
        c ^= d[ i ];
        for( int k = 0; k < 8; k++ ) c = ( c & 0x80u ) ? ( ( c << 1 ) ^ 0x31u ) & 0xffu : ( c << 1 ) & 0xffu;
    }
    return c;
}

/* at least ms milliseconds of vTaskDelay (which lasts between n - 1 and n ticks) */
#define WAIT_TICKS( ms )    ( ( TickType_t ) ( ( ( ms ) * configTICK_RATE_HZ + 999u ) / 1000u + 1u ) )

/* Sends command cmd, sleeps while the sensor works (waitTicks), then reads its answer: two 16-bit words, each followed
 * by its CRC (6 bytes). The sensor does not acknowledge its read address while it is still busy: then it is asked
 * again 10 ms later. Returns SHT_OK or an error. */
static __attribute__( ( noinline ) ) uint32_t prvShtCommand( uint32_t cmd, TickType_t waitTicks, uint32_t w[ 2 ] )
{
    if( !prvI2cStart() ) return prvI2cRecover() ? SHT_NO_ANSWER : SHT_BUS;
    if( !prvI2cWrite( ulShtAddr << 1 ) ) { prvI2cStop(); return SHT_NO_ANSWER; }
    if( !prvI2cWrite( cmd ) ) { prvI2cStop(); return SHT_NO_ANSWER; }
    prvI2cStop();

    vTaskDelay( waitTicks );                                 /* the sensor works */
    for( int tries = 0; ; tries++ )
    {
        if( !prvI2cStart() ) return SHT_BUS;
        if( prvI2cWrite( ( ulShtAddr << 1 ) | 1u ) ) break;
        prvI2cStop();
        if( tries == 10 ) return SHT_TIMEOUT;
        vTaskDelay( pdMS_TO_TICKS( 10 ) );
    }
    int32_t b[ 6 ];
    for( int k = 0; k < 6; k++ ) b[ k ] = prvI2cRead( k < 5 );   /* acknowledge all but the last byte */
    prvI2cStop();
    for( int k = 0; k < 6; k++ ) if( b[ k ] < 0 ) return SHT_BUS;
    for( int k = 0; k < 2; k++ )
    {
        if( prvCrc8( ( uint32_t ) b[ 3 * k ], ( uint32_t ) b[ 3 * k + 1 ] ) != ( uint32_t ) b[ 3 * k + 2 ] ) return SHT_CRC;
        w[ k ] = ( ( uint32_t ) b[ 3 * k ] << 8 ) | ( uint32_t ) b[ 3 * k + 1 ];
    }
    return SHT_OK;
}

/* Looks for the sensor at 0x44, 0x45, 0x46 (the SHT40 variants): 1 when one acknowledges its address. */
static __attribute__( ( noinline ) ) int prvShtFind( void )
{
    for( uint32_t a = SHT_ADDR_FIRST; a <= SHT_ADDR_LAST; a++ )
    {
        if( !prvI2cStart() ) { ( void ) prvI2cRecover(); return 0; }
        const int ack = prvI2cWrite( a << 1 );
        prvI2cStop();
        if( ack ) { ulShtAddr = a; return 1; }
    }
    return 0;
}

/* Finds the sensor, resets it and reads its serial number (shown by "read"). */
static void prvShtStart( void )
{
    uint32_t w[ 2 ];
    if( !prvShtFind() ) return;
    if( prvI2cStart() )
    {
        if( prvI2cWrite( ulShtAddr << 1 ) ) ( void ) prvI2cWrite( SHT_RESET );
        prvI2cStop();
    }
    vTaskDelay( WAIT_TICKS( 1u ) );                          /* soft reset: 1 ms */
    if( prvShtCommand( SHT_SERIAL, WAIT_TICKS( 1u ), w ) == SHT_OK ) ulShtSerial = ( w[ 0 ] << 16 ) | w[ 1 ];
}

/* ================================================================================================ SX1278 LoRa */

#define LORA_SEL     1u             /* LORA_CTRL: NSS active */
#define LORA_RESET   2u             /* LORA_CTRL: RESET active */
#define LORA_DONE    1u             /* LORA_STATUS: no SPI transfer running */
#define LORA_DIO0    2u             /* LORA_STATUS: DIO0 high (TxDone) */

enum { LORA_OK = 0, LORA_NONE, LORA_TIMEOUT };
static const char * const pcLoraState[] = { "sent", "no SX1278 found (check P2)", "TX not done in 2 s" };
static uint32_t ulLoraVersion;      /* RegVersion read at start: 0x12 for the SX1276/77/78/79 */

/* one byte both ways on the SPI */
static __attribute__( ( noinline ) ) uint32_t prvLoraXfer( uint32_t b )
{
    LORA_DATA = b;
    while( ( LORA_STATUS & LORA_DONE ) == 0 ) { }
    return LORA_DATA & 0xffu;
}

static void prvLoraWrite( uint32_t reg, uint32_t v )
{
    LORA_CTRL = LORA_SEL;
    ( void ) prvLoraXfer( reg | 0x80u );                  /* bit 7 = 1: write */
    ( void ) prvLoraXfer( v );
    LORA_CTRL = 0;
}

static uint32_t prvLoraRead( uint32_t reg )
{
    LORA_CTRL = LORA_SEL;
    ( void ) prvLoraXfer( reg & 0x7fu );                  /* bit 7 = 0: read */
    const uint32_t v = prvLoraXfer( 0 );
    LORA_CTRL = 0;
    return v;
}

/* register, value: the modem set-up after the switch to LoRa mode (SX1276/77/78 datasheet, LoRa registers) */
static const uint8_t ucLoraSetup[] =
{
    0x06, 0x6c, 0x07, 0x40, 0x08, 0x00,   /* RegFrf: 433.0 MHz = 0x6C4000 * 32 MHz / 2^19 */
    0x09, 0x8f,                           /* RegPaConfig: PA_BOOST pin, +17 dBm */
    0x0e, 0x00,                           /* RegFifoTxBaseAddr: the whole FIFO for sending */
    0x1d, 0x72,                           /* RegModemConfig1: bandwidth 125 kHz, coding rate 4/5, explicit header */
    0x1e, 0x74,                           /* RegModemConfig2: spreading factor 7, CRC on */
    0x26, 0x04,                           /* RegModemConfig3: AGC on, no low data rate optimisation (not needed at SF7) */
    0x20, 0x00, 0x21, 0x08,               /* RegPreamble: 8 symbols */
    0x39, 0x12,                           /* RegSyncWord: 0x12, private networks (0x34 would be LoRaWAN) */
    0x40, 0x40,                           /* RegDioMapping1: DIO0 = TxDone */
    0x01, 0x89                            /* RegOpMode: LoRa, standby */
};

/* Resets the modem, checks it is there (RegVersion), sets it up. */
static void prvLoraStart( void )
{
    LORA_CTRL = LORA_RESET;                               /* RESET low for at least 100 us */
    vTaskDelay( WAIT_TICKS( 1u ) );
    LORA_CTRL = 0;
    vTaskDelay( WAIT_TICKS( 5u ) );                       /* then 5 ms before the chip is ready */
    ulLoraVersion = prvLoraRead( 0x42 );
    if( ulLoraVersion != 0x12u ) return;
    prvLoraWrite( 0x01, 0x08 );                           /* sleep (FSK), low-frequency band */
    prvLoraWrite( 0x01, 0x88 );                           /* sleep, LoRa mode: only changeable in sleep */
    for( uint32_t i = 0; i < sizeof( ucLoraSetup ); i += 2 ) prvLoraWrite( ucLoraSetup[ i ], ucLoraSetup[ i + 1 ] );
}

/* Transmits n bytes and sleeps until the modem reports TxDone (DIO0, or RegIrqFlags if DIO0 is not wired).
 * *ms: the time from the TX command to TxDone, to 10 ms (the tick). */
static uint32_t prvLoraSend( const char * p, uint32_t n, uint16_t * ms )
{
    if( ulLoraVersion != 0x12u ) return LORA_NONE;
    prvLoraWrite( 0x01, 0x89 );                           /* standby */
    prvLoraWrite( 0x0d, 0x00 );                           /* RegFifoAddrPtr: the start of the TX area */
    LORA_CTRL = LORA_SEL;                                 /* the payload into the FIFO, one burst */
    ( void ) prvLoraXfer( 0x80u );
    for( uint32_t k = 0; k < n; k++ ) ( void ) prvLoraXfer( ( uint8_t ) p[ k ] );
    LORA_CTRL = 0;
    prvLoraWrite( 0x22, n );                              /* RegPayloadLength */
    prvLoraWrite( 0x12, 0xff );                           /* RegIrqFlags: clear */
    const TickType_t t0 = xTaskGetTickCount();
    prvLoraWrite( 0x01, 0x8b );                           /* TX: the modem goes back to standby by itself after */
    while( ( LORA_STATUS & LORA_DIO0 ) == 0 && ( prvLoraRead( 0x12 ) & 0x08u ) == 0 )
    {
        if( xTaskGetTickCount() - t0 > pdMS_TO_TICKS( 2000 ) )
        {
            prvLoraWrite( 0x01, 0x89 );
            return LORA_TIMEOUT;
        }
        vTaskDelay( 1 );                                  /* sleep while it is on the air */
    }
    *ms = ( uint16_t ) ( ( xTaskGetTickCount() - t0 ) * ( 1000u / configTICK_RATE_HZ ) );
    prvLoraWrite( 0x12, 0xff );
    return LORA_OK;
}

/* ============================================================================================= events, sensor task */

enum { EV_LINE = 1, EV_MEASURE };

typedef struct
{
    uint8_t ucKind;                 /* EV_LINE: a command line (ucLine), EV_MEASURE: a reading */
    uint8_t ucLine;                 /* EV_LINE: index in pcLines */
    uint8_t ucStatus;               /* EV_MEASURE: SHT_OK or an error */
    uint8_t ucAsked;                /* EV_MEASURE: 1 = asked for with "read" */
    uint32_t ulNumber;              /* EV_MEASURE: 1, 2, 3 ... */
    uint32_t ulSeconds;             /* EV_MEASURE: time since start */
    uint16_t usRawT, usRawRH;       /* EV_MEASURE: the sensor's words */
    float fTemp, fHum;              /* EV_MEASURE: degrees Celsius, percent */
    uint32_t ulFpuCycles;           /* EV_MEASURE: clock cycles of the floating-point conversion */
    uint8_t ucRetries;              /* EV_MEASURE: attempts that failed before this result (0: first try) */
    uint8_t ucLora;                 /* EV_MEASURE: LORA_OK, LORA_NONE (no modem found) or LORA_TIMEOUT */
    uint16_t usAirMs;               /* EV_MEASURE: milliseconds from the TX command to TxDone */
} Event_t;

static QueueHandle_t xEventQueue;   /* console and sensor -> display task */
static QueueHandle_t xReplyQueue;   /* display task -> console: pointer to a piece of text */
static TaskHandle_t xDisplayTask, xSensorTask;
static volatile uint32_t ulPeriodS = PERIOD_S;

#define ASK_READ     1u             /* notification bits for the sensor task: measure now */
#define ASK_PERIOD   2u             /* the period has changed: measure now and count the period from here */

/* single-precision conversion of the sensor words (datasheet SHT4x, section 4.6) */
static void prvConvert( Event_t * e )
{
    const uint32_t t0 = prvCycles();
    e->fTemp = -45.0f + 175.0f * ( float ) e->usRawT / 65535.0f;
    float h = -6.0f + 125.0f * ( float ) e->usRawRH / 65535.0f;
    if( h < 0.0f ) h = 0.0f;                                 /* the formula can give a little below 0 or above 100 */
    if( h > 100.0f ) h = 100.0f;
    e->fHum = h;
    e->ulFpuCycles = prvCycles() - t0;
}

static void vSensorTask( void * pvParameters )
{
    Event_t ev = { 0 };
    uint32_t ulNumber = 0;
    ( void ) pvParameters;

    vTaskDelay( pdMS_TO_TICKS( 20 ) );                       /* the sensor needs 1 ms after power-up */
    if( prvI2cRecover() ) prvShtStart();
    prvLoraStart();
    {
        uint16_t ms;
        ( void ) prvLoraSend( "HELLO SHT40", 11, &ms );
    }

    TickType_t xNext = xTaskGetTickCount();
    uint32_t ulAsked = 0;
    for( ; ; )
    {
        uint32_t w[ 2 ] = { 0, 0 };
        uint32_t st = SHT_OK, tries;
        for( tries = 0; tries < SHT_TRIES; tries++ )           /* a disturbed transfer: free the bus, try again */
        {
            if( tries != 0 )
            {
                ( void ) prvI2cRecover();
                vTaskDelay( pdMS_TO_TICKS( 20 ) );
                if( st == SHT_NO_ANSWER && prvShtFind() && ulShtSerial == 0 ) prvShtStart();   /* plugged in late */
            }
            st = prvShtCommand( SHT_MEASURE, WAIT_TICKS( 9u ), w );   /* T and RH at once: 8.3 ms at most */
            if( st == SHT_OK ) break;
        }
        ev.ucRetries = ( uint8_t ) ( st == SHT_OK ? tries : SHT_TRIES - 1u );

        ev.ucKind = EV_MEASURE;
        ev.ucStatus = ( uint8_t ) st;
        ev.ucAsked = ( uint8_t ) ( ( ulAsked & ASK_READ ) != 0 );
        ev.ulNumber = ++ulNumber;
        ev.ulSeconds = xTaskGetTickCount() / configTICK_RATE_HZ;
        ev.usRawT = ( uint16_t ) w[ 0 ];
        ev.usRawRH = ( uint16_t ) w[ 1 ];
        if( st == SHT_OK ) prvConvert( &ev );

        {                                                  /* the radio line: "SHT 3 20 23.45 41.27" */
            static char line[ 48 ];
            char * r = prvPutStr( line, "SHT " );
            r = prvPutUint( r, ev.ulNumber );
            r = prvPutStr( r, " " );
            r = prvPutUint( r, ev.ulSeconds );
            r = prvPutStr( r, " " );
            if( st == SHT_OK )
            {
                r = prvPutFix2( r, ev.fTemp );
                r = prvPutStr( r, " " );
                r = prvPutFix2( r, ev.fHum );
            }
            else
            {
                r = prvPutStr( r, "ERR " );
                r = prvPutStr( r, pcShtShort[ st ] );
            }
            ev.usAirMs = 0;
            ev.ucLora = ( uint8_t ) prvLoraSend( line, ( uint32_t ) ( r - line ), &ev.usAirMs );
        }
        while( xQueueSend( xEventQueue, &ev, portMAX_DELAY ) != pdPASS ) { }

        /* when the next periodic reading is due: one period after the previous periodic one ("read" does not move
         * it), or one period from now when the period has just been changed */
        const TickType_t xPeriod = pdMS_TO_TICKS( ulPeriodS * 1000u );
        if( ( ulAsked & ASK_PERIOD ) != 0 ) xNext = xTaskGetTickCount() + xPeriod;
        else if( ulAsked == 0 ) xNext += xPeriod;
        ulAsked = 0;
        for( ; ; )
        {
            const TickType_t now = xTaskGetTickCount();
            if( ( int32_t ) ( xNext - now ) <= 0 )
            {
                if( ( int32_t ) ( now - xNext ) > ( int32_t ) xPeriod ) xNext = now;   /* far behind: start again */
                break;
            }
            if( xTaskNotifyWait( 0, ~0u, &ulAsked, xNext - now ) == pdPASS && ulAsked != 0 ) break;
        }
    }
}


/* seconds as "h:mm:ss" */
static char * prvPutClock( char * d, uint32_t s )
{
    d = prvPutUint( d, s / 3600u );
    *d++ = ':';
    *d++ = ( char ) ( '0' + s / 600u % 6u ); *d++ = ( char ) ( '0' + s / 60u % 10u );
    *d++ = ':';
    *d++ = ( char ) ( '0' + s / 10u % 6u ); *d++ = ( char ) ( '0' + s % 10u );
    *d = 0;
    return d;
}

/* v as "0x" and n hex digits */
static __attribute__( ( noinline ) ) char * prvPutHex( char * d, uint32_t v, int n )
{
    d = prvPutStr( d, "0x" );
    for( int k = 4 * ( n - 1 ); k >= 0; k -= 4 ) *d++ = "0123456789abcdef"[ ( v >> k ) & 15u ];
    *d = 0;
    return d;
}

/* ================================================================================================= the screens */

/* 160 x 80. Lines 0-31: the temperature (font twice the size), 32-63: the humidity, 64-79: number, time, status. */

static Event_t xLast;                      /* the last reading */
static int iShown;                         /* 0: the start screen, 1: the readings screen (its labels are drawn) */

static void prvDrawWelcome( void )
{
    static char line[ 24 ];
    prvLcdFill( 0, 0, LCD_W, 16, NAVY );
    prvLcdText( 0, 0, " SHT40 -> LoRa", 1, YELLOW, NAVY );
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
    prvLcdText( 0, 64, "Reading the sensor", 1, WHITE, BLACK );
}

/* text right-aligned in a field of n characters (font size s) ending at x */
static void prvLcdRight( uint32_t x, uint32_t y, const char * t, uint32_t n, uint32_t s, uint16_t fg )
{
    static char pad[ 12 ];
    uint32_t len = 0;
    while( t[ len ] != 0 ) len++;
    uint32_t k = 0;
    while( k + len < n && k < sizeof( pad ) - 1 ) pad[ k++ ] = ' ';
    pad[ k ] = 0;
    x = prvLcdText( x - n * 8 * s, y, pad, s, fg, BLACK );
    prvLcdText( x, y, t, s, fg, BLACK );
}

static void prvDrawReadings( void )
{
    static char line[ 40 ];
    if( !iShown )                                          /* labels and units, once */
    {
        prvLcdFill( 0, 0, LCD_W, LCD_H, BLACK );
        prvLcdText( 96, 0, "\x7f" "C", 2, ORANGE, BLACK ); /* 0x7f: the degree sign (prvLcdChar) */
        prvLcdText( 128, 8, "temp", 1, GREY, BLACK );
        prvLcdText( 112, 32, "%", 2, CYAN, BLACK );
        prvLcdText( 128, 40, " RH", 1, GREY, BLACK );
        iShown = 1;
    }
    const int ok = xLast.ucStatus == SHT_OK;
    if( ok ) prvPutFix2( line, xLast.fTemp ); else prvPutStr( line, "--.--" );
    prvLcdRight( 96, 0, line, 6, 2, ok ? ORANGE : GREY );
    if( ok ) prvPutFix2( line, xLast.fHum ); else prvPutStr( line, "--.--" );
    prvLcdRight( 96, 32, line, 6, 2, ok ? CYAN : GREY );

    /* status line, 20 characters: "#12 0:02:00" on the left, "every 10s" or the error on the right */
    static char right[ 16 ];
    char * e = prvPutStr( line, "#" );
    e = prvPutUint( e, xLast.ulNumber );
    e = prvPutStr( e, " " );
    e = prvPutClock( e, xLast.ulSeconds );
    if( ok ) { char * q = prvPutStr( right, "every " ); q = prvPutUint( q, ulPeriodS ); prvPutStr( q, "s" ); }
    else prvPutStr( right, pcShtShort[ xLast.ucStatus ] );
    uint32_t nr = 0;
    while( right[ nr ] != 0 ) nr++;
    while( e < line + 20 - nr - 1 ) *e++ = ' ';
    *e++ = ' ';
    prvPutStr( e, right );
    line[ 20 ] = 0;
    prvLcdText( 0, 64, line, 1, ok ? WHITE : RED, BLACK );
}

static void prvRedraw( void )
{
#ifdef NO_LCD
    return;
#endif
    if( xLast.ulNumber != 0 && !iSearching ) prvDrawReadings(); else { iShown = 0; prvDrawWelcome(); }
    prvLcdWaitIdle();
}

/* ============================================================================================== display task */

static char pcLines[ LINE_BUFS ][ LINE_LEN ];
static uint32_t ulLog = 1;                 /* 1: each reading is printed on the terminal */

#define PROMPT       "> "
#define ASYNC        "\r\x1b[K"            /* starts a report that comes on its own: clears the prompt line first */

static const char pcHelp[] =
    "Commands:\r\n"
    "  read        measure and transmit now (with details)\r\n"
    "  period <s>  a reading every s seconds (2 to 3600, default 10)\r\n"
    "  log on|off  print each reading here, or not\r\n"
    "  pos <k>     LCD placement k (1 to 4); pos: the one in use\r\n"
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

/* "#3  0:00:20  T = 23.45 C  RH = 41.27 %" (+ details) */
static char * prvPutReading( char * r, const Event_t * e, int details )
{
    r = prvPutStr( r, "#" );
    r = prvPutUint( r, e->ulNumber );
    r = prvPutStr( r, "  " );
    r = prvPutClock( r, e->ulSeconds );
    if( e->ucStatus != SHT_OK )
    {
        r = prvPutStr( r, "  sensor error: " );
        r = prvPutStr( r, pcShtShort[ e->ucStatus ] );
        r = prvPutStr( r, " (check P5: 3V3 col 1, GND 2, SCL 3, SDA 4)" );
        return prvPutStr( r, "\r\n" );
    }
    r = prvPutStr( r, "  T = " ); r = prvPutFix2( r, e->fTemp );
    r = prvPutStr( r, " C  RH = " ); r = prvPutFix2( r, e->fHum );
    r = prvPutStr( r, " %" );
    if( e->ucLora != LORA_OK )                             /* the radio did not send it */
    {
        r = prvPutStr( r, "  (LoRa: " );
        r = prvPutStr( r, pcLoraState[ e->ucLora ] );
        r = prvPutStr( r, ")" );
    }
    if( e->ucRetries != 0 )                                /* the wiring is marginal: show it */
    {
        r = prvPutStr( r, "  (" );
        r = prvPutUint( r, e->ucRetries );
        r = prvPutStr( r, e->ucRetries == 1 ? " retry)" : " retries)" );
    }
    if( details )
    {
        r = prvPutStr( r, "\r\n    (sensor words T " ); r = prvPutHex( r, e->usRawT, 4 );
        r = prvPutStr( r, ", RH " ); r = prvPutHex( r, e->usRawRH, 4 );
        r = prvPutStr( r, "; SHT40 at " ); r = prvPutHex( r, ulShtAddr, 2 );
        r = prvPutStr( r, ", serial " ); r = prvPutHex( r, ulShtSerial, 8 );
        r = prvPutStr( r, "; FPU " ); r = prvPutUint( r, e->ulFpuCycles );
        r = prvPutStr( r, " cycles)\r\n    (LoRa: " ); r = prvPutStr( r, pcLoraState[ e->ucLora ] );
        if( e->ucLora == LORA_OK ) { r = prvPutStr( r, ", TxDone after " ); r = prvPutUint( r, e->usAirMs ); r = prvPutStr( r, " ms" ); }
        r = prvPutStr( r, "; SX1278 version " ); r = prvPutHex( r, ulLoraVersion, 2 );
        r = prvPutStr( r, ")" );
    }
    return prvPutStr( r, "\r\n" );
}

/* Executes one command line; all output goes through prvSay. Returns 1 when the reply comes later (read). */
static int prvExecute( char * pcLine )
{
    static char reply[ 160 ];
    char * r;

    for( char * p = pcLine; *p != 0; p++ ) *p = prvLower( *p );
    while( *pcLine == ' ' || *pcLine == '\t' ) pcLine++;
    char * e = pcLine;
    while( *e != 0 ) e++;
    while( e > pcLine && ( e[ -1 ] == ' ' || e[ -1 ] == '\t' ) ) *--e = 0;

    if( *pcLine == 0 ) return 0;

    if( prvStrEq( pcLine, "help" ) || prvStrEq( pcLine, "?" ) )
    {
        prvSay( pcHelp );
        return 0;
    }

    if( prvStrEq( pcLine, "read" ) )
    {
        xTaskNotify( xSensorTask, ASK_READ, eSetBits );
        return 1;                                          /* the reading comes as an event */
    }

    if( prvStrEq( pcLine, "log on" ) || prvStrEq( pcLine, "log off" ) )
    {
        ulLog = pcLine[ 5 ] == 'n';
        prvSay( ulLog ? "log: each reading is printed here\r\n" : "log: readings only on the LCD (read still prints)\r\n" );
        return 0;
    }

    if( pcLine[ 0 ] == 'p' && pcLine[ 1 ] == 'e' && pcLine[ 2 ] == 'r' && pcLine[ 3 ] == 'i' && pcLine[ 4 ] == 'o'
        && pcLine[ 5 ] == 'd' && ( pcLine[ 6 ] == ' ' || pcLine[ 6 ] == 0 ) )
    {
        const char * a = pcLine + 6;
        while( *a == ' ' ) a++;
        uint32_t v = 0, n = 0;
        while( *a >= '0' && *a <= '9' && n < 6 ) { v = v * 10u + ( uint32_t ) ( *a++ - '0' ); n++; }
        if( n == 0 && *a == 0 )
        {
            r = prvPutStr( reply, "period: " ); r = prvPutUint( r, ulPeriodS ); prvPutStr( r, " s\r\n" );
        }
        else if( n == 0 || *a != 0 || v < PERIOD_MIN || v > PERIOD_MAX )
        {
            prvPutStr( reply, "period takes a number of seconds from 2 to 3600\r\n" );
        }
        else
        {
            ulPeriodS = v;
            xTaskNotify( xSensorTask, ASK_PERIOD, eSetBits );
            r = prvPutStr( reply, "period: " ); r = prvPutUint( r, v ); prvPutStr( r, " s, starting now\r\n" );
        }
        prvSay( reply );
        return 0;
    }

    if( prvStrEq( pcLine, "turn" ) )
    {
        ulTurn ^= 1u;
        if( !iSearching )
        {
            prvLcdCmdData( 0x36, &ucMadctl[ ulTurn ], 1 );
            iShown = 0;
            prvRedraw();
        }
        prvSay( ulTurn ? "LCD picture: turned by 180 degrees\r\n" : "LCD picture: normal\r\n" );
        return 0;
    }

    if( pcLine[ 0 ] == 'p' && pcLine[ 1 ] == 'o' && pcLine[ 2 ] == 's' && ( pcLine[ 3 ] == ' ' || pcLine[ 3 ] == 0 ) )
    {
        const char * a = pcLine + 3;
        while( *a == ' ' ) a++;
        if( *a == 0 )
        {
            r = prvPutStr( reply, iSearching ? "LCD: searching, now at placement " : "LCD: placement " );
        }
        else if( a[ 0 ] >= '1' && a[ 0 ] < '1' + N_PLACE && a[ 1 ] == 0 )
        {
            iShown = 0;
            prvLcdStart( ( uint32_t ) ( a[ 0 ] - '1' ) );
            prvRedraw();
            r = prvPutStr( reply, "LCD: placement " );
        }
        else
        {
            prvSay( "pos takes a number from 1 to 4\r\n" );
            return 0;
        }
        r = prvPutUint( r, ulPlace + 1 );
        r = prvPutStr( r, " (" );
        r = prvPutStr( r, pcPlaceName[ ulPlace ] );
        prvPutStr( r, ")\r\n" );
        prvSay( reply );
        return 0;
    }

    r = prvPutStr( reply, "unknown command '" );
    r = prvPutStr( r, pcLine );
    prvPutStr( r, "': type help\r\n" );
    prvSay( reply );
    return 0;
}

static void prvShowReading( const Event_t * ev, int iAnswer )
{
    static char reply[ 200 ];
    xLast = *ev;
    LED = ( ev->ucStatus == SHT_OK ) ? LED_GREEN : LED_RED;
    if( !iSearching ) prvRedraw();
    if( iAnswer )                                          /* the answer to "read": then the prompt */
    {
        prvPutReading( reply, ev, 1 );
        prvSay( reply );
        prvSay( PROMPT );
    }
    else if( ulLog )                                       /* a report on its own: the console puts back the prompt */
    {
        prvPutReading( prvPutStr( reply, ASYNC ), ev, 0 );
        prvSay( reply );
    }
}

static void vDisplayTask( void * pvParameters )
{
    Event_t ev;
    uint32_t next = 0;                                     /* the next placement to try while searching */
    int iWaitingRead = 0;                                  /* "read" typed: its reading is the answer */
    ( void ) pvParameters;

    LED = LED_BLUE;
    iShown = 0;
    prvLcdStart( DEFAULT_PLACE );
    prvRedraw();
    prvSay( PROMPT );

    for( ; ; )
    {
        if( iSearching )
        {
            /* show "This is placement k" at placement k, then wait 3 s for an event. Not while the user is typing a
             * line: starting a placement takes 0.3 s, during which the keyboard is not read. */
            if( ulTyping == 0 )
            {
                prvLcdStart( next );
                prvRedraw();
                next = ( next + 1u ) % N_PLACE;
            }
            if( xQueueReceive( xEventQueue, &ev, pdMS_TO_TICKS( 3000 ) ) != pdPASS ) continue;
        }
        else
        {
            /* (portMAX_DELAY is a very long finite wait here, hence the loop.) */
            while( xQueueReceive( xEventQueue, &ev, portMAX_DELAY ) != pdPASS ) { }
        }
        if( ev.ucKind == EV_MEASURE )
        {
            prvShowReading( &ev, iWaitingRead && ev.ucAsked );
            if( ev.ucAsked ) iWaitingRead = 0;
        }
        else
        {
            if( prvExecute( pcLines[ ev.ucLine ] ) ) iWaitingRead = 1;
            else prvSay( PROMPT );
        }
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
    "\r\nFreeRTOS " tskKERNEL_VERSION_NUMBER " on RV32IMF, iCESugar-Pro: SHT40 temperature and humidity -> LCD, LoRa "
    "433 MHz. help for commands.\r\n";

/* The receiver holds one byte, so the loop must come back to it within one byte time (10 bits: 2170 cycles at
 * 115200 baud and 25 MHz) whenever the other tasks wait. Everything between two looks is short: one byte of
 * output, one character of line editing, a tick interrupt, or handing a line to the display task. The sensor task
 * takes the processor for about 0.4 ms per I2C transfer (bit by bit), three transfers per reading: fine for typing,
 * not for pasting long text. */
static void vConsoleTask( void * pvParameters )
{
    uint8_t ucCur = 0;                    /* the line buffer being typed into */
    char * pcLine = pcLines[ 0 ];
    uint32_t ulLen = 0;
    int lastWasCR = 0;
    int escape = 0;                       /* 1: after ESC, 2: inside ESC [ ... (arrow keys etc.): ignored */
    const char * pcReply = pcBanner;      /* the text being sent, NULL: none */
    int fromDisplay = 0;                  /* 1: pcReply is the display task's: tell it when it has gone out */
    int async = 0;                        /* 1: pcReply is a report on its own: put the prompt and the line back */
    Event_t ev = { 0 };
    ( void ) pvParameters;
    ev.ucKind = EV_LINE;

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
                    ev.ucLine = ucCur;
                    if( xQueueSend( xEventQueue, &ev, 0 ) == pdPASS )
                    {
                        ucCur = ( uint8_t ) ( ( ucCur + 1u ) % LINE_BUFS );   /* this one now belongs to the display */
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
                    if( async )                              /* the prompt and the line being typed, again */
                    {
                        async = 0;
                        prvEcho( PROMPT );
                        pcLine[ ulLen ] = 0;
                        prvEcho( pcLine );
                    }
                    if( fromDisplay )                        /* its buffer is free again */
                    {
                        fromDisplay = 0;
                        xTaskNotifyGive( xDisplayTask );
                    }
                }
            }
            else if( ulEchoTail != ulEchoHead )
            {
                UART_TX = ( uint8_t ) pcEcho[ ulEchoTail++ % ECHO_SIZE ];
            }
            else if( xQueueReceive( xReplyQueue, &pcReply, 0 ) == pdPASS )
            {
                fromDisplay = 1;
                async = pcReply[ 0 ] == '\r' && pcReply[ 1 ] == 0x1b;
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
    I2C = I2C_SCL | I2C_SDA;                         /* I2C bus idle */
    __asm volatile ( "csrw mtvec, %0" : : "r" ( freertos_risc_v_trap_handler ) );

    xEventQueue = xQueueCreate( LINE_QUEUE, sizeof( Event_t ) );
    xReplyQueue = xQueueCreate( 1, sizeof( const char * ) );
    configASSERT( xEventQueue != NULL && xReplyQueue != NULL );

    xTaskCreate( vSensorTask,  "sensor",  192, NULL, 3, &xSensorTask );
    xTaskCreate( vDisplayTask, "display", 256, NULL, 2, &xDisplayTask );
    xTaskCreate( vConsoleTask, "console", 192, NULL, 1, NULL );

    vTaskStartScheduler();          /* does not return */
    prvFault();
    return 0;
}
