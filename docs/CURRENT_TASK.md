# Current task

## Active sub-step
- ID: C7.PBS.7 DONE; next C7.COL.1 collision crash cleanup (`ReserveTrackUnderConsist`/`Train::Crash`/`TrainCrashed`/`TrainsCrashed` + `CmdForceTrainProceed`) or C8+ if collision oracle setup blocks.
- Goal: continue closing C7 gaps with deterministic oracle goldens; YAPF real destinations need C11 orders/stations.

## C++ functions involved
- `src/train_cmd.cpp`: `TrainController`, `TrainLocoHandler`, `CheckNextTrainTile`, `ChooseTrainTrack`, `TryPathReserve`, `ExtendTrainReservation`, `FreeTrainTrackReservation`, `ClearPathReservation`, `ReverseTrainDirection`, `ReserveTrackUnderConsist`, `Train::Crash`, `CheckTrainCollision`, `TrainsCrashed`, `TrainCrashed`, `HandleCrashedTrain`, `CmdForceTrainProceed`, `DetermineNextTrainForceProceeding`
- `src/rail_cmd.cpp`, `src/vehicle.cpp`, `src/ground_vehicle.cpp` (see `docs/port-notes/pbs.md`)
- `src/pbs.cpp`, `src/pathfinder/follow_track.hpp`, `src/signal.cpp` (ported)

## Blood files touched
- `engine/rail.blood`, `engine/train.blood`, `engine/water.blood`, `engine/command.blood`
- `tools/c7-verify/main.blood` (`c7_train_move_pbs`, `c7_pbs_oneway`, `c7_pbs_oneway_block`, `c7_pbs_remove`, `c7_pbs_depot`, `c7_pbs_convert`)
- `oracle/scripts/make_c7_pbs_*_golden.sh`, `oracle/golden/c7_pbs_*`

## DONE and verified
- Commit `e31dea7`: straight-line PBS movement golden.
- Commit `8422ea7`: PBS removal cleanup golden.
- Commit `5281fdb`: PBS depot edit golden.
- Commit `494a1df`: PBS convert-rail reroute golden (+ GetAcceleration braking clamp fix).
- Commit `731ea16`: one-way PBS golden.
- C7.PBS.7 one-way blocking: `C7 PBS ONEWAY BLOCK OK record=7 ticks=300 map=ok money_ok`; all 36 C7 cases pass; 60-file golden deterministic; `blood test` -> passed=60 failed=0.

## IN PROGRESS
- Remaining C7 gaps: collision crash reservation cleanup and smoke effects, YAPF pathfinding/junction choices (needs C11 orders/stations), station/order/loading (C11), `reverse_at_signals=true`, full multi-track signal semantics.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && blood build c7_verify.main -o /tmp/c7_verify && /tmp/c7_verify /workspace/openttd-blood`

## Last test output
- `/tmp/c7_verify /workspace/openttd-blood`: exit=0; last line `C7 PBS ONEWAY BLOCK OK record=7 ticks=300 map=ok money_ok`
- `blood test`: `passed=60 failed=0 executed=31 cached=29`

## Open questions / documented gaps
- YAPF pathfinding not ported; `ChooseTrainTrack` explicit failures remain; real destination pathfinding needs orders/stations (C11).
- Station/order/loading subsystem (C11) not ported.
- Collision crash reservation cleanup, post-crash re-reservation and HandleCrashedTrain smoke effects not ported.
