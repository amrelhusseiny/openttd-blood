# Current task

## Active milestone
- **M4** (TARGET v3 section 13): Vehicles/transport using the V2 loop on vehicle saves (30 days then 1 year all 11 saves; recorded sessions replay identically); unfreeze C9, start C10; replace invented structures.
- M3d DONE: C3-C6 PASS, T1-T4 done, golden manifest in place.

## Current divergence
- `road` (and `ship` before company-load fix): state now matches through 1 day; next divergence `python3 tools/bisect road 1` -> tick 1354 chunk VEHS object 2 field <record> oracle=present blood=missing (VEHS writer only serializes effect vehicles; needs runtime road/ship/train/aircraft records).
- `rail`: `GAME-RUN FAIL tileloop tick=1310 tile=9179` (rail tile loop not ported); `aircraft` had MAP7 divergence before company-load fix, re-measure next.

## C++ files/functions in scope
- M4 vehicle save writer: `saveload/writer_sl.blood::write_vehs_effect_chunk` must serialize all active vehicle types from runtime `Vehicle` state (road/ship/train/aircraft + effect), replacing invented structures per TARGET M4.
- Then rail tile loop (`src/rail_cmd.cpp::TileLoop_Rail`) and vehicle simulation divergences (train/road/ship/aircraft, YAPF, orders, stations, cargo, linkgraph).

## Blood files touched recently
- `tools/game-run/main.blood` (load existing PLYR companies instead of generating/startup RNG), `saveload/company_sl.blood` (accessors), `engine/command.blood` (`add_loaded_company`), `engine/road.blood` (`tile_loop_road` roadside subset + road works), `engine/town_growth.blood` (pub `get_town_radius_group`), `engine/tileloop.blood` (dispatch TILE_ROAD).

## DONE / IN PROGRESS
- DONE: M4 first increment: road/ship RNG divergence fixed by loading saved companies; road roadside tile-loop divergence fixed (road 1-day state/chunks match until VEHS writer); `sh tools/check-all` green.
- IN PROGRESS: M4 vehicle save writer (VEHS all vehicle types).

## Exact next command
`python3 tools/bisect road 1`
