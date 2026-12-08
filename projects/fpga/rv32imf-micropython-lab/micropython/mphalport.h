#include <stdint.h>
// mtime of the CLINT counts microseconds
#define MP_HAL_MTIME (*(volatile uint32_t *)0x0200bff8)
static inline mp_uint_t mp_hal_ticks_ms(void) { return MP_HAL_MTIME / 1000; }
static inline mp_uint_t mp_hal_ticks_us(void) { return MP_HAL_MTIME; }
static inline void mp_hal_set_interrupt_char(char c) { (void)c; }
