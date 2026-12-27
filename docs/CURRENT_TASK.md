# Current task

## Active sub-step
- ID: C7.PBS.4 (depot edit signal-buffer golden; then C7.PBS.5 convert-rail reservation reroute golden)
- Goal: verify depot rotation/removal and railtype-conversion reservation cleanup against deterministic oracle goldens.

## C++ functions involved
- `src/rail_cmd.cpp`: `CmdBuildTrainDepot`, `RemoveTrainDepot`, `CmdBuildSingleRail`, `CmdRemoveSingleSignal`, `CmdRemoveSingleRail`, `CmdConvertRail`, `GetTileTrackStatus_Rail`
- `src/vehicle.cpp`: `EnsureNoVehicleOnGround`, `EnsureNoTrainOnTrackBits`, `TunnelBridgeIsFree`
- `src/train_cmd.cpp`: `TrainController`, `TrainLocoHandler`, `CheckNextTrainTile`, `ChooseTrainTrack`, `TryPathReserve`, `ExtendTrainReservation`, `FreeTrainTrackReservation`, `ClearPathReservation`, `ReverseTrainDirection`
- `src/pbs.cpp`, `src/pathfinder/follow_track.hpp`, `src/signal.cpp` (ported; see `docs/port-notes/pbs.md`)

## Blood files touched
- `engine/rail.blood`, `engine/train.blood`, `engine/water.blood`, `engine/command.blood`
- `tools/c7-verify/main.blood` (`c7_train_move_pbs`, `c7_pbs_remove` branches)
- `oracle/scripts/make_c7_pbs_remove_golden.sh`, `oracle/golden/c7_pbs_remove*`

## DONE and verified
- Commit `e31dea7`: straight-line PBS movement golden (`C7 TRAIN MOVE PBS OK`).
- C7.PBS.3 removal cleanup: `C7 PBS REMOVE OK record=9 ticks=300 map=ok money_ok`; all 32 C7 cases pass; 60-file golden deterministic; `blood test` -> passed=60 failed=0.
- `oracle/scripts/make_c7_pbs_depot_golden.sh` prepared but not yet run/verified.

## IN PROGRESS
- Run `c7_pbs_depot` golden (depot rotation/removal signal-buffer hooks), wire verifier branch.
- Add convert-rail reservation-reroute golden (rail -> monorail/maglev while reserved; need company avail railtypes setup) and verify `CmdConvertRail` subset.
- Remaining C7 gaps: YAPF pathfinding/junction choices, station/order/loading (C11), `reverse_at_signals=true`, `ReserveTrackUnderConsist`/`Train::Crash` collision cleanup, full signal semantics, multi-track goldens.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && blood build c7_verify.main -o /tmp/c7_verify && /tmp/c7_verify /workspace/openttd-blood`

## Last test output
- `/tmp/c7_verify /workspace/openttd-blood`: exit=0; last line `C7 PBS REMOVE OK record=9 ticks=300 map=ok money_ok`
- `blood test`: `passed=60 failed=0 executed=31 cached=29`

## Open questions / documented gaps
- YAPF pathfinding not ported; explicit failures in `choose_train_track`.
- Station/order/loading subsystem (C11) not ported.
- Depot rotation with an active reservation requires a second train with a depot order (C11); current depot golden exercises signal-buffer hooks without an active reservation.
- `Train::ReserveTrackUnderConsist`/`Train::Crash` and collision resumption not ported (no collision subsystem yet).
