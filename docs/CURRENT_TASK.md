# Current task

## Active sub-step
- ID: C7.PBS.1–C7.PBS.5 (PBS/signal reservation groundwork + straight-line PBS movement golden)
- Goal: implement path-based signalling and reservation logic in `engine/train.blood`/`engine/rail.blood` and verify against oracle golden `c7_train_move_pbs`.

## C++ functions involved
- `src/pathfinder/follow_track.hpp`: `CFollowTrackT::Follow/ForcedReverse/FollowTileExit/QueryNewTileTrackStatus/CanEnterNewTile/MaskReservedTracks` (~137-390)
- `src/pbs.cpp`: `GetReservedTrackbits`, `TryReserveRailTrack`, `UnreserveRailTrack`, `FollowReservation`, `CheckTrainsOnTrack`, `FollowTrainReservation`, `GetTrainForReservation`, `IsSafeWaitingPosition`, `IsWaitingPositionFree` (~25-461)
- `src/train_cmd.cpp`: `CheckNextTrainTile` (~2291), `CheckTrainStayInDepot` (~2353), `ClearPathReservation` (~2434), `FreeTrainTrackReservation` (~2460), `ExtendTrainReservation` (~2530), `ChooseTrainTrack` (~2778), `TryPathReserve` (~2952), `TrainMovedChangeSignals` (~3172), `ReserveTrackUnderConsist` (~3187), `TrainController` (~3372), `TrainLocoHandler` (~4029), `ReverseTrainDirection` (~2060), `MarkTrainAsStuck` (~1608)
- `src/signal.cpp`: `SmallSet`, `ExploreSegment`, `UpdateSignalsAroundSegment`, `UpdateSignalsInBuffer`, `AddTrackToSignalBuffer`, `AddSideToSignalBuffer`, `UpdateSignalsOnSegment`, `SetSignalsOnBothDir` (~33-680)
- `src/rail_cmd.cpp`: `GetTileTrackStatus_Rail`, `CmdBuildSingleSignal`, `CmdBuildTrainDepot`
- `src/vehicle.cpp`: `EnsureNoVehicleOnGround`

## Blood files touched
- `engine/train.blood`: signal buffer, follower/PBS helpers, `mark_train_as_stuck`, `extend_train_reservation`, `choose_train_track`, `try_path_reserve`, `free_train_track_reservation`, `train_clear_path_reservation`, `check_train_stay_in_depot`, `train_check_next_train_tile`, partial `train_controller`.
- `engine/rail.blood`: station map accessors/reservation helpers, `get_tile_track_status_rail`, `get_reserved_trackbits`, `try_reserve_rail_track`, `unreserve_rail_track`.
- `engine/command.blood`: persistent `signal_buffer` state and drain in `internal_execute_process_result`.

## DONE and verified
- Committed through `66db8fe` (presignal-chain movement golden green).
- Build `blood build c7_verify.main -o /tmp/c7_verify` succeeds after PBS groundwork.
- Oracle golden generated: `oracle/scripts/make_c7_train_move_pbs_golden.sh`, 60 files `oracle/golden/c7_train_move_pbs*`; determinism diff empty.
- Extracted oracle checkpoint map/vehicle values at t0/50/100/150/200/250/300 (see subagent report; signal states and reservations match probe).

## IN PROGRESS
- Wiring `train_controller` (force_proceed/red signal branch/`TrainMovedChangeSignals`/TryPathReserve), `reverse_train_direction` PBS branch, `train_loco_handler` stuck/LeavingStation branches, ExploreSegment Station branch, `ensure_no_vehicle_on_ground`, `cmd_build_single_signal` reservation/PBS hooks.
- Adding `c7_train_move_pbs` verifier branch in `tools/c7-verify/main.blood` and running Blood against oracle golden.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && blood build c7_verify.main -o /tmp/c7_verify && blood test`

## Last test output
- Last full `blood test` before PBS groundwork: `passed=60 failed=0 executed=17 cached=43` (commit `66db8fe`).
- Current build: `ok: built c7_verify.main -> /tmp/c7_verify` (PBS golden verifier not wired yet).

## Open questions / documented gaps
- YAPF pathfinder (`DoTrainPathfind`, `YapfTrainChooseTrack`, `TryReserveSafeTrack`, `YapfTrainFindNearestSafeTile`) not ported; `choose_train_track` fails explicitly on junction/choice/safe-fallback paths.
- Station/order/loading subsystem (C11) not ported; `process_orders_subset` and station branches fail explicitly where hit.
- `reverse_at_signals=true` branch and forced-proceed signal decrement details pending full controller wiring.
