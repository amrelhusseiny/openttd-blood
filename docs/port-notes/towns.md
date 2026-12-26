# Towns (C5)

Pinned OpenTTD 16.0 sources verified in `vendor/openttd`:

- `src/town.h`, `src/town_type.h` (`Town`, `TownCache`, `TownID`, `TownFlags`,
  ratings/acceptance fields)
- `src/town_cmd.cpp::GetHouseNorthPart`, `RebuildTownCaches` support
- `src/saveload/town_sl.cpp::CITYChunkHandler`, `_town_desc`,
  `RebuildTownCaches`
- `src/saveload/saveload.cpp::SlTableHeader`, `SlIterateArray`,
  `SlReadSimpleGamma`, big-endian value conversion
- `src/town_map.h::GetTownIndex`, `GetCleanHouseType`, `IsHouseCompleted`
- `src/house.h::HouseSpec` population/building flags (via extracted
  `content/base/houses.txt`)

## Ported in Blood

- `saveload/town_sl.blood`: `read_save_towns` walks the OTTX chunk stream,
  locates `CITY`, parses the table header through the first Struct/StructList
  field, iterates each town object by object length and decodes the top-level
  fields before nested struct lists: `xy`, name generator fields, `name`,
  `flags`, `statues`, `have_ratings`, `ratings[]`, `unwanted[]`, `goal[]`,
  `text`, growth counters/rate, funding months, exclusivity fields,
  `larger_town`, `layout`, `valid_history`. Nested supplied/accepted/received
  histories and the acceptance matrix/psa_list are skipped by length.
- `engine/town.blood`: `Town` fields (including top-level rating/acceptance
  arrays and name/text), `Town.new`, accessors, and `rebuild_town_caches`
  (reset cached population/houses; iterate House tiles; add
  `HouseSpec.population` for completed houses; count north tiles using the
  C++ `GetHouseNorthPart` multi-tile tests).
- `engine/map.blood`: `get_town_index`, `get_clean_house_type`,
  `is_house_completed`.
- Oracle instrumentation `dump-town-state PATH` writes `OTTD-TOWNSTATE 1`
  (one `town` line per town with all decoded scalar/top-level array fields).
  `oracle/scripts/make_c5_golden.sh` generates `oracle/golden/c5_towns_<save>.txt`
  for all 11 corpus saves.
- `tools/c5-verify`: loads all 11 corpus saves, decodes towns, rebuilds caches
  against the saved map and compares every decoded field (name, ratings,
  unwanted, goal, growth/exclusivity/layout fields, name generator, cache
  population/houses) against the `OTTD-TOWNSTATE 1` goldens.

Evidence:

```
/tmp/c5_verify /workspace/openttd-blood
C5 TOWNS OK temperate towns=5
...
C5 TOWNS OK aircraft towns=5
C5 LOAD OK saves=11 towns=64
```

The verifier compares all decoded fields plus rebuilt `population`/`houses`
against `oracle/golden/c5_towns_<save>.txt` for all 11 saves.

## C5 house clearing increment

- `engine/town.blood` ports `src/town_cmd.cpp::GetHouseNorthPart`,
  `ClearTownHouse`, `DoClearTownHouseHelper` map-state portion,
  `ClearTile_Town`, `ChangeTownRating` (persistent rating/have_ratings path)
  and `src/newgrf_house.cpp::CanDeleteHouse` base/AI-protected/player-protected
  behavior; `engine/terrain.blood` dispatches `TILE_HOUSE` clear tiles.
- `engine/command.blood` stores decoded `towns` and parsed `HouseSpec`
  `houses` in `CommandState` with setters/getters for town fields.
- `engine/map.blood` adds `is_house_player_protected`;
  `engine/economy.blood` adds `PRICE_CLEAR_HOUSE`.
- `oracle/scripts/make_c5_house_golden.sh` records four clear commands on
  flat.sav: complete single-tile church (flag/rating/population/house
  update), rating-refused 2x2 stadium sub-tile, successful town1 2x2 stadium
  cleared via its south-east sub-tile, and incomplete house (house count down
  without population subtraction). Goldens:
  `c5_house.{record,before/after.map,before/after.townstate,before/after.c4settings}`.
- `tools/c4-verify` (`verify_house_clear`) replays the record and checks all
  command costs/errors, full map, RNG, tick, company money/limits and every
  town's flags/have_ratings/rating0/population/houses.
- Evidence: `C5 HOUSE OK record=4 map_tiles=16384 towns=8 rng=109102511,3162215359 money=98033`;
  `C4 OK ... house_clear=4`.

## C5 town growth state and deity commands increment

- `engine/town.blood` ports `src/town.h::TownTicksToGameTicks`,
  `src/town_cmd.cpp::UpdateTownGrowCounter`, `GetNormalGrowthRate`,
  `UpdateTownGrowthRate`, `UpdateTownGrowth`, `FindFirstCargoWithTownAcceptanceEffect`,
  `CmdTownCargoGoal` and `CmdTownGrowthRate`; `engine/command.blood` dispatches
  command 76/77 and carries `CargoesPack`; `engine/content_tables.blood`
  provides `CargoesPack.empty`; `TerrainSettings` holds
  `town_growth_rate`/`town_council_tolerance`/town road flags with corpus
  config defaults.
- `FindFirstCargoWithTownAcceptanceEffect` resolves active cargoes from the
  selected landscape's climate row in `content/base/cargoes.txt`, matching
  temperate lacking Food/Water effects.
- Oracle injection adds `town-cargo-goal-post` and
  `town-growth-rate-post` (temporarily switching to `OWNER_DEITY` like the
  command API). `oracle/scripts/make_c5_towncmd_golden.sh` records 9 commands
  covering valid goals, goal clearing, invalid effect/town errors, Food
  absence in temperate, custom growth rates, `TOWN_GROWTH_RATE_NONE`, custom
  reset, RNG-consuming normal growth update and invalid town error.
- `tools/c4-verify` (`verify_town_cmds`) replays the record and checks all
  costs/errors, RNG, company money/limits, full map, and every town's
  flags/growth_rate/grow_counter/goal array/population/houses.
- Evidence: `C5 TOWNCMD OK record=9 map_tiles=16384 towns=8 rng=532884953,1895541926`;
  `C4 OK ... town_cmds=9`.

## C5 town rating command increment

- Ported `src/town_cmd.cpp::CmdTownRating` (deity-only, company validity,
  `RATING_MINIMUM`/`RATING_MAXIMUM` clamping, signed int16 raw storage) with
  command 78 dispatch and `CommandArgs.TownRating`.
- Oracle injection `town-rating-post` records success/clamp/error paths:
  rating 200, clamp high 1000, clamp low -1000, invalid town, invalid company,
  final rating 300. `oracle/scripts/make_c5_townrating_golden.sh` emits
  `c5_townrating.{record,before/after.townstate,after.map,before/after.c4settings}`.
- `tools/c4-verify::verify_town_rating` replays all six commands and checks
  costs/errors, RNG, full map and town rating/cache fields.
- Evidence: `C5 TOWNRATING OK record=6 map_tiles=16384 towns=8 rating0=300`;
  `C4 OK ... town_rating=6`.

## C5 TownTickHandler decrement increment (GrowTown pending)

- Ported `src/town_cmd.cpp::OnTick_Town` and the `TownTickHandler`
  non-decrement/grow-counter decrement path in `engine/town.blood`. The
  growth-attempt branch calls `grow_town`, which currently fails explicitly
  as unported (`GrowTown`/`BuildRoad`/house placement remain the next C5 work).
- Added oracle `town-ticks N` (increments `TimerGameTick::counter` and calls
  `OnTick_Town()`) and `make_c5_towntick_golden.sh`: sets town 3 custom growth
  rate 8000 (producing grow_counter 2 and IsGrowing flag), then runs one town
  tick so grow_counter decrements to 1 without invoking GrowTown.
- `tools/c4-verify::verify_town_tick` replays the growth-rate command and tick,
  checking costs/errors, tick, RNG, full map and all town
  flags/growth_rate/grow_counter/population/houses.
- Evidence: `C5 TOWNTICK OK ticks=1 map_tiles=16384 towns=8 ctr1=1 rng=109102511,3162215359`;
  `C4 OK ... town_tick=1`.

## C5 BuildRoad flat growth-path increment

- `engine/road.blood` adds `CmdBuildRoad` for the flat `TILE_CLEAR` and
  normal `TILE_ROAD` growth path (`Auto`/`NoWater`/`Execute`, landscape clear,
  road slope flat check, road-bit cost, `MakeRoadNormal`, road-bit extension,
  owner/town handling and already-built/invalid-bit errors). Tram/crossing/
  station/tunnel/bridge/older-road/depot/slope/foundation branches and
  town-zone `OWNER_DEITY` radius checks remain unported.
- `engine/command.blood` dispatches command 26 with `CommandArgs.BuildRoad`;
  `src/road_func.h::RoadBuildCost` is modeled with `PRICE_BUILD_ROAD`.
- `oracle/scripts/make_c5_road_golden.sh` records five `build-road` commands
  on flat.sav: build two-bit road on clear grass, extend with one bit, repeat
  already-built error, extend existing town road, invalid zero-bits error.
  Goldens: `c5_road.record`, `c5_road_after.map`,
  `c5_road_before/after.c4settings`.
- `tools/c4-verify::verify_build_road` replays the record and verifies all
  costs/errors, RNG, company money, and full final map.
- Evidence: `C5 ROAD OK record=5 map_tiles=16384 rng=109102511,3162215359 money=99701`;
  `C4 OK ... road=5`.

## C5 GrowTown road-growth increment

- `engine/town_growth.blood` ports the flat `Original`-layout road growth
  path from `src/town_cmd.cpp`/`src/road.cpp`: `CleanUpRoadBits`,
  `IsNeighbourRoadTile`, `IsRoadAllowedHere` (flat subset), `LevelTownLand`
  flat no-op, `TownCanGrowRoad`, `CanFollowRoad`,
  `GrowTownWithBridge`/`Tunnel` flat early-return checks, `GrowTownWithRoad`,
  `GrowTownInTile`, `GrowTownAtRoad` and `GrowTown` plus the no-road
  fallback using `GenRandomRoadBits`. `grow_town` in `engine/town.blood` now
  invokes this implementation.
- `oracle/scripts/make_c5_towngrow_golden.sh` sets town 0 custom growth rate
  1 and runs one tick, producing a town-owned road at tile 13598 (map change)
  with no town cache change. `tools/c4-verify::verify_town_grow` replays the
  command and tick, checking command cost/error, RNG, full map and town state.
- Evidence: `C5 TOWNGROW OK ticks=1 map_tiles=16384 towns=8 rng=321376746,3753424838`;
  `C4 OK ... towngrow=1`.
- Remaining: town house selection/placement (`TryBuildTownHouse`,
  `CheckTownBuild2x2House`, `BuildTownHouse`, `MakeTownHouse`, radius-group
  and house-zone caches), non-flat slope/foundation paths, bridge/tunnel build
  calls, non-Original layouts, road types other than road type 0, and tile
  owner checks on foreign town roads.

## C5 town house placement increment

- `engine/town_growth.blood` now ports the normal-growth house placement
  path: `TownLayoutAllowsHouseHere`, `TownLayoutAllows2x2HouseHere`,
  `RoadTypesAllowHouseHere`, `CanBuildHouseHere`, `CheckBuildHouseSameZ`,
  `CheckFree2x2Area`, `CheckTownBuild2House`, `CheckTownBuild2x2House`,
  `GetTownRadiusGroup`, `TryBuildTownHouse`, `BuildTownHouse`,
  `MakeTownHouse`, `ClearMakeHouseTile`, `MakeHouseTile`.
- `engine/town.blood` adds `Town.squared_town_zone_radius` and
  `UpdateTownRadius` (ported table and >=88-house fallback), invoked when
  rebuilding town caches after load and after house construction.
  `CommandState` tracks `year` (default 1950) for house min/max year checks.
- `oracle/scripts/make_c5_towngrow_house_golden.sh` records growth rate setup
  and thirty town ticks; this builds multiple roads (clearing tree tiles),
  places several houses (including houses on former tree and water-coast
  tiles), updates town houses/population, and exercises building-count/radius
  updates across repeated growth attempts. `tools/c4-verify::verify_town_grow_house`
  replays and verifies command cost/error, RNG, full map and town state.
- `IsRoadAllowedHere` now ports the non-flat slope branch (desired/complement
  slope checks, Chance16 RNG ordering, nested TerraformLand execution).
- Evidence: `C5 TOWNGROW_HOUSE OK ticks=30 map_tiles=16384 towns=8 rng=1233006010,1403095535`;
  `C4 OK ... towngrow_house=1`.
- Town building ID counts are tracked in `Town.building_id_count`:
  `InitializeBuildingCounts` sizing is done in `RebuildTownCaches`,
  `IncreaseBuildingCount` runs for every placed house tile, and
  `DecreaseBuildingCount` runs in `DoClearTownHouseHelper`; house selection now
  skips an ID at the 65535 cap (base house specs all have `HOUSE_NO_CLASS`).
- Remaining: NewGRF house override/callback/HIDS handling, class-mapping counts
  and construction timing,
  town zone radius tests beyond the exercised town/period, non-flat slopes,
  bridge/tunnel growth, other layouts/road types and vehicle/station feedback.

## C5 60-tick town growth increment

- `engine/road.blood` ports `GetRoadFoundation`, the `_invalid_tileh_slopes_road`
  tables and `CheckRoadSlope`, and reworks `CmdBuildRoad` to use them for
  Clear/Trees/Normal-road tiles: slope-compatible straight/leveled roads,
  foundation cost charging, road-bit autocompletion, existing-road bit
  extension, and road type/owner/town updates on execute. `PRICE_BUILD_FOUNDATION`
  (57) is added to `engine/economy.blood`.
- `engine/town_growth.blood` completes the `CleanUpRoadBits` connectivity
  subset (water coast tiles count as connective; non-normal road/station/tunnel
  bit matching via mirrored road bits), extends `GrowTownWithBridge` with the
  non-flat slope/water loop and population-capped length (5..11), and guards
  `GrowTownWithTunnel` to the inclined-slope direction check.
- `oracle/scripts/make_c5_towngrow_house_golden.sh` now records 60 town ticks;
  the run builds roads on sloped ground and coastal stubs, places houses,
  updates town counts and reaches road-bit extension on an existing coastal
  junction. `tools/c4-verify::verify_town_grow_house` verifies the full map,
  town state, RNG and injected command outcome.
- Evidence: `C5 TOWNGROW_HOUSE OK ticks=60 map_tiles=16384 towns=8 rng=2767079266,1677582334`;
  `C4 OK record=38 ... towngrow_house=1`.
- `engine/town_growth.blood` ports `TerraformTownTile`/`LevelTownLand`
  (test-cost threshold, up-then-down TerraformLand execution) and
  `engine/terrain.blood` dispatches `TILE_HOUSE` terraforming through
  `TerraformTile_Town` (base-spec autoslope check and fallback to
  `LandscapeClear`; NewGRF Autoslope callback is not yet ported).
- `engine/road.blood` adds normal-road `RemoveRoad`/`ClearTile_Road` (single
  bit removal, multi-bit Auto rejection, other-roadtype bit retention) and
  `TerraformTile_Road` autoslope/clear dispatch, and `CmdBuildRoad` accepts
  `TILE_WATER` through the clear path (coast clearing also resets non-flooding
  water flags on neighbours).
- Extended `c5_towngrow_house` golden to 120 ticks: the additional 60 ticks
  exercise coast-road construction, non-flooding water neighbour cleanup,
  road removal during leveling and later growth from the expanded network.
- `engine/road.blood`, `engine/map.blood` and `engine/command.blood` port road
  bridge and tunnel construction for town growth:
  `GetTunnelBridgeLength`, `GetBridgeType`, `SetBridgeMiddle`,
  `GetOtherTunnelBridgeEnd`, `MakeRoadBridgeRamp`, `MakeRoadTunnel`,
  `CmdBuildBridge` (new-build subset with base bridge specs, availability,
  slope/foundation checks, clear-start/end, middle bridge bits, ramp fields),
  `CmdBuildTunnel` (road tunnel slope/length/clear/terraform/ramp fields), and
  bridge/tunnel command dispatch (commands 5 and 13). Road `GetAnyRoadBits`
  now covers normal/crossing/depot/tunnelbridge (straight entrance), and
  `GetTownRoadBits` uses it so growth can traverse bridge/tunnel tiles.
- `engine/road.blood` also ports `RemoveRoad`/`ClearTile_Road` and
  `TerraformTile_Road`, `GetRoadFoundation` and `CheckRoadSlope` with
  `CmdBuildRoad` slope/foundation/road-type/owner handling. `engine/town_growth.blood`
  completes `GrowTownWithBridge` (slope/water scan, `CanRoadContinueIntoNextTile`,
  non-flat redundant bridge spiral search, random bridge-type loop) and
  `GrowTownWithTunnel` (incline/connectable check, mountain vs obstruction
  length, end height scan, continuation check, BuildTunnel test/execute), plus
  the tunnel/bridge traversal branch in `GrowTownInTile` and
  `CleanUpRoadBits` connectivity.
- `engine/terrain.blood` adds `TerraformTownTile`/`LevelTownLand` and base
  `TerraformTile_Town`/`TerraformTile_Road` dispatch; `engine/tilearea.blood`
  adds the rectangle `SpiralTileSequence` wrapper used by bridge redundancy
  checks.
- `oracle/scripts/make_c5_towngrow_house_golden.sh` now records 10,000 town
  ticks: beyond 120 ticks the run builds bridges and tunnels across rivers,
  extends roads at bridge ramps, places houses, clears/levels terrain and
  exercises RNG-heavy road-walking growth across the town network.
- Evidence: `C5 TOWNGROW_HOUSE OK ticks=10000 map_tiles=16384 towns=8 rng=2360196983,2310446376`;
  `C4 OK record=38 ... towngrow_house=1`.
- Remaining: bridge replacement/removal/town-bridge upgrade rating branches,
  rail/water bridges/aqueducts, rail/water tunnels, rail-crossing cleanup
  (`IsPossibleCrossing`), rail/station/industry/object/tunnelbridge terraform
  procs, NewGRF house callbacks/HIDS, non-Original layouts, road types other
  than road type 0, station/tunnel-road road clearing details, and
  `max_bridge_length`/`max_tunnel_length` settings (corpus-default 64 used).

## Current gaps

- Nested CITY supplied/accepted cargo histories, received stats, acceptance
  matrix, persistent storage list and encoded text are skipped by the reader;
  `text` is stored as raw decoded bytes but not covered by the oracle snapshot.
- `InitializeBuildingCounts`/`IncreaseBuildingCount`, town radius/kd-tree
  caches, `Town::UpdateVirtCoord` and station proximity lists are not modeled.
- Town growth simulation itself (`GrowTown`, `GrowTownAtRoad`, `GrowTownInTile`,
  town house placement, `CheckTownBuild2x2House`/`BuildTownHouse`, bridge/tunnel
  growth and road/house expansion; calling the tick growth-attempt branch
  currently fails explicitly), full `CmdBuildRoad` non-flat/tram/station/
  tunnel/depot branches, active-station counting
  (`CountActiveStations`/`ForAllStationsNearTown`),
  received cargo history (`received[].old_act` currently treated as zero),
  town actions/other commands (`CmdTownSetText`, `CmdExpandTown`,
  `CmdDeleteTown`, `CmdDoTownAction`), house construction and
  town-driven house replacement, building counts, `Town::UpdateRadius`,
  station proximity updates, NewGRF house translation (`HIDS`)/callbacks,
  magic-bulldozer/cheat and permissive council checks, nested-command town
  rating test-mode semantics, and town timer callbacks remain for later C5
  increments. Settings beyond the corpus defaults are not parsed from saves.
- Only current-format 16.0 saves are decoded; pre-16.0 compatibility tables
  are not ported. The oracle `OTTD-TOWNSTATE 1` format is documented in
  `oracle/FORMAT.md`.
