#include <cstdint>
#include <cstdio>
#include <string>
#include <string_view>
#include <optional>
#include <span>
#include <charconv>
#include <format>
#include <cassert>
#include <type_traits>
#include <limits>
#include "core/string_consumer.hpp"
#include "debug_type.h"
void DebugPrint(Facility, Severity, std::string &&) {}

static void pb(std::string_view v) {
    std::printf(" %zu", v.size());
    for (unsigned char c : v) std::printf(" %u", c);
}

int main() {
    const char *seps = "ab";
    const char *chars = "a1";
    uint32_t st = 0x12345678u;
    for (uint32_t i = 0; i < 10000; i++) {
        st = st * 1664525u + 1013904223u;
        int len = (i < 6) ? (int)i : (int)(st % 13u);
        std::string src;
        for (int k = 0; k < len; k++) {
            st = st * 1664525u + 1013904223u;
            unsigned char b = (unsigned char)(st >> 24);
            if (i >= 6 && (k % 3) == 0) b = (unsigned char)("a1 -0x9Z"[((st >> 16) % 9u)]);
            src.push_back((char)b);
        }
        std::string_view sv(src);
        StringConsumer c(sv);
        std::printf("%u %d", i, len);
        auto u8 = c.PeekUint8(); std::printf(" %d %u", u8.has_value()?1:0, u8.value_or(0));
        auto u16 = c.PeekUint16LE(); std::printf(" %d %u", u16.has_value()?1:0, u16.value_or(0));
        auto u32 = c.PeekUint32LE(); std::printf(" %d %u", u32.has_value()?1:0, u32.value_or(0));
        auto u64 = c.PeekUint64LE(); std::printf(" %d %llu", u64.has_value()?1:0, (unsigned long long)u64.value_or(0));
        auto ch = c.PeekChar(); std::printf(" %d %u", ch.has_value()?1:0, (unsigned)(unsigned char)ch.value_or(0));
        auto utf = c.PeekUtf8(); std::printf(" %zu %u", utf.first, utf.second);
        uint64_t plen = (i % 17 == 0) ? std::string_view::npos : (uint64_t)(i % 15);
        pb(c.Peek(plen));
        uint64_t fl = c.Find("ab"); std::printf(" %llu", (unsigned long long)fl);
        uint64_t fu = c.FindUtf8((char32_t)0xE9); std::printf(" %llu", (unsigned long long)fu);
        uint64_t fi = c.FindCharIn(chars); std::printf(" %llu", (unsigned long long)fi);
        uint64_t fn = c.FindCharNotIn(chars); std::printf(" %llu", (unsigned long long)fn);
        for (int sep = 0; sep < 5; sep++) {
            pb(c.PeekUntil("ab", (StringConsumer::SeparatorUsage)sep));
        }
        for (int sep = 0; sep < 5; sep++) {
            pb(c.PeekUntilUtf8((char32_t)0xE9, (StringConsumer::SeparatorUsage)sep));
        }
        {
            StringConsumer d(sv);
            for (int sep = 0; sep < 5; sep++) {
                StringConsumer e(sv);
                pb(e.ReadUntilUtf8((char32_t)0xE9, (StringConsumer::SeparatorUsage)sep));
                std::printf(" %zu", e.GetBytesRead());
            }
            for (int sep = 0; sep < 5; sep++) {
                StringConsumer e(sv);
                e.SkipUntilUtf8((char32_t)0xE9, (StringConsumer::SeparatorUsage)sep);
                std::printf(" %zu", e.GetBytesRead());
            }
            int bases[4] = {0, 8, 10, 16};
            for (int bi = 0; bi < 4; bi++) {
                StringConsumer e(sv);
                e.SkipIntegerBase(bases[bi]);
                std::printf(" %zu", e.GetBytesRead());
            }
        }
        {
            StringConsumer e(sv);
            uint64_t sk = (i % 19 == 0) ? std::string_view::npos : (uint64_t)(i % 14);
            e.Skip(sk);
            std::printf(" %zu %d", e.GetBytesRead(), e.AnyBytesLeft()?1:0);
        }
        std::printf("\n");
    }
    return 0;
}
