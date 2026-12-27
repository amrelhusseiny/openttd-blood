# Current task

## Active sub-step
- ID: C8.RV.10 PARTIAL (road tile track status + `_road_drive_data` extracted); next add road vehicle state/frame/roadtype/compatible_roadtypes + RoadVehUpdateCache fields and port `RoadVehicle::Tick`/`RoadVehController`/`RoadVehLeaveDepot`/`IndividualRoadVehicleController` for an oracle movement golden.
- Goal: continue C8-C14 and phases D-G; C7 remaining gaps are YAPF (needs C11 orders/stations), station/order/loading (C11), `reverse_at_signals=true`, multi-track signals.

## Blood files touched
- `engine/road.blood`: road depot/build/sale/service/refit support, road type validation, road tile track status + unit test, drive data test.
- `engine/road_veh_data.blood`: generated `_road_drive_data` table lookup from `tools/extract-roadveh-movement.py`.
- `engine/engines.blood`: EngineState.roadtype.
- `engine/vehicle.blood`: Vehicle.road_state.
- `engine/train.blood`: road branches for build/start-stop/sell/service/refit.
- `engine/command.blood`: command 27 dispatch.
- `tools/c7-verify/main.blood`: C8.RV.1-9 oracle cases.
- `oracle/scripts/make_c8_rv_*_golden.sh` and goldens.

## DONE and verified
- C7 PBS/collision commits through `e58795a` (39 C7 cases).
- C8.RV.1-9 commits through `9320eaa`.
- C8.RV.10 partial: `blood test` -> `passed=62 failed=0`; `/tmp/c7_verify` all prior cases pass; generated drive data 384 entries.

## IN PROGRESS
- Road vehicle tick/depot exit movement, road vehicle state/frame/roadtype/compatible_roadtypes and realistic cache; straight-road movement oracle golden.
- Remaining C7: YAPF pathfinding/junction choices (C11 dependency), station/order/loading (C11), `reverse_at_signals=true`, multi-track signal semantics, station-tile crash wagon deletion.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && blood build c7_verify.main -o /tmp/c7_verify && /tmp/c7_verify /workspace/openttd-blood && blood test`

## Last test output
- `/tmp/c7_verify /workspace/openttd-blood`: exit=0; all prior C7/C8 oracle cases pass
- `blood test`: `ok listed=0 picked=62 executed=30 passed=62 failed=0 skipped=0 refused=0 cached=32`
