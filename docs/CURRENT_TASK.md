# Current task

## Active milestone
- **M4** (TARGET v3 section 13): all 11 saves identical at 30 days; next 1-year parity on all 11 saves, recorded session replay, replace invented structures.
- M3d DONE: C3-C6 PASS, T1-T4 done, golden manifest in place.

## Current divergence
- All 11 saves 30 days V2 PASS (`V2 SAVE OK` 12 runs in check-all).
- 1-year temperate: first divergence tick 8029 chunk MAPO byte[2033] oracle=0xf2 blood=0xdd (after monthly callbacks fixed RNG through months; now tile/map divergence likely town/industry/quarterly or quarterly company/station state).

## C++ files/functions in scope
- 1-year monthly callbacks: company PayInterest base + subsidy RandomRange base + town monthly growth base implemented; next port full town monthly history/rating, subsidy route RNG if triggered, quarterly company statistics, and fix tick 8029 MAPO divergence; then verify 1-year all 11 saves.

## Blood files touched recently
- `engine/command.blood` (company_monthly, subsidy_monthly, economy_interest_rate), `engine/town.blood` (pub update_town_growth, town_monthly), `engine/station.blood` (station_monthly), `saveload/economy_sl.blood` (interest_rate), `tools/game-run/main.blood` (monthly callbacks), `tools/coverage_build.py` (unique temp IR dir).

## DONE / IN PROGRESS
- DONE: M4 all 11 saves 30d V2 PASS; monthly callback base restores 1-year RNG parity past first months; `sh tools/check-all` green; `python3 tools/progress` -> STATE-VERIFIED 10/482.
- IN PROGRESS: M4 1-year parity (first divergence tick 8029 MAPO) and remaining transport systems.

## Exact next command
`python3 tools/bisect temperate 365`
