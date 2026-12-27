# Current task

## Active sub-step
- ID: C8.RV.13 PARTIAL (road curve within corner tile golden t=0..140); next debug tile-boundary random trackdir selection divergence on corner->Y tile entry, then road wormhole/station/depot entry, collision/overtaking, orders/YAPF.
- Goal: continue C8-C14 and phases D-G; C7 remaining gaps are YAPF (needs C11 orders/stations), station/order/loading (C11), `reverse_at_signals=true`, multi-track signals.

## Blood files touched
- `engine/road.blood`: road depot/build/sale/service/refit, track status, road tick/controller/depot exit/straight movement/dead-end reversing/curve movement, cache/acceleration, unit tests.
- `engine/road_veh_data.blood` + `tools/extract-roadveh-movement.py`: generated `_road_drive_data` lookup (NE=0/SE=1/SW=2/NW=3).
- `engine/engines.blood`: EngineState.roadtype.
- `engine/vehicle.blood`: road state/frame/type/compatible/overtake fields.
- `engine/train.blood`: road branches for build/start-stop/sell/service/refit; vehicle_ticks calls road tick.
- `tools/c7-verify/main.blood`: C8.RV.1-13 oracle cases.
- `oracle/scripts/make_c8_rv_*_golden.sh` and goldens.

## DONE and verified
- C7 PBS/collision commits through `e58795a` (39 C7 cases).
- C8.RV.1-9 through `9320eaa`; C8.RV.11 `e4cc2a9`; C8.RV.12 `2a5c3bc`.
- C8.RV.13 partial: `C8 RV CURVE OK record=8 ticks=140 map=ok money_ok`; `blood test` -> passed=62 failed=0; 95-file golden deterministic.

## IN PROGRESS
- C8.RV.13 follow-up: entering next Y tile after corner at t>140 picks different trackdir/frame timing than oracle while RNG state matches; investigate `RoadFindPathToDest`/drive-data selection. Then road wormhole/station/depot entry, collision/overtaking, orders/YAPF.
- Remaining C7: YAPF pathfinding/junction choices (C11 dependency), station/order/loading (C11), `reverse_at_signals=true`, multi-track signal semantics, station-tile crash wagon deletion.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && blood build c7_verify.main -o /tmp/c7_verify && /tmp/c7_verify /workspace/openttd-blood && blood test`

## Last test output
- `/tmp/c7_verify /workspace/openttd-blood`: exit=0; last line `C8 RV CURVE OK record=8 ticks=140 map=ok money_ok`
- `blood test`: `passed=62 failed=0`
