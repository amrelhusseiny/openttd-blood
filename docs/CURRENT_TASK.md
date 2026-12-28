# Current task

## Active milestone
- **M4** (TARGET v3.1 §7/§13): Vehicles/transport (train, roadveh, ship, aircraft, YAPF,
  orders, stations, cargo, linkgraph) on vehicle saves: 1 day, then 1 year identical on all
  11 saves; recorded sessions replay identically; replace invented structures (OrderList,
  cargo lists, GoodsEntry, RoadStop). Unfreeze C9 here; C10 starts here.

## Current divergence
- M3d complete: M3a/M3b 1-day V2 on all 7 non-vehicle saves (7/7 runs, `chunks=62 state=ok`),
  ADR 0003 audit PASS (`changed_chunks=15 perturb_failures=15/15`), C3-C6 PASS.
- M4 vehicle V2 parity not yet measured after the 1-day milestone reset.

## C++ files/functions in scope
- Vehicle/transport files: `src/train_cmd.cpp`, `src/roadveh_cmd.cpp`, `src/ship_cmd.cpp`,
  `src/aircraft_cmd.cpp`, `src/vehicle.cpp`, `src/order_cmd.cpp`, `src/station_cmd.cpp`,
  cargo/linkgraph, YAPF; replace invented `OrderList`, cargo lists, `GoodsEntry`, `RoadStop`.

## Blood files
- Frozen paths now unfrozen at M4: `engine/ship.blood`, `engine/train.blood`,
  `engine/road.blood`, `engine/station.blood`, `engine/aircraft*.blood`, `tools/c7-verify/*`,
  `oracle/scripts/make_c7_*`..`make_c11_*`.

## DONE / IN PROGRESS
- DONE: M3a `temperate` 1 day identical; M3b all 7 non-vehicle saves 1 day identical.
- DONE: §13.2 V2 audit (ADR 0003, 1-day changed chunks runtime-serialized, hash/irng exclusion
  justified with timing probe); §13.3 coverage (`STATE-VERIFIED=10/482` on 7 1-day runs);
  §13.4 bisect/NEXT; §13.5 golden manifest (`files=7856`, only manifest tracked).
- DONE: §13.6 C5 CLOSED PASS (ADR 0005), C6 CLOSED PASS (ADR 0006), M3d done; lock set M4.
- NEXT: M4 vehicle/transport 1-day then 1-year V2 parity and recorded session replay.

## Exact next command
`python3 tools/bisect rail 1`

## Last check output
```
V2 SAVE OK save=temperate days=1 chunks=62 state=ok
V2 SAVE OK save=tropic days=1 chunks=62 state=ok
PORT_MAP files=482 STATE-VERIFIED=10 (2.1%) FUNCTION-VERIFIED=6 PORTED=58 SKELETON=408 STATE-VERIFIED=10
COVERAGE passing_runs=7 failed_runs=0 functions=904 executed=163
CHECK-ALL OK
```
