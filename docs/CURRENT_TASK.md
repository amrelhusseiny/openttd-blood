# Current task

## Active milestone
- **M3a** (TARGET v3 section 13): `temperate_default` 1 day identical via the V2 full-state savegame diff loop.
- Only active goal: run the V2 loop on `oracle/saves/temperate.sav` for 1 day (`run-days 1`), bisect first divergence to tick/chunk/object/field, fix the responsible Blood function(s), add fndiff coverage, re-run `tools/check-all`, commit locally.

## Current divergence
- Runtime state/map checksum on temperate for 1 day already matches oracle (`GAME-RUN OK` at tick 1354).
- Full canonical savegame chunk diff after 1 day is the remaining M3a gap: oracle 1-day save changes GLOG, MAPT/MAPO/MAP2/M3LO/MAP5/MAPE/MAP7, DATE, VEHS, INDY, ECMY, CITY, PLYR, ANIT; Blood runtime does not yet write all changed chunks for canonical `savedump` comparison.

## C++ files/functions in scope
- `src/command.cpp`, `src/misc_cmd.cpp`, `src/town_cmd.cpp` (TileLoop_Town/TownGenerateCargo), `src/industry_cmd.cpp` (TileLoop_Industry/AnimateTile_Industry), `src/economy.cpp` / `src/company_cmd.cpp` (PLYR/ECMY state), `src/saveload/*_sl.cpp` chunk serializers.

## Blood files touched recently
- `tools/game-run/main.blood`: runtime tick harness loading non-vehicle saves and running tick loop.
- `engine/tileloop.blood`, `engine/industry_tile.blood`, `saveload/animated_sl.blood`, `engine/command.blood`: animated tiles, Bitcount house cargo RNG, startup company RNG.
- `tools/bisect` (V2 first-divergence bisector), `tools/golden-guard`, `tools/check-all`.

## DONE / IN PROGRESS
- DONE: C9 dock/lock commits, v2 PORT_MAP/progress/LOC baseline, M2 all-chunk reader/savedump (744/744 chunks), temperate 30-day runtime state/map match, C3/C4 status updates (legacy checkpoints; STATE-VERIFIED remains 0/482), golden guard added.
- IN PROGRESS: M3a full V2 chunk diff on temperate 1 day; build/run tools/bisect; write runtime savegame chunks for canonical diff.

## Exact next command
`tools/bisect /workspace/openttd-blood temperate 73`
