#include "stdafx.h"
#include "misc/history_type.hpp"
#include "misc/history_func.hpp"
#include "timer/timer_game_economy.h"
#include <cstdio>
uint8_t TimerGameEconomy::month = 0;
int main() {
    for (unsigned i = 0; i < 10000; i++) {
        uint64_t mask = ((uint64_t)i * 2654435761ULL) ^ ((uint64_t)i << 32);
        unsigned cur = (i * 7u) % 24u;
        const HistoryRange &hr = (i % 3 == 0) ? HISTORY_MONTH : (i % 3 == 1) ? HISTORY_QUARTER : HISTORY_YEAR;
        UpdateValidHistory(mask, hr, cur);
        TimerGameEconomy::month = (uint8_t)((i * 11u) % 12u);
        unsigned age = (i * 13u) % 30u;
        bool valid = IsValidHistory(mask, hr, age);
        printf("%llu %u %u %u %d\n", (unsigned long long)mask, cur, (unsigned)age, (unsigned)TimerGameEconomy::month, (int)valid);
    }
    return 0;
}
