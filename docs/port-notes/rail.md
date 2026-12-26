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

## Remaining gaps
- Company rail availability dates/`avail_railtypes` and
  `ValParamRailType` currently allow base rail types 0..3 without date/
  company availability checks; infrastructure rail counters are not updated
  (C12 company finance).
- `CmdBuildSingleRail` rail-tile signal auto-removal and railtype conversion
  branches, rail/road level crossings, water/coast docking and slope
  foundations beyond the tested flat subset need dedicated oracle goldens;
  `CmdBuildRailroadTrack`/`CmdRailTrackHelper`, removal, depots, signals,
  conversion, train vehicles, YAPF/pathfinding, NewGRF railtypes and rail UI
  remain unported.
