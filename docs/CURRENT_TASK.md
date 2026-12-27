# Current task

## Active sub-step
- ID: C8.RV.2 DONE (road vehicle construction); next C8.RV.3 road vehicle start/stop + depot exit movement.
- Goal: continue C8-C14 and phases D-G; C7 remaining gaps are YAPF (needs C11 orders/stations), station/order/loading (C11), `reverse_at_signals=true`, multi-track signals.

## Blood files touched
- `engine/road.blood`: road depot accessors/MakeRoadDepot/ValParamRoadType/CmdBuildRoadDepot/RemoveRoadDepot/ClearTile_Road depot branch/CmdBuildRoadVehicle/CmdBuildVehicle road branch.
- `engine/engines.blood`: EngineState.roadtype loaded from road engine table.
- `engine/train.blood`: CmdBuildVehicle dispatches road depot tiles to road builder.
- `engine/command.blood`: command 27 dispatch.
- `tools/c7-verify/main.blood`: cmd 27 decode, `c8_rv_build` and `c8_rv_build_vehicle` cases.
- `oracle/scripts/make_c8_rv_build_golden.sh`, `oracle/scripts/make_c8_rv_build_vehicle_golden.sh`, goldens.

## DONE and verified
- C7 PBS/collision commits through `e58795a` (39 C7 cases).
- Commit `8cc8cc8`: road depot build/rotate/clear golden (`C8 RV BUILD OK`).
- C8.RV.2: `C8 RV BUILD VEHICLE OK record=3 map=ok money_ok`; `blood test` -> passed=60 failed=0; 9-file golden deterministic.

## IN PROGRESS
- C8.RV.3: road vehicle start/stop command (CmdStartStopVehicle road branch), road vehicle depot exit (`CheckRoadVehStayInDepot`/road movement state fields), road map movement/track status; then road orders/YAPF/refit/sell.
- Remaining C7: YAPF pathfinding/junction choices (C11 dependency), station/order/loading (C11), `reverse_at_signals=true`, multi-track signal semantics, station-tile crash wagon deletion.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && blood build c7_verify.main -o /tmp/c7_verify && /tmp/c7_verify /workspace/openttd-blood`

## Last test output
- `/tmp/c7_verify /workspace/openttd-blood`: exit=0; last line `C8 RV BUILD VEHICLE OK record=3 map=ok money_ok`
- `blood test`: `passed=60 failed=0 executed=31 cached=29`
