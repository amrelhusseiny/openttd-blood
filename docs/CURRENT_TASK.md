# Current task

## Active sub-step
- ID: C7.COL.3 DONE; next C8.RV.1 road vehicle depot/build commands (C8) or C11 order/station foundation to unblock YAPF.
- Goal: continue through remaining TARGET phases; C7 remaining gaps are YAPF (needs C11 orders/stations), `reverse_at_signals=true`, station/order/loading (C11), and station-tile crash wagon deletion.

## C++ functions involved
- `src/train_cmd.cpp`: `TrainController`, `TrainLocoHandler`, `CheckNextTrainTile`, `ChooseTrainTrack`, `TryPathReserve`, `ExtendTrainReservation`, `FreeTrainTrackReservation`, `ClearPathReservation`, `ReverseTrainDirection`, `ReserveTrackUnderConsist`, `Train::Crash`, `CheckTrainCollision`, `TrainsCrashed`, `TrainCrashed`, `HandleCrashedTrain`, `ChangeTrainDirRandomly`, `DeleteLastWagon`, `CmdForceTrainProceed`, `DetermineNextTrainForceProceeding`
- `src/vehicle.cpp`, `src/ground_vehicle.hpp`, `src/rail_cmd.cpp` (see `docs/port-notes/pbs.md`)
- `src/pbs.cpp`, `src/pathfinder/follow_track.hpp`, `src/signal.cpp` (ported)

## Blood files touched
- `engine/rail.blood`, `engine/train.blood`, `engine/water.blood`, `engine/command.blood`
- `tools/c7-verify/main.blood` (PBS + collision branches)
- `oracle/scripts/make_c7_*_golden.sh`, `oracle/golden/c7_*`
- `oracle/patches/0001-oracle-debug.patch` (`force-train-proceed`; synced vendor/oracle sources)

## DONE and verified
- Commits `e31dea7`, `8422ea7`, `5281fdb`, `494a1df`, `731ea16`, `7fae359`: PBS goldens.
- Commit `10fb153`: collision crash cleanup (`C7 COLLISION OK`).
- Commit `5378f72`: crash animation RNG/direction (`C7 COLLISION ANIM OK`).
- C7.COL.3 crash deletion: `C7 COLLISION DELETE OK record=12 ticks=4544 map=ok money_ok`; all 39 C7 cases pass; 85-file golden deterministic; `blood test` -> passed=60 failed=0.

## IN PROGRESS
- Remaining C7 gaps: YAPF pathfinding/junction choices (needs C11 orders/stations), station/order/loading (C11), `reverse_at_signals=true`, full multi-track signal semantics, station-tile `DeleteLastWagon` platform branch, effect vehicle sprites/pool.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && blood build c7_verify.main -o /tmp/c7_verify && /tmp/c7_verify /workspace/openttd-blood`

## Last test output
- `/tmp/c7_verify /workspace/openttd-blood`: exit=0; last line `C7 COLLISION DELETE OK record=12 ticks=4544 map=ok money_ok`
- `blood test`: `passed=60 failed=0 executed=31 cached=29`

## Open questions / documented gaps
- YAPF pathfinding not ported; `ChooseTrainTrack` explicit failures remain; real destination pathfinding needs orders/stations (C11).
- Station/order/loading subsystem (C11) not ported.
- Effect vehicle creation (explosion sprites/pool) not modelled; RNG consumption matches oracle.
