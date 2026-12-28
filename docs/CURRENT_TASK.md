# Current task

## Active milestone
- **M3a** (TARGET v3 §13): `temperate` (temperate_default) 1 day identical full-state V2 dump.

## Current divergence
- None: `python3 tools/bisect temperate 1` -> `BISECT OK save=temperate days=1 tick=1354`;
  `python3 tools/game-run/verify_save.py` -> `V2 SAVE OK save=temperate days=1 chunks=62 state=ok`.

## C++ files/functions in scope
- `src/saveload/saveload.cpp`, `src/map.cpp`, `src/economy.cpp`, `src/company_cmd.cpp`,
  `src/town_cmd.cpp`, `src/industry_cmd.cpp`, `src/animated_tile.cpp`,
  `src/timer/timer_game_economy.cpp` (all currently match oracle for M3a; no fix needed).

## Blood files
- `tools/game-run/main.blood`, `saveload/writer_sl.blood`, and runtime state files exercised by
  the 1-day V2 run.

## DONE / IN PROGRESS
- DONE: M3a V2 loop on `temperate` (1 day full-state dump: state, map checksum, all 62 chunks identical).
- DONE: C9/M5 work frozen locally in `937b809` (`[WIP] C9/M5 WIP freeze`), no push; M5/C9 suspended.
- DONE: `sh tools/check-all` -> `CHECK-ALL OK` with the M3a docs/evidence update staged.

## Exact next command
`python3 tools/bisect temperate 1`

## Last check output
```
BISECT OK save=temperate days=1 tick=1354
V2 SAVE OK save=temperate days=1 chunks=62 state=ok
PORT_MAP files=482 STATE-VERIFIED=15 (3.1%) FUNCTION-VERIFIED=6 PORTED=53 SKELETON=408 STATE-VERIFIED=15
COVERAGE passing_runs=23 failed_runs=0 functions=904 executed=344
```
