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
| `GameMode` | `src/openttd.h` | `engine::GameMode` |
| `TimerGame<T>::Trigger/Priority/TPeriod` | `timer_game_common.h` | `engine::Trigger/Priority/TimerPeriod` |
| `TimerManager<T>::RegisterTimer/UnregisterTimer/ChangeRegisteredTimerPeriod/GetTimers` | `timer_manager.h` | `engine::TimerManager` methods + `snapshot` |
| `IntervalTimer<T>::Elapsed`, `TimeoutTimer<T>::Elapsed` (game timers) | `timer_game_economy.cpp`, `timer_game_calendar.cpp` | `TimerManager.dispatch_trigger` |
| `IntervalTimer<T>::SetInterval`, `TimeoutTimer<T>::Reset/Abort/HasFired` | `timer.h` | `TimerManager.set_interval/timeout_reset/timeout_reset_with_timeout/timeout_abort/timeout_has_fired` |
| `TimerManager<TimerGameEconomy>::Elapsed` | `timer_game_economy.cpp` | `engine::EconomyTimer` + `economy_timer_elapsed` |
| `TimerManager<TimerGameCalendar>::Elapsed` | `timer_game_calendar.cpp` | `engine::CalendarTimer` + `calendar_timer_elapsed` |

Notes:
- Year 0 is a leap year in OpenTTD's Gregorian rule (`0 % 400 == 0`), so date 365 is
  31 Dec of year 0 and date 366 is 1 Jan of year 1.
- The timer manager, interval/timeout registration and day/week/month/quarter/year
  trigger dispatch are ported. Concrete game callbacks (town growth, industry
  production, vehicle aging, ...) arrive with their respective subsystems.
- C2 evidence: `/tmp/calendar_verify /workspace/openttd-blood` verifies the
  economy and calendar date/fract/year/month fields and tick counts at 30 days
  and 1 year for all 11 corpus saves against the oracle goldens
  (`timers verified: 11/11`). `blood test` covers trigger ordering and
  dispatch in `engine/timers.blood` and `engine/calendar.blood`.
