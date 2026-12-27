# Current task

## Active milestone
- **M4** (TARGET v3 section 13): all 11 saves 30d PASS; 1-year simulation state matches oracle through tick 28290 (year end); remaining V2 chunk writer gaps for INDY/CITY/ENGN/PLYR (histories, valid_history, engine aging, company finance), then 1-year parity on all 11 saves, recorded session replay, structure replacement.

## Current divergence
- `python3 tools/bisect temperate 365` -> first divergence tick 28290 chunk INDY object 0 field last_prod_year oracle=1951 blood=1950 (state matches; INDY writer only patches counter/produced history[0], not last_prod_year/valid_history/full histories/rate).
- Also need CITY supplied histories/valid_history, ENGN age/reliability, PLYR finance fields in writer; simulation-side monthly/yearly callbacks (town yearly house age, town/industry histories, competitor timeout/SRND, industry daily) now implemented.

## C++ files/functions in scope
- Save writer patches: `tools/game-run/main.blood` INDY/CITY/ENGN/PLYR fields; engine finance state for PLYR (`src/economy.cpp::CompaniesGenStatistics`, `CompaniesPayInterest`, `HandleEconomyFluctuations`, company finance update in `SubtractMoneyFromCompany`); calendar engine monthly aging (`src/engine.cpp::CalendarEnginesMonthlyLoop`, `CalcEngineReliability`).

## Blood files touched recently
- `engine/tileloop.blood` (house rebuild branch, time_until_rebuild, 2x2 north/rebuild tile), `engine/town_growth.blood` (road_types_allow_house_here no-road case), `engine/town.blood` (town_monthly/town_yearly), `engine/industry_production.blood`/game-run (industry_day), `engine/command.blood` (competitor timeout), `saveload/randomizer_sl.blood` (SRND), `saveload/industry_sl.blood` (IBLD), `tools/game-run/main.blood` (monthly/yearly callbacks, CITY/IBLD/ECMY/SRND/DATE patches).

## DONE / IN PROGRESS
- DONE: M4 30d all 11 saves PASS; 1-year simulation divergence fixed through tick 28290 (was 8029): house rebuild/2x2 tile, town monthly/yearly, industry daily, competitor timeout/SRND, engine aging pending writer; `sh tools/check-all` green; `python3 tools/progress` -> STATE-VERIFIED 10/482.
- IN PROGRESS: 1-year V2 chunk writer gaps.

## Exact next command
`python3 tools/bisect temperate 365`
