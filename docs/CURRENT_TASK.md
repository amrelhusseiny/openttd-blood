# Current task

## Active sub-step
- ID: C11.RS.3 DONE (CmdRemoveRoadStop command 23 + road restoration golden); next C11.RS.4 road vehicle station/road-stop entry (station track status, RoadStop pool/bays, VehicleEnterTile_Station).
- Goal: continue C8-C14 and phases D-G; C7 remaining gaps are YAPF (needs C11 orders/stations), station/order/loading (C11), `reverse_at_signals=true`, multi-track signals.

## Blood files touched
- `engine/station.blood`: station/road-stop map accessors, Station state, MakeStation/MakeRoadStop/MakeDriveThroughRoadStop, CmdBuildRoadStop, RemoveRoadStop/ClearTile_Station, CmdRemoveRoadStop/RemoveGenericRoadStop.
- `engine/terrain.blood`: clear_tile_proc TILE_STATION dispatch.
- `engine/economy.blood`: clear station bus/truck prices.
- `engine/command.blood`: CommandState.stations, command 22/23 dispatch, BuildRoadStop/RemoveRoadStop args.
- `engine/road.blood`: road depot/build/sale/service/refit, track status, road tick/controller/depot exit/straight/curve/reverse/return/depot entry/tunnel/bridge wormhole, z/inclination updates, cache/acceleration, Manhattan closest-town fix, CmdTurnRoadVeh, road crossing crash/deletion, vehicle following/overtaking/blocking, unit tests.
- `engine/vehicle.blood`: road state/frame/type/compatible/overtake fields, road_crashed_ctr, blocked_ctr.
- `engine/train.blood`: road branches for build/start-stop/sell/service/refit; vehicle_ticks calls road tick; road depot_unstop reset.
- `tools/c7-verify/main.blood`: C8.RV.1-25 and C11.RS.1-3 oracle cases.
- `oracle/patches/0001-oracle-debug.patch`: force-train-proceed, turn-road-vehicle-post, remove-road-stop.
- `oracle/scripts/make_c8_rv_*_golden.sh`, `oracle/scripts/make_c11_road_stop_*_golden.sh` and goldens.

## DONE and verified
- C7 PBS/collision commits through `e58795a` (39 C7 cases).
- C8.RV.1-25 through `3223862` (latest: `C8 RV BRIDGE FOLLOW OK record=14 ticks=800 map=ok money_ok`).
- C11.RS.1 `C11 ROAD STOP BUILD OK record=7 map=ok money_ok`; C11.RS.2 `C11 ROAD STOP CLEAR OK record=8 map=ok money_ok`; C11.RS.3 `C11 ROAD STOP REMOVE OK record=8 map=ok money_ok`; `blood test` -> passed=63 failed=0.

## IN PROGRESS
- C11.RS.4: road vehicle station/road-stop entry (station track status, RoadStop pool/bays/entrances, VehicleEnterTile_Station), then station loading/orders.
- Remaining C7: YAPF pathfinding/junction choices (C11 dependency), station/order/loading (C11), `reverse_at_signals=true`, multi-track signal semantics, station-tile crash wagon deletion.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && blood build c7_verify.main -o /tmp/c7_verify && /tmp/c7_verify /workspace/openttd-blood && blood test`

## Last test output
- `/tmp/c7_verify /workspace/openttd-blood`: exit=0; last line `C11 ROAD STOP REMOVE OK record=8 map=ok money_ok`
- `blood test`: `passed=63 failed=0`
