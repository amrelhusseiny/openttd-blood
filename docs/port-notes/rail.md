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

### C7 rail depot and ClearTile_Rail increment
- `engine/rail.blood` adds `CanBuildDepotByTileh`,
  `CmdBuildTrainDepot` (new depot build/clear/rotate and railtype/ownership/
  slope checks), `RemoveTrainDepot`, and `ClearTile_Rail` (Auto ownership/
  plain-rail/building errors, plain-rail track removal loop plus water-ground
  clearing, and depot removal). `engine/terrain.blood` routes TILE_RAILWAY
  clearance to it.
- `engine/map.blood` adds `IsValidDiagDirection`, `InclinedSlope`, and
  `TILE_HEIGHT_STEP`; `engine/economy.blood` adds `PRICE_BUILD_DEPOT_TRAIN`
  (5) and `PRICE_CLEAR_DEPOT_TRAIN` (30); `engine/water.blood` exposes
  `EnsureNoVehicleOnGround` (vehicle subsystem stub).
- `engine/command.blood` adds `CommandArgs.BuildRailDepot` and command 7
  dispatch, plus `Company.avail_railtypes` (default bit 0 rail only) so
  `ValParamRailType` checks the current company's available rail types (matches
  1950 flat corpus; engine introduction/date recomputation remains a gap).
- `oracle/scripts/make_c7_rail_depot_golden.sh` generates a deterministic
  15-command flat.sav record: depot build, same-direction no-op, rotation,
  same tile other-railtype reject, depot-on-plain-rail Auto clear reject,
  invalid railtype/diagonal/availability rejects, clear depot (cost 60),
  clear empty grass, failed unavailable monorail depot, crossing clear via
  `ClearTile_Rail` (two remove costs), fresh depot on cleared tile and final
  depot clear. `tools/c7-verify` replays commands 2/4/7 plus the existing
  records.
- Evidence: `C7 RAIL DEPOT OK record=15 map=ok money_ok`;
  `C7_RAIL_GOLDENS_DETERMINISTIC`; `blood test passed=54 failed=0`.

### C7 signal build/convert/copy/remove increment
- `engine/rail.blood` adds `SignalType`/`SignalVariant` constants,
  `_signal_along_trackdir`/`_signal_against_trackdir` tables, `IsPbsSignal`,
  `Get/SetSignalType`, `Get/SetSignalVariant`, `CycleSignalSide`,
  `KillFirstBit`, `CmdBuildSingleSignal` (validation, ownership, overlap
  rejection, cost differences for new/convert/copy, signal side cycling,
  PBS state update, signal copy and skip behavior), and
  `CmdRemoveSingleSignal` (plain-rail/track/signal/ownership checks, present
  bits removal, state clear, variant clear on last signal, ClearSignals cost).
- `engine/rail.blood` also wires `CmdBuildSingleRail` to auto-remove existing
  signals on overlapping track combinations via command 9, reorders
  `CheckRailSlope` before signal auto-removal to match the source, and wires
  `CmdRemoveSingleRail`/`ClearTile_Rail` to remove signals on removed tracks.
- `engine/command.blood` adds `CommandArgs.BuildSignal`/`RemoveSignal` and
  dispatches command IDs 8/9; `engine/economy.blood` adds
  `PRICE_BUILD_SIGNALS` (3) and `PRICE_CLEAR_SIGNALS` (28).
- Oracle instrumentation adds `remove-signal TILE TRACK` (synced into
  `oracle/openttd/src` and patch; documented in `oracle/FORMAT.md`).
- `oracle/scripts/make_c7_rail_signal_golden.sh` generates a deterministic
  34-command flat.sav record: signal build/cycle/convert/skip/copy/error
  cases on track X, PBS path/convert + remove-last-signal variant reset,
  signal rejection on a crossing, auto-removal while adding crossing track
  with auto_remove 0/1, signal removal via `RemoveRail` and via
  `LandscapeClear`, missing-track/missing-tile/error parameter cases.
  `tools/c7-verify` replays commands 8/9 and all prior C7 records.
- Evidence: `C7 RAIL SIGNAL OK record=34 map=ok money_ok`;
  `C7_RAIL_GOLDENS_DETERMINISTIC`; `blood test passed=55 failed=0`.

### C7 rail conversion increment
- `engine/rail.blood` adds `RailConvertCost` (build+clear rebuild cost,
  compatible rail upgrade path) and `CmdConvertRail` for the railway
  plain/depot subset: ValParamRailType/area bounds, ownership, same-type skip,
  railtype compatibility, execute `SetRailType`, per-tile/plain-track/depot
  conversion cost and `STR_ERROR_NO_SUITABLE_RAILROAD_TRACK` when nothing is
  convertible. Crossing/station/tunnelbridge conversion remains explicitly
  gated to later increments.
- `CmdBuildSingleRail` conversion branch now calls command 15 (`ConvertRail`)
  when the rail types differ and only the existing type powers the new type,
  preserving its cost, or returns CMD_ERROR otherwise.
- `engine/command.blood` adds `CommandArgs.ConvertRail`, command 15 dispatch
  and `CommandState.set_company_avail_railtypes`.
- Oracle instrumentation adds `convert-rail END START TOTYPE DIAGONAL` and
  test-setup `set-company-avail-railtypes COMPANY MASK` ops (synced and
  documented). `oracle/scripts/make_c7_rail_convert_golden.sh` generates a
  deterministic 21-command flat.sav record: rail/electric/mono/maglev/rail
  conversion round-trip with 1/2 tracks costs, same-type/grass/off-map errors,
  depot conversion and diagonal flag, multi-tile area conversion, single-rail
  build-time electric conversion cost, add-track without conversion on
  electric, incompatible mono-on-electric rejection, and unavailable railtype
  rejection. `tools/c7-verify` sets the matching available railtype mask for
  this case and replays all commands.
- Evidence: `C7 RAIL CONVERT OK record=21 map=ok money_ok`;
  `C7_RAIL_GOLDENS_DETERMINISTIC`; `blood test passed=56 failed=0`.

### C7 rail/road level crossing increment
- `engine/road.blood` adds level-crossing map accessors (IsLevelCrossing,
  crossing road/rail axis/bits/track, reservation/barred helpers,
  GetRoadside/HasRoadWorks, MakeRoadCrossing), `RoadBuildCost`/`RoadClearCost`
  base type helpers, `RoadNoLevelCrossing`, and `RoadBuildCost` crossing paths:
  `CmdBuildRoad` builds a crossing over a single straight plain rail track
  (parallel axis goes through Auto-clear error handling), rejects/handles
  existing crossings and existing road types, and `ClearTile_Road` handles
  crossing Auto rejection, non-Auto road removal and nested rail clear.
  `RemoveRoad` gained crossing removal back to plain rail (or tram-only type
  removal); `RemoveRoad` normal path is unchanged otherwise.
- `engine/rail.blood` adds `AxisToTrack`, `RailNoLevelCrossings` (base),
  `is_valid_level_crossing_slope`, `CmdBuildSingleRail` road-crossing path
  (valid crossing slopes, Auto/ownership, road-works/one-way/restriction
  checks, partial-road completion costs, `MakeRoadCrossing`, reservation),
  `CmdRemoveSingleRail` road-crossing removal back to normal road, and
  `CmdConvertRail` level-crossing railtype conversion.
- `oracle/scripts/make_c7_rail_crossing_golden.sh` generates a deterministic
  23-command flat.sav record over tiles 1492-1497: road X then rail Y crossing
  (build, already-built, parallel clear rejection, removal back to road,
  rebuild, conversion, clear crossing), rail X then road Y crossing (build,
  duplicate, incompatible pieces rejection, removal, road clear), partial-road
  crossing completion (NW piece + rail X), and parallel rail-over-road
  rejection cases. `tools/c7-verify` loads save towns (matching m2 town IDs)
  and replays `BuildRoad` command 26 plus all prior C7 commands.
- Evidence: `C7 RAIL CROSSING OK record=23 map=ok money_ok`;
  `C7_RAIL_GOLDENS_DETERMINISTIC`; `blood test passed=57 failed=0`;
  `engine.level crossing clear roundtrip` passes.

### C7 rail/depot slope foundation golden increment
- `oracle/scripts/make_c7_rail_slope_golden.sh` generates a deterministic
  22-command flat.sav record exercising the existing `GetRailFoundation` /
  `CheckRailSlope` / depot `CanBuildDepotByTileh` implementations on real
  sloped grass tiles (flat.sav slope 3 and 12 areas): all six track
  orientations on both slope families, all four depot exit directions on both
  slope families, and stacking additional tracks onto an already-built sloped
  rail tile. Costs cover rail build + foundation price + clear cost vs plain
  build costs. `tools/c7-verify` replays it with the existing command set.
- Evidence: `C7 RAIL SLOPE OK record=22 map=ok money_ok`;
  `C7_RAIL_GOLDENS_DETERMINISTIC`; `blood test passed=57 failed=0`.

### C7 signal track drag/autofill increment
- `engine/rail.blood` adds trackdir-bit helpers
  (`TrackBitsToTrackdirBits`, `TrackdirBitsToTrackBits`, `_trackdir_to_exitdir`,
  `_exitdir_reaches_trackdirs`, `FindFirstTrackdir`/`RemoveFirstTrackdir`
  subset), `GetTileTrackStatus_Rail/Road/TunnelBridge` rail-trackdir subset,
  `AdvanceSignalAutoFill`, `CmdSignalTrackHelper` and the
  `CmdBuildSignalTrack`/`CmdRemoveSignalTrack` wrappers: regular density
  placement, autofill traversal through rail/road-crossing/tunnelbridge tiles
  with loop prevention and bridge length counters, `minimise_gaps` lookahead
  and overshoot placement, signal style/direction copying from an existing
  first-tile signal, ctrl-mode variant behavior and remove-across-track mode.
- `engine/command.blood` adds `CommandArgs.BuildSignalLong`/`RemoveSignalLong`
  and command 114/115 dispatch.
- Oracle instrumentation adds `build-signal-long TILE END TRACK SIGTYPE SIGVAR
  MODE AUTOFILL MINIMISE_GAPS DENSITY` and `remove-signal-long TILE END TRACK
  AUTOFILL` injection ops (synced and documented).
- `oracle/scripts/make_c7_rail_signal_track_golden.sh` generates a
  deterministic 25-command flat.sav record: 10-tile rail line and regular
  density-2 signal placement, repeated existing-signal no-op, minimize-gaps
  mode, alternate sigtype, manual Entry/Semaphore start signal copied across a
  drag, remove-all then error, remove with autofill continuing to line end,
  greedy placement with existing signals, fresh autofill build stopping at
  grass, ctrl-mode variant conversion cost, and invalid density/track/type/
  variant/start/end/absent-track cases. `tools/c7-verify` replays commands
  114/115.
- Evidence: `C7 RAIL SIGNAL TRACK OK record=25 map=ok money_ok`;
  `C7_RAIL_GOLDENS_DETERMINISTIC`; `blood test passed=58 failed=0`.

### C7 rail bridge/tunnel construction and conversion increment
- `engine/rail.blood` adds `MakeRailBridgeRamp`/`MakeRailTunnel` map helpers,
  tunnel bridge reservation helpers, `ClearTile_TunnelBridge` rail/auto subset
  (owner/auto checks, clear cost using `ClearBridge`/`ClearTunnel` +
  `RailClearCost`, ramp/endpoint clear and bridge-middle removal) and
  `CmdConvertRail` tunnelbridge conversion with duplicate-endpoint skipping
  inside the selected tile area and per-piece conversion cost including both
  ramps and tunnel/bridge length.
- `engine/map.blood` adds `ClearSingleBridgeMiddle`/`ClearBridgeMiddle` and
  tunnelbridge reservation accessors; `engine/economy.blood` adds
  `PRICE_CLEAR_BRIDGE` (29) and `PRICE_CLEAR_TUNNEL` (33).
- `engine/road.blood` extends `CmdBuildBridge`/`CmdBuildTunnel` with rail
  transport paths (availability checks, endpoints clearing, slope/bridge
  height/above checks, `MakeRailBridgeRamp`/`MakeRailTunnel`, rail length cost,
  bridge length cost multiplier) and makes `CheckBuildAbove` match the C++
  clear/rail/road/tunnelbridge handlers used by bridge construction.
- Oracle instrumentation adds `build-bridge END START TRANSPORT BRIDGE RAILTYPE
  ROADTYPE` and `build-tunnel START TRANSPORT RAILTYPE ROADTYPE` ops (synced and
  documented). `oracle/scripts/make_c7_rail_tunnel_bridge_golden.sh` generates a
  deterministic 12-command flat.sav record: rail bridge build, electric
  conversion, clear, rebuild after clear, rail tunnel build on slope 6/9 pair,
  tunnel electric conversion, tunnel clear, and invalid start/track slope,
  overlapping-bridge, railtype and bridge-type cases. `tools/c7-verify` replays
  commands 5/13 and sets available railtypes for this case.
- Evidence: `C7 RAIL TUNNEL BRIDGE OK record=12 map=ok money_ok`;
  `C7_RAIL_GOLDENS_DETERMINISTIC`; `blood test passed=59 failed=0`.

### C7 train/vehicle base and rail-depot build increment
- Added `docs/port-notes/trains.md` and `engine/engines.blood` runtime engine
  state from `content/base/engines.txt` + save `ENGN`
  (`saveload/engine_sl.blood`), base cargo resolution, `IsEngineBuildable`,
  `GetPrice`/`Engine::GetCost`, `CanCarryCargo` and `GetLifeLengthInDays`.
- Added `engine/vehicle.blood` `Vehicle` defaults/pool/unit-number tracking
  plus save `VEHS` common/effect scalar loading
  (`saveload/vehicle_sl.blood`), and `engine/train.blood`
  `CmdBuildRailVehicle` single-head base engine path + `CmdBuildVehicle`
  rail-depot path with cost/error/unit-number/RNG/refit-no-cargo and
  temporary refit rollback semantics; command 34 dispatch. Unsupported
  wagon/multihead/articulated/capacity refits fail explicitly and are
  documented in `docs/port-notes/trains.md`.
- Oracle instrumentation adds `build-vehicle-post` and the test-setup
  `set-interactive-random SEED` op (synced and documented).
  `oracle/scripts/make_c7_train_build_golden.sh` generates deterministic
  before/after state/cmdstate/c4settings/mapchecksum goldens and a
  12-command record (successful engine 0 builds, cargo/refit, unavailable
  engine IDs, invalid depot/cargo). `tools/c7-verify` now decodes command 34
  and compares the complete before/after oracle vehicle lines as well as
  costs/errors/RNG/map/money.
- Evidence: `C7 TRAIN BUILD OK record=12 map=ok money_ok`;
  `C7_TRAIN_BUILD_GOLDENS_DETERMINISTIC` (two script runs identical);
  `blood test` -> `passed=60 failed=0`.

### C7 train single-engine sale increment
- `engine/train.blood` adds command 35 `CmdSellVehicle` single free-standing
  rail engine subset: buildable-type/ownership/crashed/stopped-in-depot
  checks, depot/speed/chain state validation, refund cost (`-value`), pool slot
  release and unit-number release; oracle `sell-vehicle-post` op added and
  synced; deterministic 12-command flat `c7_train_sell` golden covers sale
  refunds, `sell_chain`/`backup_order` variants, repeated/out-of-range/effect
  ID errors, slot/unit reuse on rebuild and final state; `tools/c7-verify`
  compares before/after oracle vehicle lines and money.
- Evidence: `C7 TRAIN SELL OK record=12 map=ok money_ok`;
  `C7_TRAIN_SELL_GOLDENS_DETERMINISTIC`; `blood test` -> `passed=60 failed=0`.

### C7 base wagon build and free-wagon sale increment
- `engine/train.blood` adds `CmdBuildRailWagon` base free-wagon path
  (railtype compatibility, depot placement, `WAGON|FREE_WAGON` subtype,
  cargo/capacity/railtype/date/build year/random/group state) and extends
  single-vehicle sale to free wagons; identical free-wagon linking via
  `CmdMoveRailVehicle` is gated explicitly.
- Added deterministic 11-command flat `c7_wagon_build` golden covering
  wagons 27/28 (PASS cap40 / MAIL cap30 costs), unavailable wagon, engine and
  wagon sale refunds/errors, slot reuse and invalid cargo; extended
  `tools/c7-verify` to compare before/after oracle vehicle lines.
- Evidence: `C7 WAGON BUILD OK record=11 map=ok money_ok`;
  `C7_WAGON_BUILD_GOLDENS_DETERMINISTIC`; `blood test` -> `passed=60 failed=0`.

### C7 free-wagon consists and engine normalization increment
- Ported `Vehicle::SetNext`, `GetFreeWagonsInDepot`, `RemoveFromConsist`,
  `InsertInConsist`, `NormaliseSubtypes`, `NormaliseTrainHead` unit
  assignment, `CmdMoveRailVehicle` whole-chain move subset and
  `NormalizeTrainVehInDepot`; wired same-type free-wagon linking in
  `CmdBuildRailWagon` and `use_free_vehicles` attach in `CmdBuildVehicle`.
  Corrected runtime `TrackBits{Track::Depot}` representation to `0x80`.
- Oracle instrumentation adds `dump-vehicle-detail` (`OTTD-VEHICLES 1`, synced
  and documented) recording detailed vehicle scalars and chain links.
  Added deterministic 7-command flat `c7_wagon_consist` golden (free chain
  linking + two-chain normalization on a second engine) and extended
  `tools/c7-verify` to compare the full detail list before/after.
- Evidence: `C7 WAGON CONSIST OK record=7 map=ok money_ok`;
  `C7_WAGON_CONSIST_GOLDENS_DETERMINISTIC`; `blood test` -> `passed=60 failed=0`.

### C7 chained consist sale increment
- Extended `CmdSellRailWagon` to base linked engine/wagon chains: whole-chain
  and single-vehicle `RemoveFromConsist`, per-part refund, `NormaliseSubtypes`
  of remaining head, front-engine config/unit transfer subset,
  `NormaliseTrainHead`, and chain deletion with unit-number release.
- Added deterministic 10-command flat `c7_consist_sell` golden with mid-run
  vehicle-detail snapshots after head-engine sale (free wagon chain) and
  middle-wagon sale, plus final chain sale; extended `tools/c7-verify` to
  check the mid and final detail lists.
- Evidence: `C7 CONSIST SELL OK record=10 map=ok money_ok`;
  `C7_CONSIST_SELL_GOLDENS_DETERMINISTIC`; `blood test` -> `passed=60 failed=0`.

### C7 train reverse-direction increment
- Added `CmdReverseTrainDirection` command 41 base subset (single-unit
  `Flipped` flag toggle with multihead/callback/depot checks; whole-train
  front/crashed checks and all-in-depot no-op; unsupported moving reversal
  paths fail explicitly), oracle `reverse-train-post` op (synced), and
  deterministic 12-command flat golden over an engine+wagons consist verified
  by detail `rail_flags`.
- Evidence: `C7 REVERSE OK record=12 map=ok money_ok`;
  `C7_REVERSE_GOLDENS_DETERMINISTIC`; `blood test` -> `passed=60 failed=0`.

### C7 move rail vehicle command increment
- Extended `CmdMoveRailVehicle` whole-chain subset to move non-head tail
  chains and normalize both source and destination heads, added command 39
  dispatch, oracle `move-rail-vehicle-post` (synced), deterministic
  12-command flat golden covering chain attach/tail-split/no-op/errors, and
  c7-verify detail comparison.
- Evidence: `C7 MOVE OK record=12 map=ok money_ok`;
  `C7_MOVE_GOLDENS_DETERMINISTIC`; `blood test` -> `passed=60 failed=0`.

### C7 train refit validation increment
- Added command 36 `CmdRefitVehicle` base validation/no-op path and oracle
  `refit-vehicle-post` op (synced), deterministic 12-command flat `c7_refit`
  golden (zero-cost valid refits, invalid cargo/id/effect errors, free-wagon
  auto-refit, detail unchanged) and c7-verify detail comparison.
- Evidence: `C7 REFIT OK record=12 map=ok money_ok`;
  `C7_REFIT_GOLDENS_DETERMINISTIC`; `blood test` -> `passed=60 failed=0`.

### C7 train start/stop increment
- Added cached-power subset of `GroundVehicle::PowerChanged`
  (`Train::GetPower`/`GetPoweredPartPower`) and command 121
  `CmdStartStopVehicle` base train depot path with stopped/no-power error,
  primary/owner/crashed checks and `VehState::Stopped` toggle; oracle
  `start-stop-vehicle-post`, deterministic 12-command flat golden and
  c7-verify detail comparison.
- Evidence: `C7 START STOP OK record=12 map=ok money_ok`;
  `C7_START_STOP_GOLDENS_DETERMINISTIC`; `blood test` -> `passed=60 failed=0`.

### C7 change service interval increment
- Added `GetServiceIntervalClamped`, default `CompanyServiceInterval` and
  command 47 `CmdChangeServiceInt` base train path, oracle
  `change-service-interval-post` (synced), deterministic 14-command flat
  golden and c7-verify detail comparison.
- Evidence: `C7 SERVICE OK record=14 map=ok money_ok`;
  `C7_SERVICE_GOLDENS_DETERMINISTIC`; `blood test` -> `passed=60 failed=0`.

### C7 train consist cache increment
- Ported base non-GRF `Train::ConsistChanged`, `GroundVehicle::CargoChanged`/
  `PowerChanged`, `Train::UpdateAcceleration`, `Train::MarkDirty` cache
  refresh and cargo-spec climate lookup; added oracle `dump-vehicle-cache`
  (`OTTD-VEHICLE-CACHE 1`, synced/documented), deterministic 7-command flat
  golden and c7-verify full cache-line comparison.
- Evidence: `C7 CACHE OK record=7 map=ok money_ok`;
  `C7_CACHE_GOLDENS_DETERMINISTIC`; `blood test` -> `passed=60 failed=0`.

## Remaining gaps
- Company `avail_railtypes` is initialized to base rail only for the current
  corpus year; `GetCompanyRailTypes` engine availability/date introduction and
  infrastructure rail counters (C12 company finance) remain unported. The
  conversion golden uses the oracle `set-company-avail-railtypes` test setup
  operation to expose all base rail types.
- `CmdBuildSingleRail` water/coast docking (`CheckForDockingTile` and station
  ownership checks) remains unported; water/coast clearing/foundation build was
  exercised by the track golden and slopes 3/12 are covered by the slope
  golden, while one-corner-raised, three-corner-raised, steep, non-level
  bridge/foundation and build-on-slopes-disabled goldens remain to be added.
  `CmdRemoveSingleRail` train/map reservation-train hooks and level-crossing
  barrier/adjacent update hooks remain unported; reservation bits are preserved
  where tested, and no-vehicle barrier updates are no-ops.
- `CmdBuildRoad` crossing update when adding a missing road type to an existing
  crossing (tram/second type) is gated as Malformed; road-side crossing branch
  for `RoadType`/tram variations, `CmdRemoveRoad` crossing long variants,
  bridge/tunnel conversion remain unported.
- `CmdBuildBridge` replacement/upgrade of an existing matching bridge (and
  town-owned bridge speed/rating rules) remains gated; rail bridge/tunnel
  construction currently covers new-build flat/clear/slope-entrance paths,
  tunnel slope excavation, rail conversion and clearing. Tunnel bridge vehicle
  movement checks are covered by train bridge/tunnel goldens in
  `docs/port-notes/trains.md`; south/north town ownership edge rules,
  bridge/tunnel length settings beyond corpus defaults and road/aqueduct
  bridge paths remain partial.
- `CmdBuildRailroadTrack`/`CmdRailTrackHelper` are covered by the flat/coast
  16-command golden but not by obstacle fail-on-obstacle goldens or signaling
  tiles; depots are covered by the 15-command golden; signals are covered by
  the 34-command single-signal and 25-command drag/autofill goldens;
  `CmdConvertRail` station tiles, YAPF/pathfinding, NewGRF railtypes and rail
  UI remain unported. Train build/depot path now covers base single-head
  engine purchase with saved engine availability, wagons, free-wagon
  consists, chain sale, move/reverse/service/start-stop commands and base
  consist caches; multiheads, articulated parts, full refit masks/capacities,
  NewGRF consist callbacks/powered wagons, train movement/orders/tick,
  moving-train reversal, chain validation/order transfer, mass start/stop,
  train save loading fields, YAPF and train/signal interaction remain
  unported (see `docs/port-notes/trains.md`).
- Level-crossing reservation/barrier updates are wired into
  `TryReserveRailTrack`/`UnreserveRailTrack`, rail/road crossing build and
  removal, `TrainCheckIfLineEnds`, `TrainController` leaving a crossing tile
  and `ReverseTrainDirection`; `GetSlopePixelZ_Rail` now includes the road
  tile-type dispatch (`GetSlopePixelZ_Road`) needed for train Z updates on
  crossing tiles. The single-tile crossing movement/barrier golden passes
  (`C7 TRAIN MOVE CROSSING OK record=5 ticks=1000 map=ok money_ok`).
  Multi-track adjacent crossing updates, crossing removal update goldens,
  level-crossing sound playback and dirty-marking UI hooks remain gaps.
