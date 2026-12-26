# Terrain, clear and terraform (C4)

Pinned OpenTTD 16.0 sources (verified names in `vendor/openttd`):

- `src/map_type.h` (`TileIndex`, `TileIndexDiff`, `LevelMode`)
- `src/map_func.h`, `src/map.cpp` (`Map::Allocate`, `TileXY`, `TileDiffXY`, `TileX`,
  `TileY`, `TileAdd`, `AddTileIndexDiffCWrap`, `_tileoffs_by_diagdir`)
- `src/tile_map.h`, `src/tile_map.cpp` (`TileHeight`, `SetTileHeight`,
  `GetTileType`, `IsTileType`, `IsInnerTile`, `SetTileType`, `IsValidTile`,
  `GetTileOwner`, `SetTileOwner`, `GetTropicZone`, `SetTropicZone`,
  `GetTileSlopeGivenHeight`, `GetTileSlopeZ`, `IsTileFlat`, `GetTileZ`,
  `GetTileMaxZ`)
- `src/clear_map.h` (`ClearGround`, `IsSnowTile`, `GetClearGround`,
  `GetClearDensity`, `GetClearCounter`, `GetFieldType`, `GetFence`, `MakeClear`)
- `src/clear_cmd.cpp` (`ClearTile_Clear`, `_tile_type_clear_procs`)
- `src/void_cmd.cpp` (`_tile_type_void_procs` clear/terraform procs)
- `src/landscape.cpp` (`CmdLandscapeClear`, `CmdClearArea`, `DoClearSquare`,
  `ApplyFoundationToSlope`)
- `src/terraform_cmd.cpp` (`TerraformerState`, `TerraformGetHeightOfTile`,
  `TerraformSetHeightOfTile`, `TerraformAddDirtyTile`,
  `TerraformAddDirtyTileAround`, `TerraformTileHeight`, `CmdTerraformLand`,
  `CmdLevelLand`)
- `src/tilearea.cpp`, `src/tilearea_orthogonal.cpp`,
  `src/tilearea_diagonal.cpp` (`CreateOrthoDiagonalArea`, tile area
  construction and iterator order)
- `src/water_map.h` (water class/tile type accessors used by clear)
- `src/tunnel_map.h`, `src/tunnel_map.cpp` (`IsTunnel`, `GetOtherTunnelEnd`,
  `IsTunnelInWayDir`, `IsTunnelInWay`)
- `src/bridge_map.h`, `src/bridge_map.cpp` (`IsBridgeAbove`, `GetBridgeAxis`,
  `GetBridgeEnd`, `GetNorthernBridgeEnd`, `GetSouthernBridgeEnd`,
  `GetOtherBridgeEnd`, `GetBridgeHeight`)
- `src/slope_type.h`, `src/slope_func.h`,
  `src/tunnelbridge_cmd.cpp::GetBridgeFoundation` (slope/foundation helpers used
  by the terrain and bridge-height paths)
- `src/economy.cpp::RecomputePrices`, `src/economy_type.h::Price` (base price
  recomputation for construction/clear costs)

## Ported in Blood

- `engine/map.blood`: tile storage, coordinates, slope/clear/water/tunnel/bridge
  accessors, foundation/bridge-height helpers, tile-area iteration.
- `engine/economy.blood`: `RecomputePrices` price-base loop.
- `engine/terrain.blood`: `ClearTile_Clear`, `ClearTile_Void`,
  `CmdLandscapeClear`, `CmdClearArea`, `TerraformTileHeight`,
  `CmdTerraformLand`, `CmdLevelLand`, clear/void terraform procs.
- `engine/command.blood`: command dispatch for `LandscapeClear` (4),
  `TerraformLand` (10), `PlantTree` (33, stub until trees increment),
  `ClearArea` (86), `LevelLand` (112); nested `Command::Do` recursion
  semantics and tile bounds checks; map/settings/prices/RNG fields in
  `CommandState`.

## Oracle evidence

- `oracle/scripts/make_c4_golden.sh` generates `oracle/golden/c4.record`,
  `c4_before.map`/`c4_after.map` (`OTTD-MAP 1`), and
  `c4_before.c4settings`/`c4_after.c4settings` (`OTTD-C4SETTINGS 1`).
- `tools/c4-verify` replays the recorded commands against `engine`, checks all
  command test/execute costs/errors, before/after tile dumps, company limits
  and money, RNG state, and recomputed prices.

## Open C4 work

Trees (`src/tree_cmd.cpp`, `tree_map.h`), water commands/tile procs
(`src/water_cmd.cpp`), and clear/terraform tile-type procs for trees/water/rail/
road/station/industry/object/tunnelbridge are not yet ported. Those are
tracked in `docs/PORT_GAPS.md`.

## C4 trees and water increment

Ported after the first C4 commit:

- `src/tree_map.h`, `src/tree_cmd.cpp::CanPlantTreesOnTile`,
  `TreeGroundFromClearGround`, `PlantTreesOnTile`, `GetRandomTreeType`,
  `CmdPlantTree`, `ClearTile_Trees`, tree terraform lambda
  (`engine/tree.blood`).
- `src/water_map.h` (`IsLock`, `GetLockDirection`, `GetLockPart`,
  `MakeShore`, `MakeWater`, `MakeSea`, `MakeRiver`, `MakeCanal`,
  `MakeLockTile`, `MakeLock`, `SetNonFloodingWaterTile`),
  `src/water_cmd.cpp::CmdBuildCanal`, `CmdBuildLock`, `DoBuildLock`,
  `RemoveLock`, `ClearTile_Water`, `TerraformTile_Water`,
  `MakeWaterKeepingClass`, `ClearNeighbourNonFloodingStates`
  (`engine/water.blood`, `engine/map.blood`).
- `engine/map.blood` additions: `SetWaterClass`, `SetWaterTileType`,
  `SetDockingTile`, non-flooding water state, direction offsets,
  `get_inclined_slope_direction`, `has_tile_water_ground`,
  `check_ownership`.
- `engine/command.blood`: dispatch for `BuildCanal` (89), `BuildLock` (113),
  and `ClearNeighbourNonFloodingStates` in `DoClearSquare`.
- `engine/economy.blood`: `PRICE_BUILD_TREES`.

C4 oracle golden script now records 28 commands covering clear/terraform/
level/clear-area, field/rough/rocks/tree clearing, fixed/random tree planting,
tree-count increment/error cases, canal building (including already-built
error), canal/sea water clearing, water non-flooding neighbours, sloped terrain
creation, lock construction and lock removal. `tools/c4-verify` replays all
28 and compares costs/errors, map, RNG, company limits/money and prices.


## C4 tile loops increment

Ported clear/tree/water tile loops for the C4 tile types (verified on flat,
arctic and tropic corpus maps):

- `src/clear_cmd.cpp` (`TileLoop_Clear`, `TileLoopClearAlps`,
  `TileLoopClearDesert`, `NeighbourIsNormal`, `UpdateFences`) and
  `src/landscape.cpp::GetSnowLine` static snow line in `engine/terrain.blood`.
- `src/tree_cmd.cpp` (`TileLoop_Trees`, `TileLoopTreesDesert`,
  `TileLoopTreesAlps`, `TreesOnTileCanSpread`) in `engine/tree.blood`;
  includes grass growth, growth-stage progression/destruction, desert/arctic
  ground transitions, neighbour spreading and RNG ordering.
- `src/water_cmd.cpp` (`TileLoop_Water`, `GetFloodingBehaviour`, `DoFloodTile`,
  `DoDryUp`, `_flood_from_dirs`) in `engine/water.blood`; includes flooding
  and drying out of clear/tree/coast/sea tiles and non-flooding water flags.
- `src/void_cmd.cpp::TileLoop_Void` dispatch through
  `engine/tileloop.blood::tile_loop_at`.
- `src/map_func.h` direction offsets (`_tileoffs_by_dir`, `TileAddByDir`,
  `ReverseDir`), `src/slope_func.h::RemoveSteepSlope` and
  `src/water_map.h::IsNonFloodingWaterTile` in `engine/map.blood`;
  `TimerGameTick::counter` stored in `CommandState.tick` for the tree cycle
  hash.

Oracle goldens:

- `oracle/scripts/make_c4_golden.sh` now also emits
  `oracle/golden/c4_loops_<climate>.{tiles,map}` and before/after
  `c4_loops_<climate>*.c4settings` for `flat`, `arctic` and `tropic`.
- The `.tiles` lists select Clear/Trees tiles plus Water tiles whose eight
  neighbours are all in the ported clear/tree/water/void set, so flooding
  never reaches rail/road/station/town/industry/object clear procs.
- `tools/c4-verify` replays those lists from each save, checks the initial map
  against `oracle/saves/<name>.map`, and compares the final full map, RNG,
  tick and company state against the oracle goldens. Evidence:
  `C4 LOOPS OK flat tiles=15256 ...`,
  `C4 LOOPS OK arctic tiles=15134 ...`,
  `C4 LOOPS OK tropic tiles=15300 ...`,
  `C4 OK record=28 prices=71 map_tiles=16384 rng=4145302212,3799137926 loops=3`.

Remaining gaps tracked in `docs/PORT_GAPS.md`: tile loops and foundation procs
for rail/road/station/town/industry/object/tunnelbridge, rail halftile-water
flooding/drying, station buoy/dock flooding exemptions, GRF ambient-sound
callbacks, dynamic NewGRF snow line and the separate `OnTick_Trees` tree
spreading tick (tile-loop growth itself is ported and verified).


## C4 periodic tree spreading increment

- `src/tree_cmd.cpp` `DecrementTreeCounter`, `PlantRandomTree`,
  `OnTick_Trees`, `InitializeTrees`; `src/map_func.h::Map::ScaleBySize` and
  `Map::WrapToMap`/`RandomTileSeed` in `engine/tree.blood` and
  `engine/map.blood`; `_trees_tick_ctr` stored in `CommandState`.
- Oracle instrumentation adds `trees_tick_ctr` to `OTTD-C4SETTINGS 1` and the
  `tree-ticks N` script op (increments `TimerGameTick::counter` and calls
  `OnTick_Trees()` each time, isolating the tree tick from unported town,
  station, industry and vehicle callbacks).
- `oracle/scripts/make_c4_golden.sh` emits
  `c4_tree_ticks_<climate>_before.c4settings`,
  `c4_tree_ticks_<climate>.map` and `c4_tree_ticks_<climate>.c4settings` for
  flat/arctic/tropic after 4096 ticks. `tools/c4-verify` replays the tick count
  from the before/after snapshots and checks tick, `trees_tick_ctr`, full map,
  RNG and company state. Evidence:
  `C4 TREE TICKS OK flat ticks=4096 ...`,
  `C4 TREE TICKS OK arctic ticks=4096 ...`,
  `C4 TREE TICKS OK tropic ticks=4096 ...`,
  `C4 OK record=28 prices=71 map_tiles=16384 rng=4145302212,3799137926 loops=3 tree_ticks=3`.


## C4 ship depot increment

- `src/water_map.h` (`IsShipDepot`, `IsShipDepotTile`, `GetShipDepotAxis`,
  `GetShipDepotPart`, `GetOtherShipDepotTile`, `GetDepotIndex`,
  `MakeShipDepot`), `src/map.cpp::_tileoffs_by_axis`,
  `src/map_func.h::TileOffsByAxis`/`TileAddByAxis`,
  `src/direction_func.h::IsValidAxis` in `engine/map.blood`.
- `src/depot_base.h::Depot` plus `src/core/pool_type.hpp` lowest-free-index
  pool allocation/free in `engine/depot.blood`; `CommandState.depots` stores
  active depots (index/tile subset; town, name and build date await C5).
- `src/water_cmd.cpp::CmdBuildShipDepot` and map/depot-pool subset of
  `RemoveShipDepot` in `engine/water.blood`; `ClearTile_Water` now handles
  `WaterTileType::Depot`, rejects Auto-clearing with
  `STR_ERROR_BUILDING_MUST_BE_DEMOLISHED`, and removes both depot halves.
  `src/economy_type.h` price indices `BuildDepotShip` (7) and
  `ClearDepotShip` (32) added to `engine/economy.blood`; command 31 dispatch
  and `CommandArgs.BuildShipDepot` added to `engine/command.blood`.
- `oracle/scripts/make_c4_golden.sh` appends 10 recorded ship-depot commands
  (invalid axis, land build error, two depots, already-built Auto clear error,
  north/south removals and index reuse). Final map leaves depots with IDs
  0, 1 and 2 across axis X/Y, plus both river-class water restorations.
- Evidence: `tools/c4-verify` replays 38 recorded commands and reports
  `C4 OK record=38 prices=71 map_tiles=16384 rng=119064061,3946163036 loops=3 tree_ticks=3`
  (full map including depot m2 IDs, RNG, company money/limits and costs).
- Remaining gaps: depot name/town assignment and build date, company water
  infrastructure counters, `CheckForDockingTile` updates, vehicle-on-tile
  checks, and bridge-height error parameter encoding.


## C4 spiral sequence and editor river increment

- Ported `src/tilearea_spiral.h`/`src/tilearea_spiral.cpp`
  `SpiralTileIterator` (center/diameter and rectangular constructors,
  `SkipOutsideMap`, `InitPosition`, `Increment`, end condition) in
  `engine/tilearea.blood`, including the C++ minimum/odd/even coordinate
  tests. Unit evidence: `blood test -k Spiral` -> `passed=1 failed=0`.
- Ported `src/water_cmd.cpp::MakeRiverAndModifyDesertZoneAround` and the
  editor river branch of `CmdBuildCanal` (river `MakeRiver(Random())` followed
  by `SpiralTileSequence(tile, RIVER_OFFSET_DESERT_DISTANCE=5)` clearing
  desert tropic zones to normal).
- Oracle instrumentation adds `set-game-mode N` (debug mode switch only).
  `oracle/scripts/make_c4_golden.sh` adds a tropic Editor scenario that loads
  `tropic.sav`, builds a river at tile 13778 and dumps
  `c4_editor_river_tropic_before.c4settings`, `c4_editor_river_tropic.map` and
  `c4_editor_river_tropic.c4settings`. `tools/c4-verify` replays command 89 in
  Editor mode and checks the full final map, RNG and company money.
- Evidence: `/tmp/c4_verify /workspace/openttd-blood` ->
  `C4 EDITOR RIVER OK tropic tile=13778 rng=2676613847,2158152181 money=96220`,
  `C4 OK record=38 prices=71 map_tiles=16384 rng=119064061,3946163036 loops=3 tree_ticks=3 editor_river=1`.
