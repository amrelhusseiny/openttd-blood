#include "stdafx.h"
#include "core/overflowsafe_type.hpp"
#include <cstdio>
int main() {
    const int64_t edge[] = {INT64_MIN, INT64_MIN + 1, -1000000000000LL, -2, -1, 0, 1, 2, 1000000000000LL, INT64_MAX - 1, INT64_MAX};
    for (unsigned i = 0; i < 10000; i++) {
        int64_t a = (i < 11) ? edge[i] : (int64_t)((uint64_t)i * 11400714819323198485ULL);
        int64_t b = (i < 11) ? edge[10 - i] : (int64_t)((uint64_t)(i * 37u + 11u) * 2654435761ULL);
        int factor = (int)((i % 9u) - 4u);
        OverflowSafeInt<int64_t> x(a);
        x += b;
        OverflowSafeInt<int64_t> y(a);
        y -= b;
        OverflowSafeInt<int64_t> z(a);
        z *= factor;
        OverflowSafeInt<int64_t> n = -OverflowSafeInt<int64_t>(a);
        printf("%lld %lld %lld %lld\n", (long long)x.base(), (long long)y.base(), (long long)z.base(), (long long)n.base());
    }
    return 0;
}
