# Current task

## Active sub-step
- ID: C7.PBS.6 (remaining C7 PBS cleanup: collision crash reservation cleanup `ReserveTrackUnderConsist`/`Train::Crash`, or next C7 gap: multi-track/crossing signal update golden)
- Goal: continue closing C7 PBS/signal gaps with deterministic oracle goldens; then move to YAPF/C8+.

## C++ functions involved
- `src/rail_cmd.cpp`: `CmdConvertRail`, `CmdBuildTrainDepot`, `RemoveTrainDepot`, `CmdBuildSingleRail`, `CmdRemoveSingleSignal`, `CmdRemoveSingleRail`, `GetTileTrackStatus_Rail`
- `src/vehicle.cpp`: `EnsureNoVehicleOnGround`, `EnsureNoTrainOnTrackBits`, `TunnelBridgeIsFree`
- `src/train_cmd.cpp`: `TrainController`, `TrainLocoHandler`, `CheckNextTrainTile`, `ChooseTrainTrack`, `TryPathReserve`, `ExtendTrainReservation`, `FreeTrainTrackReservation`, `ClearPathReservation`, `ReverseTrainDirection`, `ReserveTrackUnderConsist`, `Train::Crash`
- `src/ground_vehicle.cpp`: `GroundVehicle::GetAcceleration`
- `src/pbs.cpp`, `src/pathfinder/follow_track.hpp`, `src/signal.cpp` (ported; see `docs/port-notes/pbs.md`)

## Blood files touched
- `engine/rail.blood`, `engine/train.blood`, `engine/water.blood`, `engine/command.blood`
- `tools/c7-verify/main.blood` (`c7_train_move_pbs`, `c7_pbs_remove`, `c7_pbs_depot`, `c7_pbs_convert` branches)
- `oracle/scripts/make_c7_pbs_{remove,depot,convert}_golden.sh`, `oracle/golden/c7_pbs_*`

## DONE and verified
- Commit `e31dea7`: straight-line PBS movement golden.
- Commit `8422ea7`: PBS removal cleanup golden.
- Commit `5281fdb`: PBS depot edit golden.
- C7.PBS.5 convert-rail reroute: `C7 PBS CONVERT OK record=8 ticks=300 map=ok money_ok`; all 34 C7 cases pass; 60-file golden deterministic; `blood test` -> passed=60 failed=0.

## IN PROGRESS
- Remaining C7 gaps: collision crash reservation cleanup (`ReserveTrackUnderConsist`, `Train::Crash`; collision subsystem not ported), YAPF pathfinding/junction choices, station/order/loading (C11), `reverse_at_signals=true`, full signal semantics/multi-track goldens.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && blood build c7_verify.main -o /tmp/c7_verify && /tmp/c7_verify /workspace/openttd-blood`

## Last test output
- `/tmp/c7_verify /workspace/openttd-blood`: exit=0; last line `C7 PBS CONVERT OK record=8 ticks=300 map=ok money_ok`
- `blood test`: `passed=60 failed=0 executed=31 cached=29`

## Open questions / documented gaps
- YAPF pathfinding not ported; explicit failures in `choose_train_track`.
- Station/order/loading subsystem (C11) not ported.
- Collision crash reservation cleanup and post-crash re-reservation not ported.
