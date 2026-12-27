#include "stdafx.h"
#include "debug.h"
#include "timer/timer_game_calendar.h"
#include <cstdio>
EnumIndexArray<Severity, Facility, Facility::End> _debug_level;
void DebugPrint(Facility, Severity, std::string &&) {}
int main() {
    for (unsigned i = 0; i < 10000; i++) {
        int32_t y = (int32_t)((i * 13u) % 10000u);
        uint8_t m = (uint8_t)((i * 7u) % 12u);
        uint8_t d = (uint8_t)((i * 11u) % 28u + 1u);
        auto date = TimerGameCalendar::ConvertYMDToDate(TimerGameCalendar::Year{y}, m, d);
        auto ymd = TimerGameCalendar::ConvertDateToYMD(date);
        printf("%d %u %u %d %d %u %u %d\n", y, m, d, date.base(), ymd.year.base(), ymd.month, ymd.day,
               (int)TimerGameCalendar::IsLeapYear(TimerGameCalendar::Year{y}));
    }
    return 0;
}
// Link stubs for unused timer registration code pulled in by timer_game_calendar.cpp.o.
int _game_mode;
char _settings_game[4096];
