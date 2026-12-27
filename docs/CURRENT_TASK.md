# Current task

## Active sub-step
- ID: C7.COL.2 DONE; next C8 road vehicles start (C8.RV.1 road depot/build vehicle) or C11 orders/stations to unblock YAPF.
- Goal: continue through remaining phases; C7 YAPF needs order destinations (C11) and long crash animation `DeleteLastWagon` remains.

## C++ functions involved
- `src/train_cmd.cpp`: `TrainController`, `TrainLocoHandler`, `CheckNextTrainTile`, `ChooseTrainTrack`, `TryPathReserve`, `ExtendTrainReservation`, `FreeTrainTrackReservation`, `ClearPathReservation`, `ReverseTrainDirection`, `ReserveTrackUnderConsist`, `Train::Crash`, `CheckTrainCollision`, `TrainsCrashed`, `TrainCrashed`, `HandleCrashedTrain`, `ChangeTrainDirRandomly`, `DeleteLastWagon`, `CmdForceTrainProceed`, `DetermineNextTrainForceProceeding`
- `src/vehicle.cpp`, `src/ground_vehicle.hpp`, `src/rail_cmd.cpp` (see `docs/port-notes/pbs.md`)
- `src/pbs.cpp`, `src/pathfinder/follow_track.hpp`, `src/signal.cpp` (ported)

## Blood files touched
- `engine/rail.blood`, `engine/train.blood`, `engine/water.blood`, `engine/command.blood`
- `tools/c7-verify/main.blood` (PBS branches + `c7_collision`, `c7_collision_anim`)
- `oracle/scripts/make_c7_*_golden.sh`, `oracle/golden/c7_*`
- `oracle/patches/0001-oracle-debug.patch` (`force-train-proceed`; synced vendor/oracle sources)

## DONE and verified
- Commits `e31dea7`, `8422ea7`, `5281fdb`, `494a1df`, `731ea16`, `7fae359`: PBS goldens (straight, remove, depot, convert, oneway, oneway block).
- Commit `10fb153`: collision crash cleanup (`C7 COLLISION OK`).
- C7.COL.2 crash animation: `C7 COLLISION ANIM OK record=12 ticks=200 map=ok money_ok`; all 38 C7 cases pass; 102-file golden deterministic; `blood test` -> passed=60 failed=0.

## IN PROGRESS
- Remaining C7 gaps: `DeleteLastWagon`/effect vehicles beyond crash animation state 4440, YAPF pathfinding/junction choices (needs C11 orders/stations), station/order/loading (C11), `reverse_at_signals=true`, full multi-track signal semantics.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && blood build c7_verify.main -o /tmp/c7_verify && /tmp/c7_verify /workspace/openttd-blood`

## Last test output
- `/tmp/c7_verify /workspace/openttd-blood`: exit=0; last line `C7 COLLISION ANIM OK record=12 ticks=200 map=ok money_ok`
- `blood test`: `passed=60 failed=0 executed=31 cached=29`

## Open questions / documented gaps
- YAPF pathfinding not ported; `ChooseTrainTrack` explicit failures remain; real destination pathfinding needs orders/stations (C11).
- Station/order/loading subsystem (C11) not ported.
- Effect vehicle creation (large/small explosion sprites) and `DeleteLastWagon` at crash animation state >= 4440 not ported; RNG consumption matches oracle through state 240.
