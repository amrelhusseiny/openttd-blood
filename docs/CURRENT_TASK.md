# Current task

## Active milestone
- **M4** (TARGET v3 section 13): Vehicles/transport (train, roadveh, ship, aircraft, YAPF, orders, stations, cargo, linkgraph) using the V2 loop on vehicle saves: 30 days then 1 year identical on all 11 saves; recorded sessions replay identically. Unfreeze C9 here; C10 starts here. Replace invented structures (OrderList, cargo lists, GoodsEntry, RoadStop).
- M3a/M3b/M3c/M3d DONE: all non-vehicle saves 30-day V2 parity; C3-C6 PASS; ADR 0003 V2 audit accepted; T1-T4 tooling complete; golden cache manifest in place.

## Current divergence
- Not yet measured for vehicle saves; next run V2 / bisect on vehicle corpus saves (`rail`, `road`, `ship`, `aircraft`).

## C++ files/functions in scope
- M4 vehicle transport files: `src/train_cmd.cpp`, `src/roadveh_cmd.cpp`, `src/ship_cmd.cpp`, `src/aircraft_cmd.cpp`, `src/vehicle.cpp`, `src/order_cmd.cpp`, `src/station_cmd.cpp`, cargo/linkgraph, YAPF; replace invented `OrderList`, cargo lists, `GoodsEntry`, `RoadStop`.

## Blood files touched recently
- Vehicle frozen paths now unfrozen at M4: `engine/ship.blood`, `engine/train.blood`, `engine/road.blood`, `engine/station.blood`, `engine/aircraft*.blood`, `tools/c7-verify/*`, `oracle/scripts/make_c7_*`..`make_c11_*`.

## DONE / IN PROGRESS
- DONE: M3d milestone done; T1 V2 audit, T2 coverage (`STATE-VERIFIED=8/482`), T3 bisect, T4 golden storage, T5 C5+C6 PASS.
- IN PROGRESS: M4 vehicle saves V2 30-day/1-year parity and recorded session replay.

## Exact next command
`python3 tools/game-run/verify_save.py` (non-vehicle baseline); then run vehicle saves V2/bisect and inspect `docs/NEXT.md`.
