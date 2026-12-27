# Current task

## Active sub-step
- ID: C7.PBS.7 (next: collision crash reservation cleanup `ReserveTrackUnderConsist`/`Train::Crash` or C7 multi-track signal interaction; YAPF blocked on order destinations/C11)
- Goal: continue closing C7 gaps with deterministic oracle goldens; then move on to C8+ or C11 orders/stations to unblock YAPF.

## C++ functions involved
- `src/train_cmd.cpp`: `TrainController`, `TrainLocoHandler`, `CheckNextTrainTile`, `ChooseTrainTrack`, `TryPathReserve`, `ExtendTrainReservation`, `FreeTrainTrackReservation`, `ClearPathReservation`, `ReverseTrainDirection`, `ReserveTrackUnderConsist`, `Train::Crash`, `CheckTrainCollision`, `TrainsCrashed`, `TrainCrashed`, `HandleCrashedTrain`
- `src/rail_cmd.cpp`: `CmdConvertRail`, `CmdBuildTrainDepot`, `RemoveTrainDepot`, `CmdBuildSingleRail`, `CmdRemoveSingleSignal`, `CmdRemoveSingleRail`
- `src/vehicle.cpp`: `EnsureNoVehicleOnGround`, `EnsureNoTrainOnTrackBits`, `TunnelBridgeIsFree`, `Vehicle::Crash`
- `src/ground_vehicle.cpp`: `GroundVehicle::GetAcceleration`, `GroundVehicle::Crash`
- `src/pbs.cpp`, `src/pathfinder/follow_track.hpp`, `src/signal.cpp` (ported; see `docs/port-notes/pbs.md`)

## Blood files touched
- `engine/rail.blood`, `engine/train.blood`, `engine/water.blood`, `engine/command.blood`
- `tools/c7-verify/main.blood` (`c7_train_move_pbs`, `c7_pbs_oneway`, `c7_pbs_remove`, `c7_pbs_depot`, `c7_pbs_convert` branches)
- `oracle/scripts/make_c7_pbs_{oneway,remove,depot,convert}_golden.sh`, `oracle/golden/c7_pbs_*`

## DONE and verified
- Commit `e31dea7`: straight-line PBS movement golden.
- Commit `8422ea7`: PBS removal cleanup golden.
- Commit `5281fdb`: PBS depot edit golden.
- Commit `494a1df`: PBS convert-rail reroute golden (+ GetAcceleration braking clamp fix).
- C7.PBS.6 one-way PBS: `C7 PBS ONEWAY OK record=7 ticks=300 map=ok money_ok`; all 35 C7 cases pass; 60-file golden deterministic; `blood test` -> passed=60 failed=0.

## IN PROGRESS
- Remaining C7 gaps: collision crash reservation cleanup (`ReserveTrackUnderConsist`, `Train::Crash`, collision smoke/RNG), YAPF pathfinding/junction choices (needs order destinations from C11), station/order/loading (C11), `reverse_at_signals=true`, full signal semantics/multi-track goldens.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && blood build c7_verify.main -o /tmp/c7_verify && /tmp/c7_verify /workspace/openttd-blood`

## Last test output
- `/tmp/c7_verify /workspace/openttd-blood`: exit=0; last line `C7 PBS ONEWAY OK record=7 ticks=300 map=ok money_ok`
- `blood test`: `passed=60 failed=0 executed=31 cached=29`

## Open questions / documented gaps
- YAPF pathfinding not ported; `ChooseTrainTrack` explicit failures remain. Real destination pathfinding needs orders/stations (C11).
- Station/order/loading subsystem (C11) not ported.
- Collision crash reservation cleanup, post-crash re-reservation and HandleCrashedTrain smoke effects not ported (no collision golden yet).
