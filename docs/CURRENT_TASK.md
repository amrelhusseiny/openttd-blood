# Current task

## Active sub-step
- ID: C7.PBS.3 (reservation cleanup on signal/rail removal and depot rotation signal-buffer hooks; own oracle golden)
- Goal: port the remaining reservation/signal-buffer hooks around map edits and verify with a deterministic oracle golden.

## C++ functions involved
- `src/rail_cmd.cpp`: `CmdBuildTrainDepot` (~970), `CmdRemoveSingleRail` (~620), `CmdRemoveSingleSignal` (~1250), `CmdBuildSingleSignal` (~1070), `GetTileTrackStatus_Rail`
- `src/train_cmd.cpp`: `ReserveTrackUnderConsist` (~3187), `Train::Crash` cleanup (~3225), `MarkTrainAsStuck`, `ReverseTrainDirection`, `CheckNextTrainTile`, `CheckTrainStayInDepot`, `ClearPathReservation`, `FreeTrainTrackReservation`, `ExtendTrainReservation`, `ChooseTrainTrack`, `TryPathReserve`, `TrainController`, `TrainLocoHandler`
- `src/pbs.cpp` and `src/pathfinder/follow_track.hpp` (already ported in C7.PBS.1; notes in `docs/port-notes/pbs.md`)
- `src/signal.cpp`: signal buffer/ExploreSegment/UpdateSignalsOnSegment (ported)

## Blood files touched
- `engine/rail.blood`, `engine/train.blood`, `engine/command.blood`, `engine/water.blood`
- `tools/c7-verify/main.blood` (`c7_train_move_pbs` branch)

## DONE and verified
- Commit `66db8fe`: presignal movement golden.
- Commit `2c50b49`: PBS reservation/follower/signal-buffer groundwork + deterministic 60-file `c7_train_move_pbs` oracle golden.
- Straight-line PBS movement (`c7_train_move_pbs`): `C7 TRAIN MOVE PBS OK record=7 ticks=300 map=ok money_ok`; all 31 C7 verifier cases pass; `blood test` -> `passed=60 failed=0 executed=31 cached=29`.
- Port notes: `docs/port-notes/pbs.md`.

## IN PROGRESS
- Remaining C7.PBS gaps: `CmdBuildTrainDepot` rotation reservation/signal-buffer hook, `CmdRemoveSingleRail`/`CmdRemoveSingleSignal` reservation cleanup, `ReserveTrackUnderConsist`/`Train::Crash` cleanup, YAPF pathfinding, station/order/loading (C11), `reverse_at_signals=true` branch, multi-track/junction PBS goldens.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && blood build c7_verify.main -o /tmp/c7_verify && /tmp/c7_verify /workspace/openttd-blood`

## Last test output
- `/tmp/c7_verify /workspace/openttd-blood`: exit=0; `C7 TRAIN MOVE PBS OK record=7 ticks=300 map=ok money_ok`
- `blood test`: `ok listed=0 picked=60 executed=31 passed=60 failed=0 skipped=0 refused=0 cached=29`

## Open questions / documented gaps
- YAPF pathfinding (`DoTrainPathfind`, `YapfTrainChooseTrack`, `TryReserveSafeTrack`) not ported; `choose_train_track` fails explicitly.
- Station/order/loading subsystem (C11) not ported; station/order branches fail explicitly if reached.
- `reverse_at_signals=true` branch and forced-proceed stuck interactions unverified for other corpus settings.
