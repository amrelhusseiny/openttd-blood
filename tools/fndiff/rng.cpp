#include "stdafx.h"
#include "debug.h"
#include "core/random_func.hpp"
#include <cstdio>
EnumIndexArray<Severity, Facility, Facility::End> _debug_level;
void DebugPrint(Facility, Severity, std::string &&) {}
int main() {
    Randomizer r;
    r.SetSeed(12345);
    for (unsigned i = 0; i < 10000; i++) {
        uint32_t v = r.Next();
        uint32_t lim = i == 0 ? 0 : i == 1 ? 1 : i == 2 ? 0xFFFFFFFFu : (i % 65535u) + 1u;
        uint32_t s = ScaleToLimit(v, lim);
        printf("%u %u\n", v, s);
    }
    return 0;
}
