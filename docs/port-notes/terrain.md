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
