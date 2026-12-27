# Current task

## Active milestone
- **M3c** (TARGET v3 section 13): all non-vehicle corpus saves 30 days identical via V2 full-state savegame diff.
- M3a/M3b DONE: temperate 1-day and 30-day full canonical savegame chunk diffs identical (62/62 chunks, state identical).
- Only active goal: close M3c on arctic, flat, steep, town_industry, toyland, tropic (steep/town_industry already 30d identical; arctic/toyland/tropic map chunks diverge; flat PLYR diverges).

## Current divergence
- M3c current divergences after 30 days: arctic/toyland/tropic map chunks (MAPT/MAPO/MAP2/M3LO/MAP5/...) differ due landscape-specific tile loops/snow/desert/toyland; flat PLYR differs (company startup/state). Steep and town_industry already match all 62 chunks.

## C++ files/functions in scope
- `src/clear_cmd.cpp` TileLoop_Clear/desert/alps, `src/tree_cmd.cpp` TileLoop_Trees, `src/water_cmd.cpp` TileLoop_Water, `src/industry_cmd.cpp` TileLoop_Industry for arctic/tropic/toyland; `src/company_cmd.cpp` startup/PLYR state for flat.

## Blood files touched recently
- `tools/game-run/main.blood`: runtime tick harness loading non-vehicle saves and running tick loop.
- `engine/tileloop.blood`, `engine/industry_tile.blood`, `saveload/animated_sl.blood`, `engine/command.blood`: animated tiles, Bitcount house cargo RNG, startup company RNG.
- `tools/game-run/main.blood` (runtime harness + OTTN savegame writer for all changed chunks), `saveload/writer_sl.blood`, `saveload/economy_sl.blood`, `saveload/animated_sl.blood`, `tools/bisect`, `tools/game-run/verify_save.py`, `tools/golden-guard`, `tools/check-all`.

## DONE / IN PROGRESS
- DONE: C9 dock/lock commits, v2 PORT_MAP/progress/LOC baseline, M2 all-chunk reader/savedump (744/744 chunks), golden guard, M3a temperate 1d full V2 chunk diff (`V2 SAVE OK save=temperate days=1 chunks=62 state=ok`), M3b temperate 30d full V2 chunk diff (`V2 SAVE OK save=temperate days=30 chunks=62 state=ok`).
- IN PROGRESS: M3c remaining non-vehicle saves: arctic/toyland/tropic map chunk divergence and flat PLYR divergence.

## Exact next command
`python3 tools/game-run/verify_save.py`
