#include <stdint.h>
typedef int32_t __int32_t; typedef uint32_t __uint32_t; typedef uint8_t __uint8_t; typedef int16_t __int16_t; typedef uint16_t __uint16_t;
#define NAN       (__builtin_nanf(""))
#define INFINITY  (__builtin_inff())
#define HUGE_VALF (__builtin_huge_valf())
#define isnan(x)  __builtin_isnan(x)
#define isinf(x)  __builtin_isinf(x)
#define isfinite(x) __builtin_isfinite(x)
#define signbit(x) __builtin_signbit(x)
#define fpclassify(x) __builtin_fpclassify(0, 1, 4, 3, 2, x)
#define FP_NAN 0
#define FP_INFINITE 1
#define FP_ZERO 2
#define FP_SUBNORMAL 3
#define FP_NORMAL 4
float sqrtf(float); float powf(float, float); float expf(float); float logf(float); float log2f(float); float log10f(float);
float sinf(float); float cosf(float); float tanf(float); float asinf(float); float acosf(float); float atanf(float);
float atan2f(float, float); float floorf(float); float ceilf(float); float truncf(float); float fmodf(float, float);
float frexpf(float, int *); float ldexpf(float, int); float modff(float, float *); float nearbyintf(float);
float roundf(float); float copysignf(float, float); float fabsf(float); float coshf(float); float sinhf(float);
float tanhf(float); float expm1f(float); float log1pf(float); float acoshf(float); float asinhf(float); float atanhf(float);
float erff(float); float erfcf(float); float tgammaf(float); float lgammaf(float); float exp2f(float); float cbrtf(float);
float scalbnf(float, int); double pow(double, double); double nan(const char *); float nanf(const char *);
