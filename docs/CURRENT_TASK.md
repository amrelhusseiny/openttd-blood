# Current task

## Active sub-step
- ID: C8.RV.1 DONE (road depot construction); next C8.RV.2 `CmdBuildRoadVehicle` base road engine build + road vehicle dump/golden.
- Goal: continue through TARGET phases; C7 remaining gaps are YAPF (needs C11 orders/stations), station/order/loading (C11), `reverse_at_signals=true`, multi-track signals.

## Blood files touched
- `engine/road.blood`: road depot accessors/MakeRoadDepot/ValParamRoadType/CmdBuildRoadDepot/RemoveRoadDepot/ClearTile_Road depot branch.
- `engine/command.blood`: CommandArgs.BuildRoadDepot, cmd 27 dispatch.
- `tools/c7-verify/main.blood`: cmd 27 decode + `c8_rv_build` case.
- `oracle/scripts/make_c8_rv_build_golden.sh`, `oracle/golden/c8_rv_build*`.

## DONE and verified
- C7 PBS/collision commits through `e58795a` (39 C7 cases).
- C8.RV.1: `C8 RV BUILD OK record=7 map=ok money_ok`; `blood test` -> passed=60 failed=0; 8-file golden deterministic.

## IN PROGRESS
- C8.RV.2: road vehicle engine build (`CmdBuildVehicle` road branch, `CmdBuildRoadVehicle` from `src/roadveh_cmd.cpp`), needs road engine fields/cache and Vehicle road-specific state; then road vehicle start/movement.
- Remaining C7: YAPF pathfinding/junction choices (C11 dependency), station/order/loading (C11), `reverse_at_signals=true`, multi-track signal semantics, station-tile crash wagon deletion.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && blood build c7_verify.main -o /tmp/c7_verify && /tmp/c7_verify /workspace/openttd-blood`

## Last test output
- `/tmp/c7_verify /workspace/openttd-blood`: exit=0; last line `C8 RV BUILD OK record=7 map=ok money_ok`
- `blood test`: `passed=60 failed=0 executed=31 cached=29`
