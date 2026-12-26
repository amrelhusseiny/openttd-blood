# C7 Rail port notes

## Scope
C7 will port OpenTTD 16.0 rail map layout, rail construction/removal and
conversion, depots, signals, trains, and YAPF pathfinding, with oracle parity
on the corpus saves and rail command record goldens.

## Reference C++ files/functions
- `src/rail_type.h`, `src/track_type.h`, `src/slope_type.h`:
  `RailType`, `Track`, `TrackBits`, `Trackdir`, `Slope`, `Foundation`.
- `src/rail_map.h`:
  `GetRailTileType`, `IsPlainRail`, `IsPlainRailTile`, `HasSignals`,
  `SetHasSignals`, `IsRailDepot`, `IsRailDepotTile`, `GetRailType`,
  `SetRailType`, `GetTrackBits`, `SetTrackBits`, `HasTrack`,
  `GetRailDepotDirection`, `GetRailDepotTrack`,
  `GetRailReservationTrackBits`, `SetTrackReservation`, `TryReserveTrack`,
  `UnreserveTrack`, `HasDepotReservation`, `SetDepotReservation`,
  `GetDepotReservationTrackBits`, signal accessors, `GetRailGroundType`,
  `SetRailGroundType`, `GetTileRailType`, `MakeRailNormal`,
  `SetRailDepotExitDirection`, `MakeRailDepot`.
- `src/track_func.h`: `IsValidTrack`, `CornerToTrackBits`,
  `TrackToOppositeTrack`, `DiagDirToDiagTrack`, `TracksOverlap`,
  trackdir conversions and track delta helpers.
- `src/slope_func.h`: slope corner/raise helpers, `GetRailFoundation`,
  foundation corner helpers.
- `src/rail.h`, `src/rail.cpp`: `RailTypeInfo`, compatibility/power helpers,
  `RailBuildCost`, `RailClearCost`, `RailConvertCost`, `ValParamRailType`,
  `HasRailTypeAvail`, company rail-type availability.
- `src/rail_cmd.cpp`: `CmdBuildSingleRail`, `CmdRemoveSingleRail`,
  `CmdRailTrackHelper`, `CmdBuildRailroadTrack`, `CmdRemoveRailroadTrack`,
  `CmdBuildTrainDepot`, `CmdBuildSingleSignal`, `CmdRemoveSingleSignal`,
  `CmdConvertRail`, `GetRailFoundation`, `CheckTrackCombination`,
  `CheckRailSlope`, `ValidateAutoDrag`, rail palette/keyboard helpers,
  `TileLoop`/rail animation and train path hooks.
- `src/train_cmd.cpp`, `src/train.h`, `src/pathfinder/yapf/*`,
  `src/signal.cpp`, `src/rail_gui.cpp`: future train, signal and YAPF/UI
  increments.

## Implemented increments
### C7 rail map accessors and base CmdBuildRail increment
- `engine/rail.blood` ports base `RailType`, `RailTileType`,
  `RailGroundType`, `Track`/`TrackBits` constants, `Foundation` values,
  rail map accessors/reservation/signal map helpers, `MakeRailNormal` and
  `MakeRailDepot`, base railtype compatibility/power/cost helpers,
  `GetRailFoundation` and `CheckRailSlope`, and `CmdBuildSingleRail`
  (`cmd_build_single_rail`) for clear/other-tile placement and adding track to
  existing plain rail tiles.
- `engine/command.blood` adds `CommandArgs.BuildRail` and dispatches command
  2 (`Commands::BuildRail` -> `CmdBuildSingleRail`).
- `engine/water.blood` exposes `get_flooding_behaviour` and queries
  `GetRailGroundType == HalfTileWater` for flooded rail halftile behaviour.
- Unit tests cover rail map bit layout (`MakeRailNormal`, `MakeRailDepot`,
  track reservations/power/compatibility/cost helpers).
- Oracle script `oracle/scripts/make_c7_rail_build_golden.sh` generates a
  deterministic 5-command flat.sav record: build rail X at tile 1491, add rail
  Y crossing, reject an already-built duplicate, reject railtype 99 and reject
  track 9, with before/after C4 settings, map checksums and CMDSTATE company
  money snapshots. `tools/c7-verify` replays the record and checks costs,
  errors, RNG, map checksum and company money.
- Evidence: `C7 RAIL BUILD OK record=5 map=ok money_ok`;
  `C7_RAIL_BUILD_GOLDENS_DETERMINISTIC`.

### C7 long-track build/remove and single-track removal increment
- `engine/rail.blood` adds `Trackdir` constants/helpers
  (`TrackToTrackdir`, `TrackdirToTrack`, `ReverseTrackdir`,
  `IsDiagonalTrack`, `IsDiagonalTrackdir`, `GetOtherTrackdir`, `SignalOnTrack`,
  `HasSignalOnTrack`), `_trackdelta`, `ValidateAutoDrag`,
  `CmdRailTrackHelper`, `CmdBuildRailroadTrack`, `CmdRemoveRailroadTrack`,
  and the plain-rail `CmdRemoveSingleRail` subset:
  ownership/plain-rail/track-presence checks, `RailClearCost`, remaining
  track bits/reservation update, water-halftile `MakeShore` and
  `DoClearSquare` when the last track is removed.
- `engine/command.blood` adds `CommandArgs.BuildRailLong`, `RemoveRail`, and
  `RemoveRailLong`, dispatching command IDs 0 (`BuildRailLong`), 1
  (`RemoveRailLong`), and 3 (`RemoveRail`).
- Oracle instrumentation adds `remove-rail TILE TRACK` and
  `remove-rail-long END START TRACK` injection ops (synced into
  `oracle/openttd/src` and patch; documented in `oracle/FORMAT.md`).
- Oracle script `oracle/scripts/make_c7_rail_track_golden.sh` generates a
  deterministic 16-command flat.sav record on the coast/grass terrain around
  tiles 1489-1491: 3-tile X build across coast and grass (foundation and water
  clear costs), duplicate all-already-built long drag quirk, Y crossing,
  non-diagonal Upper/Lower zig-zag build, invalid end/railtype/track, `fail=1`
  on already-built tiles, single removals (X, Y, absent track), long removals
  including missing-track skipping and zig-zag Upper/Lower, final track
  clearing, and invalid removal parameters. `tools/c7-verify` replays both C7
  records with before/after C4 settings, map checksum, RNG and company money.
- Evidence: `C7 RAIL TRACK OK record=16 map=ok money_ok`;
  `C7_RAIL_TRACK_GOLDENS_DETERMINISTIC`; `blood test passed=53 failed=0`.

## Remaining gaps
- Company rail availability dates/`avail_railtypes` and
  `ValParamRailType` currently allow base rail types 0..3 without date/
  company availability checks; infrastructure rail counters are not updated
  (C12 company finance).
- `CmdBuildSingleRail` rail-tile signal auto-removal and railtype conversion
  branches, rail/road level crossings, water/coast docking (`CheckForDockingTile`
  and station ownership checks) and non-flat subset coverage need dedicated
  oracle goldens. `CmdRemoveSingleRail` road level crossings and signal
  removal, and train/map reservation-train hooks remain unported; train
  reservation bits are preserved where tested.
- `CmdBuildRailroadTrack`/`CmdRailTrackHelper` are covered by the flat/coast
  16-command golden but not by obstacle fail-on-obstacle goldens or signaling
  tiles; depots, signals, conversion, train vehicles, YAPF/pathfinding,
  NewGRF railtypes and rail UI remain unported.
