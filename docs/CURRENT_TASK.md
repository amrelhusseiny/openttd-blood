# Current task

## Active sub-step
- ID: C11.RS.5 DONE (station ratings/decay golden); next C11.RS.10 industry delivery/special AcceptsAllCargo/mixed cargo labels, multi-cargo/refit, full order lists, then road YAPF and C9-C14/D-G.
- Goal: continue C8-C14 and phases D-G; C7 remaining gaps are YAPF (needs C11 orders/stations), station/order/loading (C11), `reverse_at_signals=true`, multi-track signals.

## Blood files touched
- `engine/station.blood`: station/road-stop map accessors, Station state (loading_vehicles Vec, goods_waiting Vec, goods_meta Vec<CargoMeta>, goods_acceptance mask, spread rect, rating/pickup/speed/age/max_waiting/rating_flag vectors, station timers), CargoMeta metadata, cargo waiting/packet helpers, station_spread_add, UpdateStationAcceptance base subset (house/industry acceptance/catchment), UpdateStationRating base subset, station_ticks, RoadStop state/counters and bay/entry/entrance helpers, loading-vehicle helpers, MakeStation/MakeRoadStop/MakeDriveThroughRoadStop, CmdBuildRoadStop (foundation cost), RemoveRoadStop/ClearTile_Station, CmdRemoveRoadStop/RemoveGenericRoadStop, drive-through continuation helper, CmdInsertOrder/CmdSkipToOrder/CmdDeleteOrder/CmdModifyOrder (non-stop/unload/load flags) two-order GOTO_STATION subset.
- `engine/road.blood`: road depot/build/sale/service/refit, station road-stop track status, road tick/controller, bay/drive-through stop frame/loading/leave-station/continuation, RoadStop enter/leave hooks, ProcessOrders multi-order destination cycling + last_station_visited invalidation, HandleLoading order-index increment condition, non-stop ShouldStopAtStation check, bay/drive-through loading, depot exit/straight/curve/reverse/return/depot entry/tunnel/bridge wormhole, z/inclination updates, cache/acceleration, Manhattan closest-town fix, CmdTurnRoadVeh, road crossing crash/deletion, vehicle following/overtaking/blocking, unit tests.
- `engine/road_veh_data.blood` + `tools/extract-roadveh-movement.py`: all 64 road/tram drive data entries incl. station bay arrays.
- `engine/rail.blood`: station `GetSlopePixelZ` max-z branch.
- `engine/terrain.blood`: clear_tile_proc TILE_STATION dispatch.
- `engine/economy.blood`: clear station bus/truck prices.
- `engine/command.blood`: CommandState.stations/road_stops, command 22/23/43/44/45/46 dispatch, BuildRoadStop/RemoveRoadStop/ModifyOrder/SkipToOrder/DeleteOrder/InsertOrder args.
- `engine/vehicle.blood`: road state/frame/type/compatible/overtake fields, road_crashed_ctr, blocked_ctr, load_unload_ticks, LoadingFinished/TimetableStarted/StopLoading flags, two-order fields + nonstop/order flags.
- `engine/train.blood`: road branches for build/start-stop/sell/service/refit; vehicle_ticks calls road tick; CallVehicleTicks multi-vehicle station loading pre-loop with cargo loading/unloading transfer/delivery, FullLoad check/NewCargo/Empty RNG, transfer/final-delivery payment finalization (company money + vehicle profit); road depot_unstop reset.
- `engine/economy.blood`: price recomputation; GetTransportedGoodsIncome/BigMulS/cargo_pay_transfer base cargo table subset.
- `tools/c7-verify/main.blood`: C8.RV.1-40 and C11.RS.1-3 oracle cases; roadstop/station-cargo/order-state comparators; command-43/44/45/46 decode.
- `oracle/patches/0001-oracle-debug.patch`: force-train-proceed, turn-road-vehicle-post, remove-road-stop, dump-roadstop-state, dump-station-cargo, dump-order-state, station-add-cargo event, road-order-station (optional sel_ord), modify-order, skip-to-order, delete-order.
- `oracle/scripts/make_c8_rv_*_golden.sh`, `oracle/scripts/make_c11_road_stop_*_golden.sh` and goldens.

## DONE and verified
- C7 PBS/collision commits through `e58795a` (39 C7 cases).
- C8.RV.41 `C8 RV STATION UNLOAD TRANSFER OK record=14 ticks=600 map=ok money_ok`; C8.RV.42 `C8 RV STATION NO UNLOAD OK record=14 ticks=600 map=ok money_ok`.
- C8.RV.1-25 through `3223862`; C8.RV.26-29 through `67f8f04`; C8.RV.30 `c572a6b`; C8.RV.31 `ac55924`; C8.RV.32 `5007088`; C8.RV.33 `a621ed0`; C8.RV.34 `38e95c5`; C8.RV.35 `c1c67cb`; C8.RV.36 `21e48b3`; C8.RV.37 `820ac7b`; C8.RV.38 `c265938`; C8.RV.39 `a117d60`; C8.RV.40 `C8 RV STATION ORDER FLAGS OK record=39 ticks=0 map=ok money_ok`.
- C11.RS.1 `C11 ROAD STOP BUILD OK record=7 map=ok money_ok`; C11.RS.2 `C11 ROAD STOP CLEAR OK record=8 map=ok money_ok`; C11.RS.3 `C11 ROAD STOP REMOVE OK record=8 map=ok money_ok`; `blood test` -> passed=63 failed=0.

## IN PROGRESS
- C11.RS.10: industry delivery/special AcceptsAllCargo/mixed cargo labels, multi-cargo/refit, cargo packet lists/age/next_hop, remaining full order lists, then YAPF and C9-C14.
- Remaining C7: YAPF pathfinding/junction choices (C11 dependency), station/order/loading (C11), `reverse_at_signals=true`, multi-track signal semantics, station-tile crash wagon deletion.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && blood build c7_verify.main -o /tmp/c7_verify && /tmp/c7_verify /workspace/openttd-blood && blood test`

## Last test output
- `/tmp/c7_verify /workspace/openttd-blood`: exit=0; `C11 STATION RATING OK record=14 ticks=1080 map=ok money_ok`
- `blood test`: `passed=63 failed=0`
