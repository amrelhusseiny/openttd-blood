# Current task

## Active sub-step
- ID: C7.COL.1 DONE; next C7.COL.2 `HandleCrashedTrain` smoke/explosion RNG effects and crash animation golden, or C8 road vehicles start.
- Goal: continue closing C7 gaps and move to C8+; YAPF real destinations need C11 orders/stations.

## C++ functions involved
- `src/train_cmd.cpp`: `TrainController`, `TrainLocoHandler`, `CheckNextTrainTile`, `ChooseTrainTrack`, `TryPathReserve`, `ExtendTrainReservation`, `FreeTrainTrackReservation`, `ClearPathReservation`, `ReverseTrainDirection`, `ReserveTrackUnderConsist`, `Train::Crash`, `CheckTrainCollision`, `TrainsCrashed`, `TrainCrashed`, `HandleCrashedTrain`, `CmdForceTrainProceed`, `DetermineNextTrainForceProceeding`
- `src/vehicle.cpp`, `src/ground_vehicle.hpp`, `src/rail_cmd.cpp` (see `docs/port-notes/pbs.md`)
- `src/pbs.cpp`, `src/pathfinder/follow_track.hpp`, `src/signal.cpp` (ported)

## Blood files touched
- `engine/rail.blood`, `engine/train.blood`, `engine/water.blood`, `engine/command.blood`
- `tools/c7-verify/main.blood` (PBS branches + `c7_collision`)
- `oracle/scripts/make_c7_pbs_*_golden.sh`, `oracle/scripts/make_c7_collision_golden.sh`, `oracle/golden/c7_pbs_*`, `oracle/golden/c7_collision*`
- `oracle/patches/0001-oracle-debug.patch` (`force-train-proceed` script command; synced vendor/oracle sources)

## DONE and verified
- Commit `e31dea7`: straight-line PBS movement golden.
- Commit `8422ea7`: PBS removal cleanup golden.
- Commit `5281fdb`: PBS depot edit golden.
- Commit `494a1df`: PBS convert-rail reroute golden (+ GetAcceleration braking clamp fix).
- Commit `731ea16`: one-way PBS golden.
- Commit `7fae359`: one-way PBS blocking golden.
- C7.COL.1 collision: `C7 COLLISION OK record=12 ticks=96 map=ok money_ok`; all 37 C7 cases pass; 66-file golden deterministic; `blood test` -> passed=60 failed=0.

## IN PROGRESS
- Remaining C7 gaps: `HandleCrashedTrain` smoke/explosion effects and post-crash animation, YAPF pathfinding/junction choices (needs C11 orders/stations), station/order/loading (C11), `reverse_at_signals=true`, full multi-track signal semantics.

## Exact next command
`export PATH="$PWD/vendor/blood:$PATH" && blood build c7_verify.main -o /tmp/c7_verify && /tmp/c7_verify /workspace/openttd-blood`

## Last test output
- `/tmp/c7_verify /workspace/openttd-blood`: exit=0; last line `C7 COLLISION OK record=12 ticks=96 map=ok money_ok`
- `blood test`: `passed=60 failed=0 executed=31 cached=29`

## Open questions / documented gaps
- YAPF pathfinding not ported; `ChooseTrainTrack` explicit failures remain; real destination pathfinding needs orders/stations (C11).
- Station/order/loading subsystem (C11) not ported.
- `HandleCrashedTrain` smoke/explosion effects (RNG/effect vehicles) not ported; golden stops at crash tick.
