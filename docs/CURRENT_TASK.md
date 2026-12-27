# Current task

## Active milestone
- **M4** (TARGET v3 section 13): Vehicles/transport using V2 loop on vehicle saves (30 days then 1 year all 11 saves; recorded sessions replay identically); unfreeze C9, start C10; replace invented structures.
- M3d DONE: C3-C6 PASS, T1-T4 done, golden manifest in place.

## Current divergence
- Road and ship 30-day V2 now PASS (`V2 SAVE OK save=road days=30 chunks=62 state=ok`, same for ship); 1-day road/ship also match.
- Next divergences: `rail` fails tileloop (`GAME-RUN FAIL tileloop tick=1310 tile=9179`, rail tile loop unported); `aircraft` first divergence tick 1283 chunk MAP7 byte[1628] (not re-measured after company-load fix); all saves at 1 year diverge at tick 3574 (first month boundary, monthly industry/town callbacks missing in game-run).

## C++ files/functions in scope
- Next: aircraft tick/airport tile loop and rail `TileLoop_Rail`; then monthly callbacks (`src/industry_cmd.cpp::_economy_industries_monthly`, `src/town_cmd.cpp` monthly) and remaining vehicle movement for 1-year runs.
- M4 also requires replacing invented structures (OrderList, cargo lists, GoodsEntry, RoadStop) and recorded session replay.

## Blood files touched recently
- `saveload/vehicle_sl.blood` (full common/type scalar load), `engine/vehicle.blood` (apply all loaded fields), `saveload/writer_sl.blood` (`write_vehs_chunk` all active vehicle records + runtime FieldPatch), `engine/train.blood` (cargo aging, economy/calendar vehicle day procs), `engine/road.blood` (`tile_loop_road`, pub closest-town), `engine/command.blood` (`add_loaded_company`, `on_tick_companies` name generation), `saveload/company_sl.blood` (face_style/name/limits), `tools/game-run/main.blood` (engines/companies load, VEHS patches, PLYR patch, monthly hooks pending).

## DONE / IN PROGRESS
- DONE: M4 increments: vehicle save writer for all active types; road/ship 30d V2 PASS (`V2 SAVE OK` road+ship added to check-all); `sh tools/check-all` green; `python3 tools/progress` -> STATE-VERIFIED 9/482, 10 passing V2 runs.
- IN PROGRESS: M4 remaining vehicle saves (rail/aircraft) and 1-year parity.

## Exact next command
`python3 tools/bisect aircraft 1`
