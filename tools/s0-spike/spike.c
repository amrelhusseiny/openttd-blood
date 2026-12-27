#include <stdint.h>
extern int32_t blood_mul(int32_t a, int32_t b);
int32_t c_add(int32_t a, int32_t b) { return a + b; }
int32_t c_mul_via_blood(int32_t a, int32_t b) { return blood_mul(a, b); }
