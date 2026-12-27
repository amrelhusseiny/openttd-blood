# Current task

## Active milestone
- **M3d** (TARGET v3 section 13): close C3, C4, C5, C6 as real PASS checkpoints in order.
- M3a/M3b/M3c DONE: all non-vehicle corpus saves (temperate 1d/30d, arctic, flat, steep, town_industry, toyland, tropic 30d) have full canonical savegame parity: 62/62 chunks and state identical via `tools/game-run/verify_save.py`.
- Only active goal: close C3 first (real PASS under v3; update status/docs only with green `tools/check-all`), then C4, C5, C6.

## Current divergence
- None on non-vehicle 30-day V2 savegame parity. Remaining C3-C6 scope is legacy checkpoint closure and honest STATE-VERIFIED/PORT_MAP status updates; vehicle saves stay frozen until M4.

## C++ files/functions in scope
- C3: `src/command.cpp`, `src/misc_cmd.cpp` command system checkpoint.
- C4: `src/clear_cmd.cpp`, `src/tree_cmd.cpp`, `src/water_cmd.cpp`, `src/landscape.cpp`, `src/terraform_cmd.cpp`.
- C5: `src/town_cmd.cpp`, `src/town_map.h`, `src/house.h`.
- C6: `src/industry_cmd.cpp`, `src/industry_map.h`, `src/effectvehicle.cpp`.

## Blood files touched recently
- `engine/effect.blood` (effect vehicle pool creation/tick/deletion incl. bubble/copper smoke), `engine/tileloop.blood` (house construction flags), `engine/industry_tile.blood` (effect spawning), `saveload/settings_sl.blood` (PATS landscape/snowline), `saveload/vehicle_sl.blood` (effect animation fields), `saveload/writer_sl.blood` (VEHS effect records), `engine/command.blood` (face styles), `tools/game-run/main.blood`, `tools/game-run/verify_save.py`.

## DONE / IN PROGRESS
- DONE: C9 dock/lock commits, v2 PORT_MAP/progress/LOC baseline, M2 all-chunk reader/savedump (744/744 chunks), golden guard, M3a/M3b temperate 1d/30d V2 savegame parity, M3c all non-vehicle saves 30d V2 savegame parity (`V2 SAVE OK save=... days=30 chunks=62 state=ok` for arctic, flat, steep, town_industry, toyland, tropic).
- IN PROGRESS: M3d C3 real PASS closure.

## Exact next command
`python3 tools/game-run/verify_save.py`
