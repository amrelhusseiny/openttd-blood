# Current task

## Active milestone
- **M4** (TARGET v3 section 13): Vehicles/transport using V2 loop on vehicle saves: all 11 saves now identical at 30 days; next 1 year on all 11 saves, recorded session replay, replace invented structures.
- M3d DONE: C3-C6 PASS, T1-T4 done, golden manifest in place.

## Current divergence
- All 11 saves 30 days V2 PASS (`V2 SAVE OK` temperate 1d/30d, arctic, flat, steep, town_industry, toyland, tropic, rail, road, ship, aircraft 30d).
- 1-year runs diverge at tick 3574 (first month boundary) with DATE random_state; monthly industry/town/station/economy callbacks are missing from the game-run loop.

## C++ files/functions in scope
- Next: monthly callbacks in game-run loop (`src/industry_cmd.cpp::_economy_industries_monthly`, station monthly goods status, town monthly, economy monthly) to reach 1-year parity; then vehicle movement/orders/cargo/linkgraph and replace invented structures per TARGET M4; recorded session replay.

## Blood files touched recently
- `engine/rail.blood` (`tile_loop_rail` grass/fences), `engine/station.blood` (loaded stations, `on_tick_station_once`, `animate_airport_tile`, airport acceptance RNG), `engine/tileloop.blood` (rail/station dispatch), `engine/train.blood` (aircraft tick base, all-vehicle day procs), `saveload/station_sl.blood` (accessors), `tools/game-run/main.blood` (stations load/output/tick/STNN patch).

## DONE / IN PROGRESS
- DONE: M4 all 11 saves 30-day V2 PASS (`verify_save.py` now covers rail/road/ship/aircraft 30d); `sh tools/check-all` green; `python3 tools/progress` -> STATE-VERIFIED 10/482, 12 passing V2 runs.
- IN PROGRESS: M4 1-year parity and remaining transport systems.

## Exact next command
`python3 tools/bisect temperate 365`
