# Current task

## Active milestone
- **M4** (TARGET v3 section 13): 30-day and 1-year V2 parity PASS on all 11 corpus saves (state + 62/62 chunks). Remaining M4 work: recorded session replay parity, unfreeze/close C9, start C10, and replace invented structures (OrderList, cargo lists, GoodsEntry, RoadStop).

## Current divergence
- None for the 11 corpus saves at 30d or 365d; `python3 tools/bisect <save> 365` reports `BISECT OK` for all 11.

## C++ files/functions in scope
- Recorded-session replay and structure replacement: `src/order_cmd.cpp`/OrderList, cargo packet/list structures, `src/station_cmd.cpp` GoodsEntry, `src/roadveh_cmd.cpp` RoadStop consumers; C9/C10 vehicle work now unfrozen.

## Blood files touched recently
- Finance/state callbacks: `engine/command.blood` (CompanyEconomyEntry, yearly_expenses, CompaniesGenStatistics, CompaniesPayInterest, company yearly rotate), `engine/engines.blood` (calendar monthly aging), `engine/history.blood` (town supplied history rotate), `engine/town.blood` (town yearly house aging, monthly history/growth), `engine/subsidy.blood` (subsidy state/monthly).
- Save readers/writers: `saveload/writer_sl.blood` (PLYR finance, ENGN, SUBS), `saveload/company_sl.blood`, `saveload/industry_sl.blood`, `saveload/randomizer_sl.blood`, `tools/game-run/main.blood` (INDY/CITY/ENGN/PLYR/SUBS runtime serialization and month/year callbacks).
- Verification: `tools/game-run/verify_save.py` now includes 365-day cases for all 11 saves.

## DONE / IN PROGRESS
- DONE: all 11 saves PASS V2 at 30 days and 365 days (`state=ok`, 62/62 chunks); `sh tools/check-all` green; `python3 tools/progress` -> STATE-VERIFIED 14/482, passing_runs=23.
- IN PROGRESS: recorded session replay / invented structure replacement for M4.

## Exact next command
`grep -rn "recordings\|replay" docs tools TARGET.md | head -60`
