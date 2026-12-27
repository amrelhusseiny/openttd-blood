#include "stdafx.h"
#include "core/geometry_func.hpp"
#include <cstdio>
int _current_text_dir = 0;
int main() {
    for (unsigned i = 0; i < 10000; i++) {
        Dimension d1{(uint32_t)(i * 17 % 1000), (uint32_t)(i * 29 % 1000)};
        Dimension d2{(uint32_t)(i * 31 % 1000), (uint32_t)(i * 13 % 1000)};
        auto dm = maxdim(d1, d2);
        Rect r1{(int)(i * 7 % 200) - 100, (int)(i * 11 % 200) - 100, (int)(i * 13 % 200) - 100, (int)(i * 17 % 200) - 100};
        Rect r2{(int)(i * 19 % 200) - 100, (int)(i * 23 % 200) - 100, (int)(i * 29 % 200) - 100, (int)(i * 31 % 200) - 100};
        if (i == 0) { r1 = Rect{}; r2 = Rect{}; }
        if (i == 1) { r1 = Rect{}; }
        if (i == 2) { r2 = Rect{}; }
        auto rb = BoundingRect(r1, r2);
        printf("%u %u %d %d %d %d %d %d\n", dm.width, dm.height, rb.left, rb.top, rb.right, rb.bottom, (int)IsEmptyRect(r1), (int)IsEmptyRect(r2));
    }
    return 0;
}
