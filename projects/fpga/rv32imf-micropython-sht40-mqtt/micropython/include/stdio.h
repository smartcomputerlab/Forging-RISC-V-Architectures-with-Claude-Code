#include <stddef.h>
#include <stdarg.h>
typedef struct _FILE FILE;
int printf(const char *fmt, ...);
int vprintf(const char *fmt, va_list ap);
int snprintf(char *s, size_t n, const char *fmt, ...);
int vsnprintf(char *s, size_t n, const char *fmt, va_list ap);
int putchar(int c);
int puts(const char *s);
#define SEEK_SET 0
#define SEEK_CUR 1
#define SEEK_END 2
