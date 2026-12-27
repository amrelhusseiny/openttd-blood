# Current task

## Active sub-step
- ID: C7.PBS.5 (convert-rail reservation reroute golden and any remaining C7 PBS cleanup)
- Goal: verify `CmdConvertRail` reservation reroute/affected-train handling against a deterministic oracle golden.

## C++ functions involved
- `src/rail_cmd.cpp`: `CmdConvertRail`, `CmdBuildTrainDepot`, `RemoveTrainDepot`, `CmdBuildSingleRail`, `CmdRemoveSingleSignal`, `CmdRemoveSingleRail`, `GetTileTrackStatus_Rail`
- `src/vehicle.cpp`: `EnsureNoVehicleOnGround`, `EnsureNoTrainOnTrackBits`, `TunnelBridgeIsFree`
- `src/train_cmd.cpp`: `TrainController`, `TrainLocoHandler`, `CheckNextTrainTile`, `ChooseTrainTrack`, `TryPathReserve`, `ExtendTrainReservation`, `FreeTrainTrackReservation`, `ClearPathReservation`, `ReverseTrainDirection`
- `src/pbs.cpp`, `src/pathfinder/follow_track.hpp`, `src/signal.cpp` (ported; see `docs/port-notes/pbs.md`)

## Blood files touched
- `engine/rail.blood`, `engine/train.blood`, `engine/water.blood`, `engine/command.blood`
- `tools/c7-verify/main.blood` (`c7_train_move_pbs`, `c7_pbs_remove`, `c7_pbs_depot` branches)
- `oracle/scripts/make_c7_pbs_{remove,depot}_golden.sh`, `oracle/golden/c7_pbs_{remove,depot}*`

## DONE and verified
- Commit `e31dea7`: straight-line PBS movement golden (`C7 TRAIN MOVE PBS OK`).
- Commit `8422ea7`: PBS removal cleanup golden (`C7 PBS REMOVE OK`).
- C7.PBS.4 depot edit: `C7 PBS DEPOT OK record=10 ticks=300 map=ok money_ok`; all 33 C7 cases pass; 60-file golden deterministic; `blood test` -> passed=60 failed=0.

## IN PROGRESS
- Convert-rail reservation reroute golden (rail -> monorail/maglev while reserved; need company avail railtypes setup) and verify `CmdConvertRail` subset.
- Remaining C7 gaps: YAPF pathfinding/junction choices, station/order/loading (C11), `reverse_at_signals=true`, `ReserveTrackUnderConsist`/`Train::Crash` collision cleanup, full signal semantics, multi-track goldens.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && blood build c7_verify.main -o /tmp/c7_verify && /tmp/c7_verify /workspace/openttd-blood`

## Last test output
- `/tmp/c7_verify /workspace/openttd-blood`: exit=0; last line `C7 PBS DEPOT OK record=10 ticks=300 map=ok money_ok`
- `blood test`: `passed=60 failed=0 executed=31 cached=29`

## Open questions / documented gaps
- YAPF pathfinding not ported; explicit failures in `choose_train_track`.
- Station/order/loading subsystem (C11) not ported.
- `Train::ReserveTrackUnderConsist`/`Train::Crash` and collision resumption not ported (no collision subsystem yet).
