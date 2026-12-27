#include "stdafx.h"
#include "core/math_func.hpp"
#include <cstdio>
int main() {
    for (unsigned i = 0; i < 10000; i++) {
        uint32_t num = i == 0 ? 0u : i == 1 ? 0xFFFFFFFFu : (uint32_t)(i * 2654435761u);
        printf("%u %u\n", num, IntSqrt(num));
    }
    for (int i = 0; i < 10000; i++) {
        int a = (int)((i * 37) % 2001) - 1000;
        int b = (int)((i * 91) % 31) + 1;
        if ((i & 1) != 0) b = -b;
        printf("%d %d %d\n", a, b, DivideApprox(a, b));
    }
    return 0;
}
