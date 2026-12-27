# Current task

## Active sub-step
- ID: C8.RV.6 DONE (road refit); next C8.RV.7 road vehicle tick/depot exit movement (`RoadVehicle::Tick`, `RoadVehController`, `RoadVehLeaveDepot`, `IndividualRoadVehicleController`, road tile track status/drive data).
- Goal: continue C8-C14 and phases D-G; C7 remaining gaps are YAPF (needs C11 orders/stations), station/order/loading (C11), `reverse_at_signals=true`, multi-track signals.

## Blood files touched
- `engine/road.blood`: road depot accessors/MakeRoadDepot/ValParamRoadType/CmdBuildRoadDepot/RemoveRoadDepot/ClearTile_Road depot branch/CmdBuildRoadVehicle/CmdBuildVehicle road branch.
- `engine/engines.blood`: EngineState.roadtype.
- `engine/vehicle.blood`: Vehicle.road_state.
- `engine/train.blood`: CmdBuildVehicle road dispatch; CmdStartStopVehicle road branch; CmdSellVehicle non-train branch; vehicle_is_stopped_in_depot road branch; CmdChangeServiceInterval road branch; CmdRefitVehicle road branch.
- `engine/command.blood`: command 27 dispatch.
- `tools/c7-verify/main.blood`: cmd 27 decode + `c8_rv_build`, `c8_rv_build_vehicle`, `c8_rv_start_stop`, `c8_rv_sell`, `c8_rv_service`, `c8_rv_refit`.
- `oracle/scripts/make_c8_rv_*_golden.sh` and goldens.

## DONE and verified
- C7 PBS/collision commits through `e58795a` (39 C7 cases).
- Commits `8cc8cc8`, `74e6ece`, `9731bbf`, `dd68e09`, `c991c91`: C8.RV.1-5 goldens.
- C8.RV.6: `C8 RV REFIT OK record=4 map=ok money_ok`; `blood test` -> passed=60 failed=0; 9-file golden deterministic.

## IN PROGRESS
- C8.RV.7: road vehicle tick/depot exit movement, road vehicle state fields (roadtype/compatible_roadtypes/state/frame), road map track status and drive data; then road orders/YAPF.
- Remaining C7: YAPF pathfinding/junction choices (C11 dependency), station/order/loading (C11), `reverse_at_signals=true`, multi-track signal semantics, station-tile crash wagon deletion.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && blood build c7_verify.main -o /tmp/c7_verify && /tmp/c7_verify /workspace/openttd-blood`

## Last test output
- `/tmp/c7_verify /workspace/openttd-blood`: exit=0; last line `C8 RV REFIT OK record=4 map=ok money_ok`
- `blood test`: `passed=60 failed=0 executed=31 cached=29`
