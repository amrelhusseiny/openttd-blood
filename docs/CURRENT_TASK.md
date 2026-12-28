# Current task

## Active milestone
- **M3b** (TARGET v3 §13): all non-vehicle corpus saves 1 in-game day identical (V2 full-state dump).

## Current divergence
- None: all 7 non-vehicle saves pass `V2 SAVE OK save=<save> days=1 chunks=62 state=ok`
  (`temperate`, `arctic`, `flat`, `steep`, `town_industry`, `toyland`, `tropic`);
  `python3 tools/bisect <save> 1` -> `BISECT OK ... tick=1354` for each save.

## C++ files/functions in scope
- No M3b divergence fix required. The 1-day runs exercise `src/saveload/saveload.cpp`,
  `src/animated_tile.cpp`, `src/clear_cmd.cpp`, `src/newgrf.cpp`, `src/core/utf8.cpp`,
  map/economy/company/town/industry paths; all serialized chunks are written from Blood runtime state.

## Blood files
- `tools/game-run/main.blood`, `saveload/writer_sl.blood`, and the runtime state files exercised by
  the 1-day non-vehicle V2 runs.

## DONE / IN PROGRESS
- DONE: M3a `temperate` 1 day identical V2.
- DONE: M3b all 7 non-vehicle corpus saves 1 day identical V2 (7/7 runs, 62/62 chunks each).
- DONE: M3b 1-day V2 audit (`python3 tools/v2-audit.py`) -> `V2 AUDIT OK saves=7 changed_chunks=15 perturb_failures=15/15`.
- DONE: coverage refreshed for 7 passing 1-day runs (`STATE-VERIFIED=10 (2.1%)`, executed 163 functions).
- FROZEN: M5/C9 work remains in local commit `937b809` (no push); M5/C9 suspended.

## Exact next command
`sh tools/check-all`

## Last check output
```
V2 SAVE OK save=temperate days=1 chunks=62 state=ok
V2 SAVE OK save=tropic days=1 chunks=62 state=ok
V2 AUDIT OK saves=7 changed_chunks=15 perturb_failures=15/15
PORT_MAP files=482 STATE-VERIFIED=10 (2.1%) FUNCTION-VERIFIED=6 PORTED=58 SKELETON=408 STATE-VERIFIED=10
COVERAGE passing_runs=7 failed_runs=0 functions=904 executed=163
```
