# Current task

## Active milestone
- **M5** (TARGET v3.1 §7/§13): Visuals D1–D3 and full UI/audio E1–E4 pixel/event parity.

## Current divergence
- M4 complete under 1-day/1-year scope: all 11 corpus saves pass
  `V2 SAVE OK save=<save> days=1 chunks=62 state=ok` and
  `V2 SAVE OK save=<save> days=365 chunks=62 state=ok`; vehicle 1-day bisects
  rail/road/ship/aircraft `BISECT OK tick=1354`; recorded sessions replay identical.
- M5 D1/D3: 102/102 viewport comparisons pass (zoom 0-5 flat scenes + 11
  arctic/tropic/toyland climate views). Next gap: remaining tile draw types
  (rail, stations, industries, sloped/detail roads, locks) and D2/E1-E4.

## C++ files/functions in scope
- M5: `src/viewport.cpp`, `src/landscape.cpp`, vehicle/effect draw paths,
  `src/*_gui.cpp` windows/toolbars, audio triggers/music playback.

## Blood files
- D1/D3: `tools/d1-verify/main.blood`, `tools/d1-verify/town_land.blood`,
  `tools/d1-verify/tree_land.blood`, `tools/d1-verify/gen_tree_land.py`,
  `tools/d1-verify/verify.py`. Existing frozen WIP source baseline is commit `937b809`.
- M4 verification updated: `tools/game-run/verify_save.py` now runs all 11 saves
  at 1 day and 365 days; `tools/progress` supports `V2_RESULTS_PATH` isolation.

## DONE / IN PROGRESS
- DONE M4: all 11 saves 1-day/1-year V2 parity (`passing_runs=22 failed_runs=0`),
  `RECORD REPLAY OK session=session_flat/rail`, `docs/AUDIT.md` clean (ADR 0007),
  `STATE-VERIFIED=15 (3.1%)`, `sh tools/check-all` -> `CHECK-ALL OK`.
- IN PROGRESS M5: D1–D3 viewport pixel parity (climate overlays + full tree table
  done, 102/102 views pass), then remaining tile types, D2 and E1–E4.

## Exact next command
`python3 tools/d1-verify/verify.py`

## Last check output
```
V2 SAVE OK save=rail days=1 chunks=62 state=ok
V2 SAVE OK save=aircraft days=365 chunks=62 state=ok
RECORD REPLAY OK session=session_flat commands=7 map=ok state=ok
PORT_MAP files=482 STATE-VERIFIED=15 (3.1%) FUNCTION-VERIFIED=6 PORTED=53 SKELETON=408 STATE-VERIFIED=15
COVERAGE passing_runs=22 failed_runs=0 functions=904 executed=344
```
