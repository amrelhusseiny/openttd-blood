# Current task

## Active sub-step
- ID: C8.RV.15 PARTIAL (road tunnel construction/approach t=0..100); next debug road tunnel ramp entry at t=150 (vehicle should enter wormhole on tile 4134 at frame 8, currently turns around), then complete tunnel exit golden, road station/road-stop entry, collision/overtaking, orders/YAPF.
- Goal: continue C8-C14 and phases D-G; C7 remaining gaps are YAPF (needs C11 orders/stations), station/order/loading (C11), `reverse_at_signals=true`, multi-track signals.

## Blood files touched
- `engine/road.blood`: road depot/build/sale/service/refit, track status (incl. tunnelbridge), road tick/controller/depot exit/straight/curve/reverse/return/depot entry/tunnel entry subset, cache/acceleration, Manhattan closest-town fix, unit tests.
- `engine/road_veh_data.blood` + `tools/extract-roadveh-movement.py`: generated `_road_drive_data` lookup.
- `engine/engines.blood`: EngineState.roadtype.
- `engine/vehicle.blood`: road state/frame/type/compatible/overtake fields.
- `engine/train.blood`: road branches for build/start-stop/sell/service/refit; vehicle_ticks calls road tick; road depot_unstop reset.
- `tools/c7-verify/main.blood`: C8.RV.1-15 oracle cases.
- `oracle/scripts/make_c8_rv_*_golden.sh` and goldens.

## DONE and verified
- C7 PBS/collision commits through `e58795a` (39 C7 cases).
- C8.RV.1-9 through `9320eaa`; C8.RV.11 `e4cc2a9`; C8.RV.12 `2a5c3bc`; C8.RV.13 `46f4ff9`; C8.RV.14 `68c44b8`.
- C8.RV.15 partial: `C8 RV TUNNEL OK record=9 ticks=100 map=ok money_ok`; `blood test` -> passed=62 failed=0; 23-file golden deterministic.

## IN PROGRESS
- Debug tunnel ramp entry at t=150 (tile 4134 `VehicleEnterTile_TunnelBridge` wormhole entry); complete road tunnel exit golden, road station/road-stop entry, collision/overtaking, orders/YAPF.
- Remaining C7: YAPF pathfinding/junction choices (C11 dependency), station/order/loading (C11), `reverse_at_signals=true`, multi-track signal semantics, station-tile crash wagon deletion.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && blood build c7_verify.main -o /tmp/c7_verify && /tmp/c7_verify /workspace/openttd-blood && blood test`

## Last test output
- `/tmp/c7_verify /workspace/openttd-blood`: exit=0; last line `C8 RV TUNNEL OK record=9 ticks=100 map=ok money_ok`
- `blood test`: `passed=62 failed=0`
