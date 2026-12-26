# Trains, engines and vehicles (C7/C8–C10)

OpenTTD 16.0 sources verified in `vendor/openttd` (commit
`c86acf0b05839aa7b973bef5f8591a60caa8a13a`):

- `src/engine_type.h`, `src/engine_base.h`, `src/engine_func.h`,
  `src/engine.cpp`: `Engine` fields, `EngineInfo`, `RailVehicleInfo`,
  `Engine::IsEnabled`, `Engine::CanCarryCargo`, `Engine::GetCost`,
  `Engine::GetLifeLengthInDays`, `Engine::DetermineCapacity`,
  `IsEngineBuildable`, `GetAllCompatibleRailTypes`.
- `src/economy.cpp`: `GetPrice` (with the `Price`/`PriceBase` tables from
  `src/table/pricebase.h`, extracted to `content/base/prices.txt`).
- `src/vehicle_base.h`, `src/vehicle.cpp`, `src/vehicle_type.h`:
  `Vehicle`, `VehicleType`, `VehState`, `GroundVehicleSubtypeFlags`,
  `VehicleFlag`, `VehiclePool`, `FreeUnitIDGenerator`, `GetFreeUnitNumber`,
  `FreeUnitIDGenerator::UseID`/`ReleaseID`, `Vehicle::ReleaseUnitNumber`.
- `src/ground_vehicle.hpp`, `src/base_consist.h`: ground vehicle subtype and
  common consist flags/fields.
- `src/train.h`, `src/train_cmd.cpp`: `Train`, `VehicleRailFlag`,
  `_vehicle_initial_x_fract`/`_vehicle_initial_y_fract`,
  `CmdBuildRailVehicle`, `CmdBuildRailWagon`, `AddRearEngineToMultiheadedTrain`.
- `src/articulated_vehicles.cpp`: `CountArticulatedParts`,
  `GetCapacityOfArticulatedParts`, `AddArticulatedParts`.
- `src/vehicle_cmd.cpp`: `CmdBuildVehicle`, `CmdRefitVehicle`,
  `RefitVehicle`, `GetRefitCost`/`GetRefitCostFactor`, `CmdSellVehicle`.
- `src/depot_map.h` / `src/rail_map.h`: `IsDepotTile`,
  `GetDepotVehicleType`, `GetRailDepotDirection`, `GetRailType`.
- `src/rail.h`: `HasPowerOnRail(RailTypes, RailType)`.
- `src/saveload/engine_sl.cpp`: `ENGNChunkHandler::Load`,
  `CopyTempEngineData` saved engine fields (`intro_date`, `age`,
  `reliability*`, `duration_phase_*`, `flags`, `company_avail`,
  `company_hidden`).
- `src/saveload/vehicle_sl.cpp`: `VEHSChunkHandler::Load`,
  `SlVehicleCommon`, `SlVehicleEffect` and the train/road/ship/aircraft/
  disaster nested table descriptions.

## Ported in Blood

### Engine state (`engine/engines.blood`)

- `EngineState` runtime subset loaded from `content/base/engines.txt`
  (`EnginesPack`) plus the savegame `ENGN` chunk (`saveload/engine_sl.blood`):
  engine/local IDs and type ranges, rail-vehicle image/type/cost/capacity/
  railtypes/speed/power/weight/running-cost/class fields, road/ship/aircraft
  cost/capacity fields, `EngineInfo` callback/refit/climate/life fields, base
  cargo resolution through the active climate cargo row
  (`resolve_engine_cargo_type` / `get_cargo_type_by_label`), and saved
  availability/runtime fields.
- `is_valid_cargo_type` follows `src/cargo_type.h::IsValidCargoType` exactly
  (`cargo != INVALID_CARGO`), not climate-row membership.
- `engine_is_enabled`, `get_all_compatible_rail_types`, `is_engine_buildable`
  (deity/company `company_avail`, enabled climate, train railtype
  compatibility), `get_price`, `engine_get_cost`, `engine_can_carry_cargo`,
  `engine_life_length_days`.
- `saveload/engine_sl.blood` decodes the `ENGN` table header and scalar
  objects from OTTX saves. It does not replay engine generation RNG; saved
  runtime fields determine availability for loaded corpus games.

### Vehicle base and pool (`engine/vehicle.blood`)

- `Vehicle` runtime subset with constructor defaults matching `Vehicle`/
  `Train` (`tile`/`dest_tile = INVALID_TILE`, `direction = 0xFF`,
  `owner = 0xFF`, `group_id = DEFAULT_GROUP`, invalid stations, zero cargo/
  profit, etc.), pool allocation/reuse, active-vehicle iteration helpers.
- Unit number tracking with `use_unit_id`/`release_unit_id` implementing the
  `FreeUnitIDGenerator` use/release behavior and `get_free_unit_number`
  falling back from the company vehicle limits.
- `apply_save_vehicles` loads the decoded `VEHS` scalar state into the
  runtime pool at the saved sparse indices and marks company vehicle unit
  numbers in use.

### Train construction (`engine/train.blood`)

- `CmdBuildRailVehicle` base single-head engine path: railtype power check,
  depot direction/x/y/z setup (`GetSlopePixelZ` for a rail depot equals
  `GetTileMaxPixelZ`), vehicle allocation, tile/direction/owner/track
  (`Track::Depot`), status/palette flags, sprite/cargo/capacity fields,
  reliability/max_age, service interval/date/build year, `Random()` consumed
  once for `random_bits`, prototype flag, default group, front/engine subtype
  bits.
- `CmdBuildRailWagon` base free-wagon path: railtype compatibility check,
  depot placement, `WAGON|FREE_WAGON` subtype, cargo/capacity/railtypes,
  service date/build year/query sprite, one `Random()` call for `random_bits`
  and default group. Identical free-wagon chains are linked through the
  ported `CmdMoveRailVehicle`/`Vehicle::SetNext`/`RemoveFromConsist`/
  `InsertInConsist`/`NormaliseSubtypes` subset, and `NormalizeTrainVehInDepot`
  attaches free chains when an engine is built with `use_free_vehicles`.
  The runtime tracks `TrackBits{Track::Depot}` (`0x80`) exactly.
- `CmdBuildVehicle` rail-depot path: depot and ownership checks, engine
  buildability/error ID, cargo validation, expense cost, default-cargo
  validity, refitting detection, vehicle pool capacity/unit-number checks,
  temporary purchase/refit/rollback subflags (including saved/restored random
  seeds), cost accounting, unit-number/value assignment, unit-ID use, and
  explicit failure for unsupported wagon/multihead/articulated/NewGRF
  callbacks.
- `CmdRefitVehicle`/`RefitVehicle` subset for a base engine with
  `CanCarryCargo() == false` (returns zero cost and leaves cargo unchanged,
  matching engine 0 PASS capacity 0 in the golden). Capacity-changing base
  refits fail explicitly until the full refit/capacity increment.
- Temporary single-engine `CmdSellVehicle` rollback deletes the temporary
  vehicle and releases its unit number.
- `CmdSellVehicle` command 35 rail depot path for base singlehead engines and
  wagons, including linked chains: vehicle lookup and buildable-type check,
  ownership, crashed and stopped-in-depot checks, `ArrangeTrains`-equivalent
  split via whole-chain or single-vehicle `RemoveFromConsist`, whole-chain
  refund/single-part refund (`-value` each, NewVehicles), `NormaliseSubtypes`
  on the remaining head, unit/config transfer to a new front engine,
  `NormaliseTrainHead`, chain deletion with unit-number release, and
  `sell_chain`/`backup_order` behavior. Multiheaded/articulated parts,
  implicit destination moves and order backup remain gated/gaps.

### Reverse direction (`CmdReverseTrainDirection`)

- `cmd_reverse_train_direction` command 41 base subset: train lookup
  (`VehicleType::Train` check), ownership, single-unit path rejecting
  multiheaded/callback-articulated engines and requiring the chain stopped in
  a depot, toggling `VehicleRailFlag::Flipped` on the selected vehicle;
  whole-train path checking primary/front engine, crashed state, clearing
  speed and preserving state when the whole train is inside a depot
  (`IsWholeTrainInsideDepot` early return), with unsupported moving/partial
  reversal paths failing explicitly.

### Move rail vehicle (`CmdMoveRailVehicle` command 39)

- `cmd_move_rail_vehicle_command` command 39 wrapper plus expanded
  `CmdMoveRailVehicle` whole-chain subset: source/destination train/owner/
  crashed checks, same-head no-op, both-chain depot-stopped checks, moving
  either a whole source chain or a non-head tail chain (`move_chain=true`),
  `RemoveFromConsist`/`InsertInConsist`, subtype/head normalization of both
  remaining source and destination chains. Implicit destination search,
  single-vehicle moves (`move_chain=false`), multihead/articulated moves and
  chain length/limit validation remain gated gaps.

### Refit vehicle (`CmdRefitVehicle` command 36)

- `cmd_refit_vehicle` base train subset: buildable/ownership checks, free-wagon
  vs depot-stopped validation, crashed check, cargo `< NUM_CARGO` validation,
  and the `RefitVehicle` chain loop. Base content engine masks are empty in
  `content/base/engines.txt`; on the available corpus trains this makes valid
  refits zero-cost no-ops (verified by oracle), and any non-empty engine refit
  mask is gated until `CalculateRefitMasks`/default refit-mask initialization
  and capacity re-fitting are ported.

### Start/stop vehicle (`CmdStartStopVehicle` command 121)

- `train_update_power_cache` ports the `GroundVehicle::PowerChanged` cached
  power subset (`Train::GetPower`/`GetPoweredPartPower`, railtype power
  check, multihead half power, zero-power Stopped flag); called at engine/
  wagon creation and `NormaliseTrainHead`/move/sell chain updates.
- `cmd_start_stop_vehicle` command 121 base train subset: buildable/primary/
  ownership/crashed checks, `STR_ERROR_TRAIN_START_NO_POWER` when stopped
  with zero cached power, and `Stopped` status bit toggle on execute. NewGRF
  start/stop callbacks and mass start/stop remain gaps.

### Change service interval (`CmdChangeServiceInt` command 47)

- Ported `GetServiceIntervalClamped` (percent 5..90, calendar days 30..800),
  `CompanyServiceInterval` default table and `cmd_change_service_interval`
  command 47 base train path: primary/owner checks, custom interval
  validation vs clamp, non-custom reset to company default interval/percent,
  and `service_interval` plus `ServiceIntervalIsCustom`/
  `ServiceIntervalIsPercent` vehicle flag bits on execute.

### Consist caches (`ConsistChanged`/`CargoChanged`/`PowerChanged`)

- Ported the base non-GRF train consist cache subset:
  `Train::ConsistChanged` (first_engine/railtypes update, capacity via
  `Engine::DetermineCapacity`, vehicle length from shorten factor, consist
  max speed, compatible railtypes, powered-wagon clear), `GroundVehicle::
  CargoChanged` (vehicle/cargo weights, slope resistance, axle resistance),
  `GroundVehicle::PowerChanged` (power, max tractive effort, air drag, max
  track speed), `Train::UpdateAcceleration` and `Train::MarkDirty` cache +
  acceleration refresh on chain moves. `cargo_spec_index` maps active climate
  cargo rows to `CargoSpecData` for multipliers and weights.
- Oracle instrumentation adds `dump-vehicle-cache` (`OTTD-VEHICLE-CACHE 1`,
  synced and documented), recording power/max_te/weight/axle/slope/air_drag/
  total_length/veh_length/max_speed/max_track_speed/acceleration/first_engine/
  cargo_cap/refit_cap/railtypes/compatible/rail_flags.

## Verification

`oracle/scripts/make_c7_train_build_golden.sh` builds a deterministic
12-command flat.sav record:

1. `CmdBuildTrainDepot` at tile 1492 (cost 540).
2. Three successful builds of engine 0 (`PASS`, capacity 0) with default/
   explicit cargo values.
3. Unavailable engine IDs 2, 1, 116 (road range) and 65535
   (`STR_ERROR_RAIL_VEHICLE_NOT_AVAILABLE` = 4245).
4. Refit request to cargo 1 (engine cannot carry cargo; refit succeeds at
   zero extra cost and leaves cargo type 0).
5. Explicit default cargo 0 build.
6. Invalid depot tile 2490 (`CMD_ERROR`) and invalid cargo 254 (`CMD_ERROR`).

The script uses `cmd set-interactive-random 0x12345678` so the oracle
`dump-state` snapshot (including its `irng` line and hash) is deterministic;
`set-interactive-random` is a test-setup oracle injection op that only sets
`_interactive_random`, preserving game RNG/command semantics. Goldens are
`oracle/golden/c7_train_build.{record}`, `*_before/after.{c4settings,
cmdstate,mapchecksum,state}`. Running the script twice produces identical
hashes.

`oracle/scripts/make_c7_train_sell_golden.sh` generates a second
deterministic 12-command flat.sav record covering successful single-engine
sales (`-value` refund, `sell_chain`/`backup_order` flag variants), repeated
sale of the freed ID (`CMD_ERROR`), out-of-range vehicle ID and effect-vehicle
ID errors, pool-slot reuse on rebuild, unit-number release/reuse, and final
money/vehicle state.

`oracle/scripts/make_c7_wagon_build_golden.sh` generates a deterministic
11-command flat.sav record for base wagons: engine 0 + wagon 27 (cost 1447,
PASS capacity 40) + wagon 28 (cost 1335, MAIL capacity 30), unavailable wagon
38, engine and wagon sale refunds/errors, rebuilding reused slots, rebuilt
engine 0 + wagon 27, and invalid cargo 254 error. Final state verifies both
free wagons' cargo types/capacities.

`oracle/scripts/make_c7_wagon_consist_golden.sh` generates a deterministic
7-command flat.sav consist golden: engine 0, three wagon-27s linked into a
free chain, wagon 28 as a separate chain, then a second engine 0 built with
`use_free=1` normalizing both free chains after it (engine 9 -> wagon8 ->
wagon5 -> wagon6 -> wagon7; engine4 standalone). Oracle `dump-vehicle-detail`
(`OTTD-VEHICLES 1`) records every scalar, `TrackBits::Depot`, random bits,
subtype, value, and next/prev/first/last chain links; `tools/c7-verify`
compares the complete detail list before and after.

`oracle/scripts/make_c7_consist_sell_golden.sh` generates a deterministic
10-command flat consist-sale golden using the same engine+forked free-wagon
consist: sell the engine head without chain (leaving the wagon chain as free
wagons), sell a middle wagon, then sell the remaining chain head with
`sell_chain=1`. Mid-run `dump-vehicle-detail` snapshots verify both
intermediate chains and final deletion/refunds.

`oracle/scripts/make_c7_reverse_golden.sh` generates a deterministic
12-command flat.sav reverse-direction golden over an engine+forked free-wagon
consist: toggles `Flipped` on the engine and wagons (detail `rail_flags` 16),
toggles the engine back, verifies whole-train depot reversal is a no-op, and
checks invalid/effect IDs (`CMD_ERROR`).

`oracle/scripts/make_c7_move_golden.sh` generates a deterministic 12-command
flat.sav move-chain golden: two engines, a two-wagon chain and a separate
wagon; attach chain after engine4; attach separate wagon after engine5; move
tail subchain 6->7 from engine4 after engine5 producing
engine5->wagon6->wagon7->wagon8; same-chain no-op; invalid dest/src errors.

`oracle/scripts/make_c7_refit_golden.sh` generates a deterministic 12-command
flat.sav refit-validation golden: wagon/engine refits to different/default
cargo (zero cost, no state/cargo change), `only_this=0`, invalid cargo 64,
invalid vehicle id and effect id errors, and `auto_refit=1` on a free wagon.

`oracle/scripts/make_c7_start_stop_golden.sh` generates a deterministic
12-command flat.sav start/stop golden over engine4 plus engine7+wagons5/6:
start/stop engine7 twice, start/stop engine4, free-wagon/out-of-range/effect
error cases, and `evaluate_cb=0` toggle, verifying final `vehstatus` bits.

`oracle/scripts/make_c7_service_golden.sh` generates a deterministic
14-command flat.sav service-interval golden: custom days/percent values,
min/max percent boundaries, invalid low/high clamp errors, custom reset to
company 150-day default, second engine custom interval, free-wagon and
invalid-ID errors, checking final `service_interval`/`vehicle_flags`.

`oracle/scripts/make_c7_cache_golden.sh` generates a deterministic 7-command
flat.sav consist-cache golden: standalone engine4, two-wagon free chain
(5->6, leaving stale head caches on 5), separate wagon7, engine8 with
`use_free=1` attaching both chains (8->7->5->6), and free wagon29. The cache
snapshot verifies every cache field for engine, wagon-chain head, attached
middle wagons and free wagon.

`oracle/scripts/make_c7_train_move_golden.sh` generates a deterministic
4-command flat.sav train movement golden (depot build, 20-tile straight rail
line 1491..1472 with sloped terrain, engine build and start). It snapshots
motion/detail/cache/map/RNG/money at 0, 20, 40, 100 and 200 `vehicle-ticks`
(calling `CallVehicleTicks()` after incrementing `TimerGameTick::counter`).
The port covers `Train::Tick`, `TrainLocoHandler` (twice per tick),
`Train::UpdateSpeed`, Realistic `GroundVehicle::GetAcceleration`,
`GetCurrentMaxSpeed`, `TrainController` on plain rail/depot tiles,
`CheckTrainStayInDepot`, `VehicleServiceInDepot`, `TrainCheckIfLineEnds`
non-line-end path, `CheckNextTrainTile`, `CFollowTrackRail` plain-rail
subset, `ChooseTrainTrack` single-track quick path, reservation/clear paths,
`VehicleEnterTile_Rail` depot-leave coordinates, slope pixel Z/foundations,
`GetAdvanceSpeed/GetAdvanceDistance`, `CalcNextVehicleOffset` and the train
subsystem part of `CallVehicleTicks` (motion counter, cargo aging, tick
counters) plus curve-speed/tilt/cargo-age caches in `ConsistChanged`.

`oracle/scripts/make_c7_train_move_wagon_golden.sh` extends that golden to a
linked wagon consist (`27`->`27` free chain attached to engine `4` via
`use_free=1`, chain `4->5->6`) with checkpoints 0/40/100/200, verifying
multi-unit depot-leave, per-wagon motion and curve/cargo caches.

`oracle/scripts/make_c7_train_move_reverse_golden.sh` exercises single-engine
line-end slowdown, reversal, backup into the depot and re-entry/restart over
checkpoints 0/40/60/80/90/120/150/160/180/200, covering
`TrainApproachingLineEnd`, `ReverseTrainDirection`, `UpdateStatusAfterSwap`,
`ReverseTrainSwapVehicles`/`AdvanceWagons*` single-unit paths, reservation
release and depot re-entry. `make_c7_train_move_reverse_wagon_golden.sh`
covers whole-consist flip reversal at the line end (engine plus two wagons)
and checks 0/100/160/180/190/200.

`oracle/scripts/make_c7_train_move_signal_golden.sh` builds a block signal at
tile 1490 on the straight line and checks 0/40/80/90/100/110/120/150/200 as
the train traverses the signal segment, verifying map signal states and
train state through the conventional `UpdateSignalsOnSegment` /
`ExploreSegment` / `UpdateSignalsAroundSegment` implementation.
`make_c7_train_move_signal_red_golden.sh` starts a second train at frame 101
so it encounters the occupied block signal red, stops, and is compared at
tick 300 (including map state and both trains' motion/detail).

`oracle/scripts/make_c7_train_move_curve_golden.sh` exercises a curved
route (X straight -> LOWER curve -> Y -> UPPER curve -> X straight) with
checkpoints 0/100/200/300/400/500/600, verifying `ChooseTrainTrack` quick
single-track pathing, `VehicleEnterTileCoordinates`, direction changes,
line-end slowdown/reversal and return through the curves.

`oracle/scripts/make_c7_train_move_bridge_golden.sh` exercises a straight
rail-bridge route (depot 2620 -> rails -> bridge 2616..2612 -> rails ->
line end) with checkpoints every 100 ticks through tick 1200, verifying
bridge wormhole entry/exit, bridge speed limiting, line-end reversal,
return crossing and depot return.

`oracle/scripts/make_c7_train_move_tunnel_golden.sh` exercises flat.sav's
natural 5-tile inclined tunnel pair (4134->4140, depot 4132 exiting east)
with checkpoints every 100 ticks through tick 1200, verifying tunnel ramp
entry, visibility-frame hiding, wormhole traversal, exit, line-end
reversal, return tunnel traversal and depot return.

The tunnel/bridge movement layer ports `GetSlopePixelZ_TunnelBridge`,
`GetTileTrackStatus_TunnelBridge`, rail tunnel/bridge reservations,
`TunnelBridgeIsFree`, `PrepareToEnterBridge`,
`VehicleEnterTile_TunnelBridge` (train subset), `Train::GetCurrentMaxSpeed`
bridge speed clamp, `TrainController` wormhole traversal,
`UpdateStatusAfterSwap` wormhole handling, `ClearPathReservation` and
`FreeTrainTrackReservation` tunnel/bridge branches, wormhole collision
scanning and TunnelBridge signal segment exploration. Both bridge and
inclined-tunnel entry/exit are covered by deterministic movement goldens.

`tools/c7-verify` now loads `content/base/cargoes.txt`,
`content/base/engines.txt`, save `ENGN` and `VEHS`, and replays commands
0/1/2/3/4/5/7/8/9/13/15/26/34/35/36/39/41/47/114/115/121. For `c7_train_build`,
`c7_train_sell` and `c7_wagon_build` it compares the complete oracle
`OTTD-STATE 1` vehicle list before and after replay
(index/type/tile/dest/speed/dir/owner/cargo_type/cargo/cargo_cap/profit);
for `c7_wagon_consist`, `c7_consist_sell`, `c7_reverse`, `c7_move`,
`c7_refit`, `c7_start_stop` and `c7_service` it compares the full
`OTTD-VEHICLES 1` detail list (plus mid-run consist snapshots for sale);
for `c7_cache` it compares every `OTTD-VEHICLE-CACHE 1` line.
For `c7_train_move` it replays the 4 build/start commands, compares train
detail/cache/motion (filtering oracle visual-effect vehicle lines),
map checksum, RNG/tick and money at checkpoints 0/20/40/100/200 after running
`engine.vehicle_ticks` 20, 20, 60 and 100 times.
Both also check command test/exec costs, errors, company, RNG, map checksum
and money.

Evidence:

```
/tmp/c7_verify /workspace/openttd-blood
C7 RAIL BUILD OK record=5 map=ok money_ok
...
C7 RAIL TUNNEL BRIDGE OK record=12 map=ok money_ok
C7 TRAIN BUILD OK record=12 map=ok money_ok
C7 TRAIN SELL OK record=12 map=ok money_ok
C7 WAGON BUILD OK record=11 map=ok money_ok
C7 WAGON CONSIST OK record=7 map=ok money_ok
C7 CONSIST SELL OK record=10 map=ok money_ok
C7 REVERSE OK record=12 map=ok money_ok
C7 MOVE OK record=12 map=ok money_ok
C7 REFIT OK record=12 map=ok money_ok
C7 START STOP OK record=12 map=ok money_ok
C7 SERVICE OK record=14 map=ok money_ok
C7 CACHE OK record=7 map=ok money_ok
C7 TRAIN MOVE OK record=4 ticks=200 map=ok money_ok
C7 TRAIN MOVE WAGON OK record=6 ticks=200 map=ok money_ok
C7 TRAIN MOVE REVERSE OK record=4 ticks=200 map=ok money_ok
C7 TRAIN MOVE REVERSE WAGON OK record=6 ticks=200 map=ok money_ok
C7 TRAIN MOVE SIGNAL OK record=5 ticks=200 map=ok money_ok
C7 TRAIN MOVE SIGNAL RED OK record=7 ticks=300 map=ok money_ok
C7 TRAIN MOVE CURVE OK record=15 ticks=600 map=ok money_ok
C7 TRAIN MOVE BRIDGE OK record=11 ticks=1200 map=ok money_ok
C7 TRAIN MOVE TUNNEL OK record=9 ticks=1200 map=ok money_ok
C7 TRAIN MOVE CROSSING OK record=5 ticks=1000 map=ok money_ok
```

## Remaining gaps

- Full engine startup (`StartupOneEngine`/`StartupEngines` generation RNG
  aging/reliability assignment) and date-driven railtype/engine availability
  recomputation are not ported; loaded corpus saves use saved `ENGN` fields
  and base content, and company railtype availability uses the existing
  base-rail default/test setup.
- `RailVehicleInfo` NewGRF property callbacks, engine GRF cost/refit
  multipliers, `Company`/infrastructure wiring and non-base railtype
  max-track-speed tables are not yet ported (base railtype entries are 0).
- Multihead (`RAILVEH_MULTIHEAD`), articulated parts
  (`AddArticulatedParts`/`CountArticulatedParts` callback paths),
  `GetCapacityOfArticulatedParts`, `ConsistChanged` NewGRF callbacks/property
  overrides, wagon override/powered-wagon status, tilt/curve-speed caches,
  `UpdateTrainGroupID`, `CheckConsistencyOfArticulatedVehicle`,
  `UpdatePosition` tile hash, `TestVehicleBuildProbability` NewGRF callback
  paths and `OrderBackup`/group statistics hooks are not ported (unsupported
  paths fail explicitly or are documented gaps).
- `CmdMoveRailVehicle` is ported for moving whole non-multihead chains
  (`move_chain=true`, whole chain or tail subchain) between two chains,
  including command 39 dispatch; implicit destination search
  (`FindGoodVehiclePos`), single-vehicle moves (`move_chain=false`),
  multihead/articulated moves, max train length validation and drag UI remain
  not yet ported.
- `CmdReverseTrainDirection` whole-train reversal outside an all-in-depot
  train (moving reversal/backing up, `Reversing` flag, crossing updates,
  reservations, pathfinding) and multiheaded/articulated single-unit reversal
  are not ported; only the depot no-op whole-train branch and single-unit
  `Flipped` flag toggle are covered.
- Linked base engine/wagon sale supports whole-chain deletion and
  single-part detachment, but multiple front-engine order/shared transfer,
  order backup, chain validation (`CheckTrainAttachment` max length),
  group/infrastructure stats hooks and multiheaded/articulated sale remain
  gaps; the new-front-engine config-transfer branch is implemented for the
  modeled fields but not yet covered by an oracle golden.
- Full `CmdRefitVehicle`/`RefitVehicle` capacity/refit-mask handling,
  `CalculateRefitMasks`/default refit-mask initialization, cargo-class/multiplier
  capacity updates, aircraft mail capacity and refit costs beyond base
  `EngineInfo.refit_cost` are not ported. Only the base zero-refit-mask
  validation/no-op path is verified.
- `VEHS` loader decodes header/common/effect scalar fields and skips nested
  arrays/order/name strings; cargo packet references, cargo counts for
  non-effect vehicles, train chain `next`/`previous` links, orders,
  equations/consist caches and all non-effect runtime fields are not yet
  verified against saved train-containing corpus saves.
- General `CmdSellVehicle` chains, wagons and multiheaded engine sales,
  `CmdSellRailWagon` head/unit-number transfer, order backup and
  infrastructure/train statistics hooks are not ported; only a single
  free-standing engine in a depot is sold.
- Company-specific service interval settings/group application, wallclock
  minute intervals, vehicle group change propagation and NewGRF callbacks for
  service intervals are not ported; only the base train vehicle path with
  default company settings is covered.
- Vehicle movement/tick parity now covers depot exit onto straight plain
  rail (sloped pixel Z/foundation and reservations), linked-freight-wagon
  consists, line-end slowdown/flip reversal and depot re-entry, conventional
  block-signal segment updates and red-signal stopping with a second train
  (via frame-timed command replay), rail bridge and inclined-tunnel traversal,
  and level-crossing entry/pass/barrier-release on a single-tile crossing
  with reservation/barred update hooks, plus a 600-tick block/entry/exit/combo
  presignal-chain pass/reverse golden sampled every 10 ticks. Still missing:
  `TrainController` invalid-rail handling, red-signal
  reverse-at-signal/wait-oneway/twoway force-proceed branches,
  exit/combo/PBS train-state semantics beyond the conventional presignal
  subset, junctions/YAPF path selection (`ChooseTrainTrack`
  multi-track/force-reservation and `ExtendTrainReservation`), multi-track
  adjacent level-crossing update goldens and crossing sound/UI hooks,
  station/waypoint entry and orders/loading, collision/crash effects, train
  visual effects (`ShowVisualEffect` creates oracle effect vehicles) and
  breakdowns, train stats/finance, NewGRF vehicle callbacks, UI/rendering and
  audio for trains are future increments.
