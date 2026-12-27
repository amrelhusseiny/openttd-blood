#include "stdafx.h"
#include "core/utf8.hpp"
#include <cstdio>
int main() {
    for (uint32_t i = 0; i < 10000; i++) {
        char32_t c = i == 0 ? 0 : i == 1 ? 0x10FFFF : i == 2 ? 0x110000 : (char32_t)((i * 2654435761u) % 0x120000u);
        auto e = EncodeUtf8(c);
        uint32_t packed = 0;
        for (size_t k = 0; k < e.second; k++) packed |= (uint32_t)(unsigned char)e.first[k] << (8 * k);
        std::string_view sv(e.first, e.second);
        auto d = DecodeUtf8(sv);
        printf("%u %u %u %zu %u\n", (uint32_t)c, packed, (unsigned)e.second, d.first, (uint32_t)d.second);
    }
    const char *bad[] = {"", "\x80", "\xC0\x80", "\xE0\x80\x80", "\xF0\x80\x80\x80", "\xF4\x90\x80\x80", "\xED\xA0\x80", "\xC2", "\xE2\x82", "\xF0\x9F\x98\x80"};
    for (auto s : bad) {
        auto d = DecodeUtf8(std::string_view(s));
        printf("bad %zu %u\n", d.first, (uint32_t)d.second);
    }
    return 0;
}
