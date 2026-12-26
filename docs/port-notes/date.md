# Subsystem: date and game timers (`src/timer/*`)

Verified present in OpenTTD 16.0 (`vendor/openttd`, commit `c86acf0`):

| C++ item | File | Port |
|---|---|---|
| `TimerGame<T>::IsLeapYear` | `src/timer/timer_game_common.h` | `engine::is_leap_year` |
| `TimerGame<T>::DateAtStartOfYear` | `timer_game_common.h` | `engine::date_at_start_of_year` |
| `_month_date_from_year_day` (366 entries) | `timer_game_common.cpp` | `month_date_from_year_day` table literal in `engine/calendar.blood` |
| `_accum_days_for_month` (12 entries) | `timer_game_common.cpp` | `accum_days_for_month` |
| `TimerGame<T>::CalendarConvertDateToYMD` | `timer_game_common.cpp` | `engine::calendar_convert_date_to_ymd` |
| `TimerGame<T>::CalendarConvertYMDToDate` | `timer_game_common.cpp` | `engine::calendar_convert_ymd_to_date` |
| `TimerManager<TimerGameEconomy>::Elapsed` date fields | `timer_game_economy.cpp` | `engine::EconomyTimer` + `economy_timer_elapsed` |
| `TimerManager<TimerGameCalendar>::Elapsed` date fields | `timer_game_calendar.cpp` | `engine::CalendarTimer` + `calendar_timer_elapsed` |

Notes:
- Year 0 is a leap year in OpenTTD's Gregorian rule (`0 % 400 == 0`), so date 365 is
  31 Dec of year 0 and date 366 is 1 Jan of year 1.
- Timer callbacks (town growth, industry production, etc.) are not yet ported;
  this module currently ports the date/tick state transitions and conversion.
  Recorded as an incremental step toward C2.
