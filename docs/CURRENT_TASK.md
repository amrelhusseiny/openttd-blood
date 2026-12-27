# Current task

## Active sub-step
- ID: C8.RV.24 DONE (road tunnel following/blocking t=0..600); next C8.RV.25 road station/road-stop entry (C11 dependency) or C11 station/order foundation.
- Goal: continue C8-C14 and phases D-G; C7 remaining gaps are YAPF (needs C11 orders/stations), station/order/loading (C11), `reverse_at_signals=true`, multi-track signals.

## Blood files touched
- `engine/road.blood`: road depot/build/sale/service/refit, track status, road tick/controller/depot exit/straight/curve/reverse/return/depot entry/tunnel wormhole/bridge wormhole, z/inclination updates, cache/acceleration, Manhattan closest-town fix, CmdTurnRoadVeh, road crossing crash/deletion, vehicle following/overtaking/blocking, unit tests.
- `engine/road_veh_data.blood` + `tools/extract-roadveh-movement.py`: generated `_road_drive_data` lookup.
- `engine/engines.blood`: EngineState.roadtype.
- `engine/vehicle.blood`: road state/frame/type/compatible/overtake fields, road_crashed_ctr, blocked_ctr.
- `engine/train.blood`: road branches for build/start-stop/sell/service/refit; vehicle_ticks calls road tick; road depot_unstop reset.
- `engine/command.blood`: command 27/70 dispatch.
- `tools/c7-verify/main.blood`: C8.RV.1-24 oracle cases (non-train detail filters effect type 4).
- `oracle/patches/0001-oracle-debug.patch`: force-train-proceed + turn-road-vehicle-post (synced vendor/oracle sources).
- `oracle/scripts/make_c8_rv_*_golden.sh` and goldens.

## DONE and verified
- C7 PBS/collision commits through `e58795a` (39 C7 cases).
- C8.RV.1-9 through `9320eaa`; C8.RV.11 `e4cc2a9`; C8.RV.12 `2a5c3bc`; C8.RV.13 `46f4ff9`; C8.RV.14 `68c44b8`; C8.RV.15 `0d52963`; C8.RV.16 `56f0633`; C8.RV.17 `bb1738c`; C8.RV.18 `aecac05`; C8.RV.19 `2465fa2`; C8.RV.20 `1fc5e75`; C8.RV.21 `68428b7`; C8.RV.22 `94694aa`; C8.RV.23 `1906d5b`.
- C8.RV.24: `C8 RV TUNNEL FOLLOW OK record=11 ticks=600 map=ok money_ok`; `blood test` -> passed=63 failed=0; 74-file tunnel-follow golden deterministic.

## IN PROGRESS
- C8.RV.25: road station/road-stop entry (C11 dependency) or C11 station/order foundation, then road orders/YAPF.
- Remaining C7: YAPF pathfinding/junction choices (C11 dependency), station/order/loading (C11), `reverse_at_signals=true`, multi-track signal semantics, station-tile crash wagon deletion.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && blood build c7_verify.main -o /tmp/c7_verify && /tmp/c7_verify /workspace/openttd-blood && blood test`

## Last test output
- `/tmp/c7_verify /workspace/openttd-blood`: exit=0; last line `C8 RV TUNNEL FOLLOW OK record=11 ticks=600 map=ok money_ok`
- `blood test`: `passed=63 failed=0`
