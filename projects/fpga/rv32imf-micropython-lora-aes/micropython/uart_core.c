#include <stdint.h>
#include "py/mpconfig.h"

#define UART_TX     (*(volatile uint32_t *)0x10000004)
#define UART_STATUS (*(volatile uint32_t *)0x10000008)   // bit 0: TX ready, bit 1: a byte waits (256-byte FIFO)
#define UART_RX     (*(volatile uint32_t *)0x1000000c)

int mp_hal_stdin_rx_chr(void) {
    while ((UART_STATUS & 2) == 0) {
    }
    return UART_RX & 0xff;
}

mp_uint_t mp_hal_stdout_tx_strn(const char *str, mp_uint_t len) {
    for (mp_uint_t i = 0; i < len; i++) {
        while ((UART_STATUS & 1) == 0) {
        }
        UART_TX = (uint8_t)str[i];
    }
    return len;
}
