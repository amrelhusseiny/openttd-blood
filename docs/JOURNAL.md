# Journal

## 2026-12-25

- **A1**: Created `/workspace/openttd-blood` git repository skeleton and
  installed the build/test toolchain (Alpine packages `git curl build-base
  cmake pkgconf zlib-dev libpng-dev xz-dev freetype-dev fontconfig-dev
  icu-dev gcompat libstdc++ clang lld`).
- Fetched OpenTTD tag `16.0` (commit `c86acf0b05839aa7b973bef5f8591a60caa8a13a`)
  and Blood `v0.0.23` (commit `f3fc22cb0beab5bef698feaf274a7d472deb61af`,
  archive SHA-256 `22bc7b...ec9a`), plus OpenGFX 8.0, OpenSFX 1.0.3 and
  OpenMSX 0.4.2 archives. Pins recorded in `SOURCES.md`.
- Read `vendor/blood-src/skills/blood/SKILL.md`, `AGENTS.md` and ran
  `blood guide`; see `docs/port-notes/blood-toolchain.md`.
- Started the headless OpenTTD 16.0 oracle build (`OPTION_DEDICATED=ON`).

## 2026-12-26

- **A2**: Built headless OpenTTD 16.0 oracle from pristine source plus
  `oracle/patches/0001-oracle-debug.patch` (12 files: CMake wiring,
  `src/oracle.{h,cpp}`, `src/oracle_cmd.cpp`, `src/video/oracle_v.{h,cpp}`,
  deterministic hooks in `command_func.h`, `openttd.cpp`, `window.cpp`,
  `misc.cpp`). Dedicated build with 8bpp-simple blitter; `-v oracle -s null
  -m null -b 8bpp-simple`.
- **A3**: Implemented versioned outputs in `oracle/FORMAT.md`: OTTD-MAP 1
  (`dump-map`), OTTD-STATE 1 + FNV-1a hash (`dump-state`/`dump-hash`),
  OTTD-IDX 1 palette-index buffers (`render-viewport`/`render-window`/
  `render-screen`), injected commands (`cmd`), `rng-seq`, and OTTD-RECORD 1
  gameplay recorder. Two identical smoke runs produced byte-identical
  outputs (map, state, hashes, all `.idx` renders and savegame):
  `diff -r /tmp/runA /tmp/runB` -> no differences (`DETERMINISTIC`), state
  sha256 `a6acac15...`, viewport sha256 `523399d3...`.
- **A4**: Generated 11 corpus saves under `oracle/saves/` (temperate, arctic,
  tropic, toyland, steep, town_industry, flat, plus rail/road/ship/aircraft
  built via injected commands) and 30-day / 1-year state dumps + hashes in
  `oracle/golden/`. Full manifest and hashes: `oracle/saves/MANIFEST.md`.
- **C1 engine**: Ported `Randomizer::Next/SetSeed`, `ScaleToLimit`,
  `SetRandomSeed` in `engine/rng.blood` (tests pass).
- **C2 engine (partial)**: Ported `IsLeapYear`, `DateAtStartOfYear`,
  `CalendarConvertDateToYMD/YMDToDate` and economy/calendar timer step
  fields in `engine/calendar.blood` (tests pass).
- **C1 (complete)**: Oracle `rng-seq 1000000 12345` produced
  `oracle/golden/rng_1m.txt` (9,000,000 bytes, sha256
  `fcf09c0e771702d7fee5312e03ee28f41b9f69a2c8d7b8d5986590e754cab7fb`,
  reproduced byte-identically). Blood `engine/rng_verify.blood` compiled
  natively verified all 1,000,000 values: `RNG OK: verified 1000000 values`.
  Oracle recorder now records numeric company IDs and supports
  `OTTD_ORACLE_RECORD` / `OTTD_ORACLE_RECORD_SAVE` for real sessions; frame
  advances in `GameLoop` for both oracle and human runs.
- **Tools**: `diffstate` (Blood) reports first differing field with object
  and tick/date context (`EQUAL` / `DIFF line 4 ...`). `diffimage` (Blood)
  parses OTTD-IDX 1, reports first differing pixel (`DIFF pixel (100,0)
  A=82 B=173 diffs=1/64000 camera=(64,64) zoom=2`), writes a diff PNG
  (verified `PNG image data, 320 x 200, 8-bit/color RGB`).
- **C2 (partial)**: Blood date conversion and economy/calendar timer step
  fields match oracle goldens at 30 days (`date 712253`, year 1950) and 1
  year (`date 712588`, year 1951) for temperate; timer callback dispatch is
  still a documented gap.
- **A2**: Clean `oracle/build.sh` verification build started from pristine
  tag `16.0` + patch using a separate build directory
  (`/tmp/oracle-build-verify`) while keeping the working oracle binary.
- **B2**: Implemented `saveload/savegame.blood` (Blood + `xz` package):
  OTTX header, XZ decompression, savegame chunk walker (gamma/table/RIFF/
  sparse), `MAPS` dimensions (big-endian u32), and all 11 map tile arrays
  (`MAPT/MAPH/MAPO/MAP2/M3LO/M3HI/MAP5/MAPE/MAP7/MAP8`). `verify_maps`
  reports `MAP OK` for all 11 corpus saves and `maps verified: 11/11`
  (0 differing fields); oracle `load-raw` map dumps also match all 11 saved
  maps. Non-map state chunks (DATE/VEHS/CITY/INDY/STNN/PLYR/...) are walked
  and skipped, not yet decoded.
- **B3/C3 (partial)**: `tools/content-extract` in Blood parses
  `src/command_type.h` and every `src/*.h` `DEF_CMD_TRAIT` entry and generates
  `content/base/commands.txt` (146 commands, FNV-1a64
  `8071fb7af620e5da`). Oracle `cmd-table` dump in
  `oracle/golden/cmdtable.txt` has 146 commands; Blood extraction matches all
  146 IDs, proc names and numeric flags with 0 differences. `engine/content.blood`
  loads the pack and asserts oracle-recorded IDs (MoneyCheat=87, PlantTree=33,
  Pause=71, flags=1025); note proc-name ordering differs from enum-name only
  in display (the pack stores both). Other B3 tables (engines, industries,
  houses, full economy constants) remain to be extracted.
- **A2 (complete)**: Clean build from pristine `16.0` + current patch
  completed in `/tmp/oracle-build-verify` (`[100%] Built target openttd` and
  `openttd_test`, `OpenTTD norev0000`). After syncing the latest
  `oracle_v.cpp` delta into the clean tree, the clean binary's `cmd-table`
  and 1,000,000-value `rng-seq` outputs match `oracle/golden/cmdtable.txt`
  and `oracle/golden/rng_1m.txt` byte-for-byte.
- **B1 (partial, base GRF decoder)**: Wrote `docs/port-notes/grf.md`
  listing verified 16.0 GRF/sprite functions. Added oracle script commands
  `sprite-dump` / `sprite-dump-base` producing per-sprite MD5 digests
  (`oracle/golden/sprites_base_{temperate,arctic,tropic,toyland}.bin`,
  deterministic: two arctic runs identical). Implemented Blood package `grf`:
  v2 header/signature + `ReadGRFSpriteOffsets`, `LoadNextSprite` v2 data
  section, `DecodeSingleSprite` LZ77 + row-chunk decoding (16/32-bit row and
  chunk headers), `ResizeSprites`/`ResizeSpriteIn`/`PadSprites` port, Font
  clamp (`min(m,2)`) and 1x root, MapGen raw path, 4x root scaling, recolour
  257-byte payloads, and `LoadGrfFileIndexed` climate mapping from
  `content/base/landscape_sprites.txt` (extracted by Blood
  `tools/content-extract` from `src/table/landscape_sprite.h`).
  Evidence: `/tmp/verify_grf /workspace/openttd-blood` ->
  `sprites checked=6992 diffs=0`
  `GRF OK: verified 6992 sprites against oracle digests` in ~1s.
  Still open for B1: NewGRF action processing for `openttd.grf` and
  `ogfxe_extra.grf` (IDs 4896+, ~3376 cache entries) and palette/animation
  tables.
- **B1 palette/animation**: Extended Blood `tools/content-extract` to generate
  `content/base/palette.txt` (256 base colours + 56 extra animation colours)
  from `src/table/palettes.h`. Added oracle `palette-dump` with resettable
  animation counter (`palette.cpp` oracle hook) producing per-frame MD5
  digests for the full 8192-frame cycle (`oracle/golden/palette_temperate.txt`,
  `palette_toyland.txt`, deterministic: repeated run byte-identical).
  Implemented `grf/palette.blood` (palette parser, `DoPaletteAnimations` port
  with exact EXTR/EXTR2 fixed-point formulas, radio blink, Toyland water
  variants). Evidence: `/tmp/verify_grf /workspace/openttd-blood` ->
  `sprites checked=6992 diffs=0`, `palette digests checked=16386 diffs=0`,
  `GRF OK: verified 6992 sprites + 16386 palette/animation digests against
  oracle`. Remaining B1: NewGRF action loader for `openttd.grf` /
  `ogfxe_extra.grf` sprite additions/replacements.
- **B1 full-cache oracle prep**: added `sprite-dump-full` (calls
  `GfxLoadSprites`, dumps all cache entries without UI font pollution).
  Generated deterministic 4-climate full digests
  `oracle/golden/sprites_full_{temperate,arctic,tropic,toyland}.bin`
  (8272 entries, 3376 extra IDs >=4896; repeated temperate run byte-identical).
  Inventoried NewGRF action streams for `openttd.grf` and `ogfxe_extra.grf`
  in `docs/port-notes/grf.md`; Blood action loader still to implement.
- **B1 (complete)**: Finished NewGRF action loading in Blood
  (`grf/newgrf.blood`, `grf/verify_grf.blood`). Ported the OpenTTD loading
  stage order (LabelScan -> Init -> Reserve -> Activation), the InitOnly
  status of the fallback `media/baseset/openttd.grf`, System GRF detection
  from Action 8, SkipAct1/5/A/12 and SkipIf (Action 7/9 with labels and
  0x7d/0x7e/0x7f params), ParamSet (Action 0x0D), Action 0x01 sprite sets,
  Action 0x0A sprite replace, Action 0x12 font glyphs, Action 0x05 graphics
  replacements/offsets/duplicates and the system 10-sprite shore special.
  `verify_grf` now runs both GRFs for every climate and applies
  `ActivateOldShore` using base/climate shore sprites decoded by Blood.
  Evidence: `/tmp/verify_grf /workspace/openttd-blood` ->
  `sprites checked=6992 diffs=0`, `palette digests checked=16386 diffs=0`,
  `extras checked=13702 diffs=0`,
  `GRF OK: verified 6992 base/climate sprites + 13702 extra sprites + 16386 palette/animation digests against oracle`.
  Repeated run output byte-identical (`cmp`); `blood test` ->
  `passed=18 failed=0`. Remaining unexercised NewGRF branches are recorded in
  `docs/PORT_GAPS.md`.
- **C2 (complete)**: Ported the generic game timer framework in `engine/timers.blood` (`GameMode`, `Trigger`, `Priority`, `TimerPeriod`, sorted `TimerManager` registration/unregistration/period changes, interval/timeout timers and snapshot trigger dispatch) and wired day/week/month/quarter/year dispatch into `EconomyTimer.elapsed` / `CalendarTimer.elapsed` with menu/frozen/custom calendar speed and max-year wrap semantics matching `src/timer/*`. Added `tools/calendar-verify` (Blood package) which replays all 11 corpus saves from their initial oracle states to 30 days and 1 year against the oracle state goldens: `TIMER OK` for every save and `timers verified: 11/11` (all `30d=712253 1y=712588`, tick deltas match; `blood test` -> `passed=25 failed=0`).
- **C3 (framework + misc commands verified; full pass pending C4–C12)**: Ported `src/core/overflowsafe_type.hpp` Money saturation, `CommandCost`, `CommandFlag`/`CommandType`/`DoCommandFlag`, pause lookup (`IsCommandAllowedWhilePaused`), `InternalPostBefore`/`Validate`/`ProcessResult`, `CommandHelper::Post`/`Do`, company money helpers and `src/misc_cmd.cpp` `CmdIncreaseLoan`, `CmdDecreaseLoan`, `CmdSetCompanyMaxLoan`, `CmdPause`, `CmdMoneyCheat`, `CmdChangeBankBalance` in `engine/command.blood`. Extended oracle instrumentation (`oracle_cmd.cpp`, `oracle.cpp`, `oracle_v.cpp`, `command_func.h`) with loan/max-loan/bank-balance command injection and `dump-command-state` (`OTTD-CMDSTATE 1`). Generated `oracle/golden/commands.record` (51 records) + `commands_{before,paused,unsafe,after}.cmdstate` via `oracle/scripts/make_commands_golden.sh`. Added `tools/command-verify` (Blood package) comparing `content/base/commands.txt` against oracle `cmdtable.txt` (146 entries), replaying all 51 commands against `engine::post_command`, checking pause-gating rejections (4) and 4 cmdstate snapshots. Evidence: `/tmp/command_verify /workspace/openttd-blood` -> `CMD OK table=146 record=51 gates=4 snapshots=4`; `blood test engine` -> `passed=24 failed=0`; `blood test tools/command-verify` -> `passed=2 failed=0`. Remaining 140 command procs require C4–C12 subsystems; gaps recorded in `docs/PORT_GAPS.md`.
- **B3 (complete)**: Finished Blood content extraction in `tools/content-extract`
  (`extract_cargoes`, `extract_engines`, `extract_prices`, `extract_industries`,
  `extract_houses` from `table/cargo_const.h`, `table/engines.h`,
  `table/pricebase.h`/`economy_type.h`, `table/build_industry.h`,
  `table/town_land.h`). Generated `content/base/{cargoes,engines,prices,industries,houses}.txt`
  plus updated `CHECKSUMS.txt`; deterministic repeat extraction is byte-identical.
  Added `engine/content_tables.blood` with typed parsers + canonical
  serializers for commands/cargoes/prices/houses/engines/industries, and
  `tools/content-verify` which re-serializes all 8 content files (including
  palette/landscape via `grf`) and checks bytes + FNV-1a64 against the C++
  extraction checksums. Evidence: `/tmp/content_verify /workspace/openttd-blood`
  -> `CONTENT OK files=8 checksums=8 tables=commands:146,cargoes:35,engines:256/116/88/11/41,prices:71,industries:37/60/175,houses:110`;
  `blood test` -> `passed=38 failed=0`; `docs/port-notes/content.md`.

- **C4 (first increment, in progress)**: Ported `engine/map.blood` (tile
  storage, slope/clear/water/tunnel/bridge helpers, tile-area iterators),
  `engine/economy.blood` (`RecomputePrices` base-price loop), and
  `engine/terrain.blood` (`ClearTile_Clear`, `ClearTile_Void`,
  `CmdLandscapeClear`, `CmdClearArea`, `TerraformTileHeight`,
  `CmdTerraformLand`, `CmdLevelLand`, clear/void terraform procs). Extended
  `engine/command.blood` for map/terrain/prices/RNG/company limits, nested
  `Command::Do` recursion semantics, tile bounds checks, and dispatch for
  commands 4/10/33/86/112. Extended oracle instrumentation with
  `OTTD-C4SETTINGS 1` (`DumpC4Settings`, `dump-c4-settings`) and
  Post-recorded script ops (`terraform-post`, `level-post`,
  `clear-area-post`, `build-canal-post`, `build-lock-post`).
  Evidence: `oracle/scripts/make_c4_golden.sh` generated
  `oracle/golden/c4.record` (9 recorded commands),
  `c4_before/after.{map,c4settings}`; `/tmp/c4_verify /workspace/openttd-blood`
  -> `C4 OK record=9 prices=71 map_tiles=16384 rng=627942962,4263900239`.
  `blood test` -> `passed=39 failed=0`. Trees/water command procs and full
  30-day simulation hashes remain for later C4/C5+ increments.

- **C4 trees/water increment (in progress)**: Added `engine/tree.blood`
  (`src/tree_map.h` accessors/MakeTree, `CanPlantTreesOnTile`,
  `PlantTreesOnTile`, `GetRandomTreeType`, `CmdPlantTree`, `ClearTile_Trees`,
  tree terraform lambda), `engine/water.blood` (`src/water_map.h`
  Make*/lock accessors, `ClearTile_Water`, `TerraformTile_Water`,
  `CmdBuildCanal`, `CmdBuildLock`, `DoBuildLock`, `RemoveLock`,
  `MakeWaterKeepingClass`), plus `engine/map.blood` water/alignment helpers
  and `DoClearSquare` non-flooding neighbour updates. Extended the C4 oracle
  script to 28 recorded commands (tree planting/clearing, field/rough/rocks
  clearing, canal build/already-built, sea/canal clearing, slope build, lock
  build/remove); regenerated `oracle/golden/c4.*`. Evidence:
  `/tmp/c4_verify /workspace/openttd-blood` -> `C4 OK record=28 prices=71
  map_tiles=16384 rng=4145302212,3799137926`; `blood test` ->
  `passed=39 failed=0`. Remaining gaps: ship depots/water vehicles, town
  rating side effects, editor desert clearing, other tile types, 30-day hashes
  (C5-C13).

- **C4 tile loops increment (in progress)**: Ported `src/clear_cmd.cpp`
  `TileLoop_Clear`/`TileLoopClearAlps`/`TileLoopClearDesert`/`NeighbourIsNormal`/
  `UpdateFences`, `src/tree_cmd.cpp` `TileLoop_Trees`/`TileLoopTreesDesert`/
  `TileLoopTreesAlps`/`TreesOnTileCanSpread`, `src/water_cmd.cpp`
  `TileLoop_Water`/`GetFloodingBehaviour`/`DoFloodTile`/`DoDryUp`/
  `_flood_from_dirs`, and `src/void_cmd.cpp::TileLoop_Void` dispatch in
  `engine/{terrain,tree,water,tileloop,map}.blood`; added `CommandState.tick`
  for the tree cycle hash. Extended `oracle/scripts/make_c4_golden.sh` to
  generate deterministic `c4_loops_{flat,arctic,tropic}` tile lists, before
  settings, final full maps and final `OTTD-C4SETTINGS 1` snapshots; extended
  `tools/c4-verify` to replay 15,256/15,134/15,300 tile loops from the three
  saves and compare initial map, final map, RNG, tick and company state.
  Evidence: `/tmp/c4_verify /workspace/openttd-blood` ->
  `C4 LOOPS OK flat tiles=15256 map_tiles=16384 rng=3477991018,3463105707`
  `C4 LOOPS OK arctic tiles=15134 map_tiles=16384 rng=1963851302,1120334054`
  `C4 LOOPS OK tropic tiles=15300 map_tiles=16384 rng=1023870439,664259583`
  `C4 OK record=28 prices=71 map_tiles=16384 rng=4145302212,3799137926 loops=3`;
  regenerating C4 goldens twice gave 17/17 byte-identical sha256 hashes
  (`C4_GOLDENS_DETERMINISTIC`); `/tmp/command_verify` ->
  `CMD OK table=146 record=51 gates=4 snapshots=4`; `/tmp/content_verify` ->
  `CONTENT OK files=8 checksums=8 ...`; `blood test` ->
  `passed=39 failed=0`. Remaining gaps: non-supported tile-type loops,
  rail/road/station/industry/town/object/tunnelbridge procs/foundations,
  station buoy/dock and rail halftile-water flooding, ambient GRF callbacks,
  dynamic snow line, `OnTick_Trees`, ship depots/vehicles, town ratings,
  and C4 30-day hashes still blocked on C5-C12.

- **C4 periodic tree spreading increment (in progress)**: Ported
  `src/tree_cmd.cpp` `DecrementTreeCounter`, `PlantRandomTree`, `OnTick_Trees`,
  `InitializeTrees` and `src/map_func.h::Map::ScaleBySize`/`Map::WrapToMap`+
  `RandomTileSeed` in `engine/{tree,map}.blood`; `_trees_tick_ctr` lives in
  `CommandState`. Extended oracle `OTTD-C4SETTINGS 1` with `trees_tick_ctr`
  and added `tree-ticks N` (increments `TimerGameTick::counter` and calls
  `OnTick_Trees()` N times to isolate the callback). Extended
  `oracle/scripts/make_c4_golden.sh` with 4096-tick tree goldens for
  flat/arctic/tropic and `tools/c4-verify` to replay and compare tick, counter,
  full map, RNG and company state. Evidence:
  `/tmp/c4_verify /workspace/openttd-blood` ->
  `C4 TREE TICKS OK flat ticks=4096 map_tiles=16384 ctr=0 rng=1558996535,4199619000`
  `C4 TREE TICKS OK arctic ticks=4096 map_tiles=16384 ctr=0 rng=557291880,4059072330`
  `C4 TREE TICKS OK tropic ticks=4096 map_tiles=16384 ctr=0 rng=3588875027,3769324347`
  `C4 OK record=28 prices=71 map_tiles=16384 rng=4145302212,3799137926 loops=3 tree_ticks=3`;
  regenerated 26 C4 golden files byte-identically (`C4_GOLDENS_DETERMINISTIC`);
  oracle patch resynced (`PATCH_SYNCED`); `blood test` -> `passed=39 failed=0`.

- **C4 ship depot increment (in progress)**: Ported `src/water_map.h` ship
  depot accessors and `MakeShipDepot`, `src/map.cpp::_tileoffs_by_axis`,
  `src/direction_func.h::IsValidAxis`, `src/depot_base.h::Depot` with
  lowest-free-index pool allocation/free (`engine/depot.blood`),
  `src/water_cmd.cpp::CmdBuildShipDepot` and map/depot-pool
  `RemoveShipDepot`; `ClearTile_Water` now handles ship depot tiles and
  rejects Auto clear. Added prices `BuildDepotShip`/`ClearDepotShip`,
  command 31 dispatch and `CommandArgs.BuildShipDepot`. Extended the C4
  oracle sequence with 10 ship-depot commands (invalid axis, land error,
  depot IDs 0/1, north-part removal, ID reuse, new ID 2, south-part removal,
  ID reuse; final map leaves ID 0/1/2 on axes X/Y). Evidence:
  `/tmp/c4_verify /workspace/openttd-blood` ->
  `C4 OK record=38 prices=71 map_tiles=16384 rng=119064061,3946163036 loops=3 tree_ticks=3`;
  goldens regenerated twice byte-identically. Remaining ship-depot gaps:
  depot name/town/build date, water infrastructure counters, docking updates,
  vehicle checks and bridge-height parameter encoding.

- **C4 spiral sequence / editor river increment (in progress)**: Ported
  `SpiralTileIterator` from `src/tilearea_spiral.h/.cpp` (center/diameter and
  rectangular constructors, bounds skipping, increment and end condition) in
  `engine/tilearea.blood` with C++ minimum/odd/even coordinate tests; ported
  `src/water_cmd.cpp::MakeRiverAndModifyDesertZoneAround` and the editor river
  branch of `CmdBuildCanal` (river plus 5x5 spiral desert-zone clearing).
  Added oracle debug script op `set-game-mode N`; `make_c4_golden.sh` adds a
  tropic Editor river build golden and `tools/c4-verify` replays command 89 in
  Editor mode checking map, RNG and company money. Evidence:
  `C4 EDITOR RIVER OK tropic tile=13778 rng=2676613847,2158152181 money=96220`,
  `C4 OK record=38 prices=71 map_tiles=16384 rng=119064061,3946163036 loops=3 tree_ticks=3 editor_river=1`;
  `blood test` -> `passed=40 failed=0`.

- **C5 town loading increment (in progress)**: Ported current-format `CITY`
  chunk table/object decoding from `src/saveload/town_sl.cpp` into
  `saveload/town_sl.blood` (scalar town fields through `valid_history`),
  `Town` scalar state and `src/saveload/town_sl.cpp::RebuildTownCaches`
  population/num_houses subset in `engine/town.blood`, plus
  `src/town_map.h` house/town tile accessors in `engine/map.blood`.
  Added `tools/c5-verify` comparing every oracle `OTTD-STATE 1` town line on
  all 11 corpus saves. Evidence: `/tmp/c5_verify /workspace/openttd-blood` ->
  `C5 TOWNS OK temperate towns=5 ... aircraft towns=5`,
  `C5 LOAD OK saves=11 towns=64`. Nested CITY cargo arrays/name strings,
  building counts, town growth/commands/houses remain for later C5 increments.

- **C5 town field/golden increment**: Extended CITY decode in
  `saveload/town_sl.blood` and `Town` state in `engine/town.blood` with the
  top-level name string and fixed arrays (`ratings`, `unwanted`, `goal`), plus
  raw text bytes. Added oracle instrumentation `dump-town-state` (`OTTD-TOWNSTATE 1`
  in `oracle/FORMAT.md`) and `oracle/scripts/make_c5_golden.sh` generating
  `oracle/golden/c5_towns_<save>.txt` for all 11 corpus saves. Extended
  `tools/c5-verify` to compare all decoded town fields against those goldens in
  addition to cached population/houses. Evidence:
  `/tmp/c5_verify /workspace/openttd-blood` ->
  `C5 TOWNS OK temperate towns=5 ... aircraft towns=5`,
  `C5 LOAD OK saves=11 towns=64`; C5 goldens regenerated twice
  byte-identically; oracle patch resynced (`PATCH_SYNCED`).

- **C5 house clearing increment**: Integrated `towns` and `houses` into
  `engine.CommandState` (loaded from `CITY` and `content/base/houses.txt`),
  added `src/town_map.h::IsHousePlayerProtected` and `PRICE_CLEAR_HOUSE`, and
  ported `src/town_cmd.cpp` `GetHouseNorthPart`, `ClearTownHouse`,
  `DoClearTownHouseHelper` map-state, `ClearTile_Town`, `ChangeTownRating`
  persistent path and `src/newgrf_house.cpp::CanDeleteHouse` base behavior;
  `clear_tile_proc` dispatches `TILE_HOUSE`. Added
  `oracle/scripts/make_c5_house_golden.sh` recording four house clears on
  flat.sav (church, rating refusal, successful 2x2 stadium via south-east
  sub-tile, incomplete house) with map/townstate/settings goldens. Extended
  `tools/c4-verify` to replay the record and compare map, RNG, company
  money/limits, command costs/errors and town flags/ratings/population/houses.
  Evidence: `/tmp/c4_verify` ->
  `C5 HOUSE OK record=4 map_tiles=16384 towns=8 rng=109102511,3162215359 money=98033`,
  `C4 OK record=38 prices=71 map_tiles=16384 rng=119064061,3946163036 loops=3 tree_ticks=3 editor_river=1 house_clear=4`.

- **C5 town growth state/deity commands increment**: Ported
  `src/town.h::TownTicksToGameTicks` and `src/town_cmd.cpp`
  `UpdateTownGrowCounter`, `GetNormalGrowthRate`, `UpdateTownGrowthRate`,
  `UpdateTownGrowth`, `FindFirstCargoWithTownAcceptanceEffect`,
  `CmdTownCargoGoal`, `CmdTownGrowthRate`; integrated `CargoesPack` and town
  growth setting fields into engine state, with active climate cargo
  resolution from `cargoes.txt` (temperate correctly lacks Food/Water effects).
  Added oracle `town-cargo-goal-post`/`town-growth-rate-post` injections and
  `make_c5_towncmd_golden.sh` with 9 recorded commands. Extended
  `tools/c4-verify::verify_town_cmds` to compare costs/errors, RNG, map and
  town flags/growth_rate/grow_counter/goal/population/houses. Evidence:
  `C5 TOWNCMD OK record=9 map_tiles=16384 towns=8 rng=532884953,1895541926`,
  `C4 OK record=38 ... house_clear=4 town_cmds=9`; oracle patch resynced.

- **C5 town rating command increment**: Ported
  `src/town_cmd.cpp::CmdTownRating` with deity gating, company validation,
  clamp to [-1000, 1000], signed-int16 storage and command 78 dispatch.
  Added oracle `town-rating-post` injection, six-command golden covering
  values, clamps and invalid IDs, and `verify_town_rating` in
  `tools/c4-verify`. Evidence:
  `C5 TOWNRATING OK record=6 map_tiles=16384 towns=8 rating0=300`,
  `C4 OK record=38 ... town_cmds=9 town_rating=6`.

- **C5 town tick decrement increment (GrowTown pending)**: Ported
  `src/town_cmd.cpp::OnTick_Town` and `TownTickHandler` up to the
  grow-counter decrement path (growth attempt delegates to explicitly
  unported `grow_town`). Added oracle `town-ticks N` and
  `make_c5_towntick_golden.sh`/`c5_towntick` goldens for one tick after
  setting town 3 growth rate so grow_counter decrements 2->1 without invoking
  GrowTown. Extended `tools/c4-verify::verify_town_tick` to verify costs,
  tick, RNG, map and all town state. Evidence:
  `C5 TOWNTICK OK ticks=1 map_tiles=16384 towns=8 ctr1=1 rng=109102511,3162215359`,
  `C4 OK record=38 ... town_tick=1`. Full road/house growth remains open.

- **C5 road map prerequisite increment**: Added `engine/road.blood` porting
  `src/road_type.h`/`road_func.h` road bits helpers (`DiagDirToRoadBits`,
  `AxisToRoadBits`, `MirrorRoadBits`, `IsStraightRoad`, `IsValidRoadBits`)
  and `src/road_map.h` accessors/makers (`GetRoadTileType`, `GetRoadBits`,
  `SetRoadBits`, road types/owners, disallowed directions, `MakeRoadNormal`);
  added Blood unit tests for bit helpers and normal road tile layout.
  Evidence: `blood test -k road` -> `passed=2 failed=0`. `BuildRoad` and
  `GrowTown*`/house placement remain next.

- **C5 BuildRoad flat-path increment**: Ported the flat `TILE_CLEAR` and
  normal `TILE_ROAD` growth path of `src/road_cmd.cpp::CmdBuildRoad` into
  `engine/road.blood` (road bits, flat slope check, clear cost, road cost
  multiplier, `MakeRoadNormal`/bit extension, owner/town handling,
  already-built/invalid-bit errors). Added command 26 dispatch and
  `CommandArgs.BuildRoad`. Added `make_c5_road_golden.sh` with five recorded
  `build-road` commands and `verify_build_road` replay checking costs/errors,
  RNG, company money and full map. Evidence:
  `C5 ROAD OK record=5 map_tiles=16384 rng=109102511,3162215359 money=99701`,
  `C4 OK record=38 ... road=5`. GrowTown house/road growth remains next.

- **C5 town growth road helpers increment**: Added `TownExpandMode` flags,
  `TownAllowedToBuildRoads`, `GetTownRoadBits` (normal-road subset),
  `TownCanGrowRoad` and `GenRandomRoadBits` in `engine/road.blood` with Blood
  unit test covering road growth helper state/RNG. Growth itself
  (`GrowTown`/`GrowTownAtRoad`/`GrowTownInTile`, house placement) remains
  open. Evidence: `blood test -k "town road growth"` -> `passed=1 failed=0`;
  `blood test` -> `passed=43 failed=0`.

- **C5 GrowTown road-growth increment**: Ported the flat Original-layout road
  growth subset of `src/town_cmd.cpp` (`CleanUpRoadBits` helper,
  `IsNeighbourRoadTile`, `IsRoadAllowedHere`, `TownCanGrowRoad`,
  `CanFollowRoad`, flat bridge/tunnel early checks, `GrowTownWithRoad`,
  `GrowTownInTile`, `GrowTownAtRoad`, `GrowTown`, no-road fallback) into
  `engine/town_growth.blood` and wired `grow_town` to it. Added
  `make_c5_towngrow_golden.sh` (town 0 growth rate 1 + one tick changes tile
  13598 into a town road) and `verify_town_grow` replay checking command
  cost/error, RNG, full map and town state. Evidence:
  `C5 TOWNGROW OK ticks=1 map_tiles=16384 towns=8 rng=321376746,3753424838`,
  `C4 OK record=38 ... towngrow=1`. House placement remains open.

- **C5 town house placement increment**: Ported normal-growth house placement
  (`TownLayoutAllowsHouseHere`, `TownLayoutAllows2x2HouseHere`,
  `RoadTypesAllowHouseHere`, `CanBuildHouseHere`, `CheckBuildHouseSameZ`,
  `CheckFree2x2Area`, `CheckTownBuild2House`, `CheckTownBuild2x2House`,
  `GetTownRadiusGroup`, `TryBuildTownHouse`, `BuildTownHouse`,
  `MakeTownHouse`, `ClearMakeHouseTile`, `MakeHouseTile`) and
  `UpdateTownRadius` zone caches into `engine/town_growth.blood`/
  `engine/town.blood`. Added three-tick `c5_towngrow_house` oracle golden
  (road at 13598 then house id 26 at 13346) and verifier replay checking
  costs/errors, RNG, full map and town state. Evidence:
  `C5 TOWNGROW_HOUSE OK ticks=12 map_tiles=16384 towns=8 rng=4046430855,221610853`,
  `C4 OK record=38 ... towngrow_house=1` after extending the golden to 12
  ticks (multiple roads/houses, tree clearing) and adding Trees clear support
  in the flat BuildRoad subset plus normal-road Auto clear rejection.

- **C5 building-count/multi-tick increment**: Added per-town
  `building_id_count`, initialized during cache rebuild, incremented per
  placed house tile, decremented during house clearing, and consulted in
  `TryBuildTownHouse`; extended flat `CmdBuildRoad` to clear trees and added
  normal-road Auto clear rejection. Extended `c5_towngrow_house` to 12 ticks;
  evidence: `C5 TOWNGROW_HOUSE OK ticks=12 map_tiles=16384 towns=8
  rng=4046430855,221610853`.

- **C5 30-tick town growth increment**: Extended `IsRoadAllowedHere` with its
  non-flat slope branch (desired/complement slope decision, Chance16 RNG
  ordering and nested TerraformLand Do execution). Extended the
  `c5_towngrow_house` golden from 12 to 30 ticks, covering additional road
  builds, tree clearing, house placements on tree/water-coast tiles and
  non-flat slope probes. Evidence:
  `C5 TOWNGROW_HOUSE OK ticks=30 map_tiles=16384 towns=8 rng=1233006010,1403095535`,
  `C4 OK record=38 ... towngrow_house=1`.

- **C5 60-tick town growth increment**: Ported `GetRoadFoundation`,
  `_invalid_tileh_slopes_road` tables and `CheckRoadSlope` into the
  Clear/Trees/Normal-road `CmdBuildRoad` path (slope-compatible road bits,
  foundation costs, bit extension, road type/owner/town updates), extended
  `CleanUpRoadBits` for coast water and non-normal road/station/tunnel
  connectivity, extended `GrowTownWithBridge` to the non-flat loop with
  capped length, and guarded `GrowTownWithTunnel` on inclined slope direction.
  Extended `c5_towngrow_house` golden to 60 ticks. Evidence:
  `C5 TOWNGROW_HOUSE OK ticks=60 map_tiles=16384 towns=8 rng=2767079266,1677582334`,
  `C4 OK record=38 ... towngrow_house=1`.

- **C5 LevelTownLand increment**: Ported `TerraformTownTile`, `LevelTownLand`
  (test-cost threshold and up-then-down execution) and the base-spec
  `TerraformTile_Town` terraform proc (autoslope flag/NotSloped/slope-height
  check, build-foundation cost, fallback to `LandscapeClear`, NewGRF autoslope
  callback pending). Verified 60-tick town growth golden still matches exactly
  (`C5 TOWNGROW_HOUSE OK ticks=60 ... rng=2767079266,1677582334`).

- **C5 120-tick town growth increment**: Added normal-road `RemoveRoad`/
  `ClearTile_Road` (single-bit removal, multi-bit Auto rejection, other
  roadtype bit preservation) and `TerraformTile_Road` autoslope/clear
  dispatch, wired `TILE_ROAD` into terraform_tile_proc, and allowed
  `TILE_WATER` in `CmdBuildRoad` via the clear path (including coast clearing
  that resets neighbour non-flooding flags). Extended `c5_towngrow_house` to
  120 ticks. Evidence:
  `C5 TOWNGROW_HOUSE OK ticks=120 map_tiles=16384 towns=8 rng=1298245521,2025429648`,
  `C4 OK record=38 ... towngrow_house=1`.

- **C5 10,000-tick town growth increment**: Ported road bridge construction
  (`CmdBuildBridge` new-build subset with bridge specs/availability/slope/
  foundation/ramp/middle tiles), road tunnel construction (`CmdBuildTunnel`
  slope/length/terraform/ramp fields), bridge/tunnel command dispatch,
  `GrowTownWithBridge` full scan/CanRoadContinue/spiral/bridge selection,
  `GrowTownWithTunnel` full mountain/obstruction scanning and build attempt,
  tunnel/bridge walking in `GrowTownInTile`/`GrowTownAtRoad`, `GetAnyRoadBits`
  and `GetTownRoadBits` for bridge/tunnel tiles, `RemoveRoad`/`ClearTile_Road`/
  `TerraformTile_Road`, `TerraformTownTile`/`LevelTownLand` and base town/road
  terraform procs, plus rectangle `SpiralTileSequence`. Extended
  `c5_towngrow_house` golden to 10,000 ticks. Evidence:
  `C5 TOWNGROW_HOUSE OK ticks=10000 map_tiles=16384 towns=8 rng=2360196983,2310446376`,
  `C4 OK record=38 ... towngrow_house=1`.

- **C6 INDY scalar load increment**: Added `docs/port-notes/industries.md`
  with the C6 C++ source/function inventory. Ported `saveload/industry_sl.blood`
  `INDYChunkHandler::Load` table-header/object decode for the OTTD 16.0 active
  scalar `_industry_desc` fields (location tile/w/h, town/neutral station refs,
  prod_level, counter, type, owner, random_colour, last_prod_year,
  was_cargo_delivered, ctlflags, founder, construction date/type,
  selected_layout, exclusive supplier/consumer, psa, random, text,
  valid_history); nested accepted/produced lists are skipped via record length
  and documented as gaps. `tools/c6-verify` checks all 11 corpus saves against
  oracle `OTTD-STATE 1` industry lines. Evidence:
  `C6 INDUSTRIES OK saves=11 industries=121`.

- **C6 INDY nested cargo/history increment**: Extended
  `saveload/industry_sl.blood` to decode `accepted` and `produced` vectors
  (all slot scalars and 61-entry monthly histories) and to translate save
  references (`0` null, `id+1`). Added oracle instrumentation
  `dump-industry-state` emitting `OTTD-INDSTATE 1` (documented in
  `oracle/FORMAT.md`, synced into `vendor/openttd` and the oracle patch),
  generated deterministic goldens via
  `oracle/scripts/make_c6_industries_golden.sh`, and extended `tools/c6-verify`
  to compare every detailed field and history entry. Evidence:
  `C6 INDUSTRIES OK saves=11 industries=121 accepted=81 produced=115`;
  `C6_INDUSTRIES_GOLDENS_DETERMINISTIC`.

- **C6 runtime Industry state/map accessor increment**: Added
  `engine/industry.blood` runtime `Industry`/cargo-history state and
  `industry_tile_belongs_to_industry`, plus `engine/industry_map.blood`
  accessors/mutators matching `industry_map.h` (index, completion/stage/counter,
  gfx, animation loop, random bits/triggers, `MakeIndustry`). Extended
  `tools/c6-verify` to construct runtime industries from save data, compare all
  fields/slots/histories to oracle goldens, and validate all industry tiles on
  the 11 corpus maps. Evidence:
  `C6 INDUSTRIES OK saves=11 industries=121 accepted=81 produced=115 tiles=1421`;
  `blood test` -> `passed=45 failed=0`.

- **C6 TileLoop_Industry/AnimateTile_Industry increment**: Ported base industry
  tile loop and animation (`TileLoop_Industry`, `MakeIndustryTileBigger`,
  `AnimateTile_Industry`, animated-state helpers, chance16 RNG consumption) in
  `engine/industry_tile.blood`; attached `IndustriesPack`/runtime industries to
  `CommandState`, dispatched `TILE_INDUSTRY` in `engine/tileloop.blood`, and
  loaded specs/state in `tools/c4-verify`. Added deterministic oracle tile-loop
  goldens via `oracle/scripts/make_c6_tile_loop_golden.sh` for
  town_industry/toyland/tropic/flat (50 calls, oil-well `29->30` map change).
  Evidence: `C6 TILE LOOP OK town_industry loops=26 ... rng=3442371182,1821312737`,
  toyland `loops=18`, tropic `loops=4`, flat `loops=2`;
  `C4 OK ... industry_tile_loop=4`; `blood test -> passed=46 failed=0`.

- **C6 industry production/monthly-history increment**: Ported history
  range/rotation/average functions (`UpdateValidHistory`, `IsValidHistory`,
  `RotateHistory`/`SumHistory` for produced and accepted records,
  `GetAndResetAccumulatedAverage`) in `engine/history.blood`. Ported
  `ProduceIndustryGoods` base path, `OnTick_Industry`,
  `UpdateIndustryStatistics`, base smooth/original
  `ChangeIndustryProduction`, closure protection, production multiplier
  recomputation, cargo scaling and climate cargo-label lookup in
  `engine/industry_production.blood`; added economy date/type/cargo-scale state
  to `CommandState`. Oracle instrumentation now has `industry-ticks`,
  `set-economy-date` and `industry-month` (shared monthly callback body),
  documented in `oracle/FORMAT.md`, synced into `oracle/openttd` and
  `oracle/patches/0001-oracle-debug.patch`. Added deterministic goldens via
  `oracle/scripts/make_c6_industry_runtime_golden.sh` covering `toyland.sav`
  700 industry ticks plus 84 monthly updates with checkpoint INDSTATE/c4
  snapshots, and extended `tools/c6-verify` to replay every tick/month.
  Evidence: `C6 INDUSTRY RUNTIME OK saves=1 ticks=700 months=84`;
  `C6_INDUSTRY_RUNTIME_DETERMINISTIC`; `blood test -> passed=48 failed=0`;
  `CMD OK ...`, `CONTENT OK ...`, `C4 OK ...`, `C5 ... OK ...`, `C5 LOAD OK ...`,
  `C6 INDUSTRIES OK ...`, `C6 TILE LOOP OK ...` and `PATCH_SYNCED` all
  re-verified. Remaining gaps (farm-field/lumber-mill special effects, closure
  deletion, daily random loop, news, callbacks, cargo movement, construction,
  commands) documented in `docs/PORT_GAPS.md` and
  `docs/port-notes/industries.md`.

- **C6 farm-field/lumber-mill special effect increment**: Ported
  `IsSuitableForFarmField`, `SetupFarmFieldFence`, `PlantFarmField`,
  `PlantRandomFarmField` and `ChopLumberMillTrees` into
  `engine/industry_production.blood`, wired the base `PlantFields`/`CutTrees`
  paths in `ProduceIndustryGoods`, and added `TileAddWrap`, `WrapToMap`,
  `MakeField`, `SetIndustryIndexOfField`, `OtherAxis` and linear direction-offset
  helpers to `engine/map.blood`. Added oracle `dump-map-checksum` (`OTTD-MAPCHECKSUM 1`)
  to avoid nondeterministic interactive RNG in full state dumps, synced into
  `oracle/openttd` and the oracle patch, and documented in `oracle/FORMAT.md`.
  Extended `oracle/scripts/make_c6_industry_runtime_golden.sh` to toyland,
  tropic, flat and arctic with 10,000 ticks + 84 months, map checksums and
  monthly RNG snapshots; repeated generation is byte-identical. Extended
  `tools/c6-verify` to build corpus maps and check map checksum/industry/RNG
  parity. Evidence: `C6 INDUSTRY RUNTIME OK saves=4 ticks=10000 months=84`,
  `C6_INDUSTRY_RUNTIME_DETERMINISTIC`, `blood test -> passed=48 failed=0`;
  C4/C5/C6 prior checks and `PATCH_SYNCED` re-verified.

- **C6 monthly closure deletion increment**: Ported base
  `Industry::~Industry` map cleanup (`delete_industry`) into
  `engine/industry_production.blood`: industry tiles convert through
  `MakeWaterKeepingClass(..., OWNER_NONE)`, `PlantFields` field ownership is
  cleared in the expanded 21-tile area, and runtime industries are marked
  removed while preserving original IDs/order for active iteration. The
  monthly callback now runs closure deletion instead of failing. Added
  `oracle/scripts/make_c6_industry_closure_golden.sh` (temperate 360 months,
  checkpoints around first closure at month 186) and extended `tools/c6-verify`
  to replay it checking active IDs/fields, RNG and map checksums. Evidence:
  `C6 INDUSTRY CLOSURE OK saves=1 months=360 checkpoints=16`;
  `C6_CLOSURE_GOLDENS_DETERMINISTIC`; `C6 INDUSTRY RUNTIME OK saves=4
  ticks=10000 months=84`; `blood test -> passed=48 failed=0`; prior
  CMD/CONTENT/C4/C5/C6 checks and `PATCH_SYNCED` re-verified.

- **C6 industry deity command increment**: Ported `CmdIndustrySetFlags`,
  `CmdIndustrySetExclusivity`, `CmdIndustrySetProduction` and active industry
  lookup in `engine/industry_commands.blood`, with `CommandArgs` variants and
  dispatch for commands 49/50/52 in `engine/command.blood`. Added oracle
  injection ops `industry-set-flags-post`, `industry-set-exclusivity-post` and
  `industry-set-production-post`, synced into the oracle patch and documented
  in `oracle/FORMAT.md`. Added deterministic `make_c6_industry_cmd_golden.sh`
  producing a 30-command record and four INDSTATE checkpoints on toyland.sav,
  and extended `tools/c6-verify` to decode/replay the record and verify costs,
  errors, company, state and RNG. Evidence:
  `C6 INDUSTRY COMMANDS OK record=30 states=4`;
  `C6_INDCMD_GOLDENS_DETERMINISTIC`; full verifier suite and `PATCH_SYNCED`
  re-run.

- **C6 original-economy daily industry loop increment**: Ported
  `_economy_industries_daily` body into `engine/industry_production.blood`
  (`industry_day`), including daily counter/increment wrapping, `change_loop`,
  perc calculation, Chance16 gate, FundedOnly `TryBuildNewIndustry` no-op and
  `Industry::GetRandom` -> `ChangeIndustryProduction(false)`. Added
  `CommandState` industry-economy fields/accessors and oracle ops
  `industry-day N`, `set-industry-settings TYPE DENSITY`, `dump-economy-state`
  (`OTTD-ECONOMY 1`), synced and documented in `oracle/FORMAT.md`. Added
  deterministic `make_c6_industry_daily_golden.sh` on toyland.sav (Original
  economy, FundedOnly density, 5,000 daily callbacks, 5 checkpoints) and
  extended `tools/c6-verify` to replay RNG/economy counters/industry state.
  Evidence: `C6 INDUSTRY DAILY OK saves=1 days=5000 checkpoints=5`;
  `C6_DAILY_GOLDENS_DETERMINISTIC`; full verifier suite and `PATCH_SYNCED`
  re-verified.

- **C6 CmdBuildIndustry/Fund base construction increment**: Ported
  `CmdBuildIndustry` base-spec path, `CreateNewIndustryHelper`,
  `DoCreateNewIndustry`, conflicting/town/allowed/tile-free/slope/platform/
  check-proc helpers and layout/cargo resolution in
  `engine/industry_build.blood`; added map distance/settings helpers and
  command 48 dispatch. Added oracle `build-industry-post` injection (synced into
  the patch) and deterministic `make_c6_industry_build_golden.sh` on flat.sav
  (8 commands, map checksum + three INDSTATE snapshots), extending
  `tools/c6-verify` to replay costs/errors/RNG/map/industry state. Evidence:
  `C6 INDUSTRY BUILD OK record=8 states=3`;
  `C6_BUILD_GOLDENS_DETERMINISTIC`; full verifier suite and `PATCH_SYNCED`
  re-verified.

- **C6 normal-density industry builder increment**: Ported
  `IndustryBuildData::SetupTargetCount`/`TryBuildNewIndustry`/`EconomyMonthlyLoop`
  and `PlaceIndustry`/`CreateNewIndustry`/`GetIndustryGamePlayProbability`
  into `engine/industry_build.blood`, wiring daily build-chance events and
  monthly wanted_inds growth. Added runtime builder/economy-fluct state and
  oracle `dump-builder-state` (`OTTD-BUILDER 1`), synced into the patch.
  Added deterministic flat.sav builder golden with 550 monthly callbacks +
  100,000 daily callbacks and five checkpoints verifying RNG, economy/builder
  state, map checksum and industry state, and extended `tools/c6-verify` to
  replay with rebuilt town caches. Evidence:
  `C6 INDUSTRY BUILDER OK saves=1 months=550 days=100000 checkpoints=5`;
  `C6_BUILDER_GOLDENS_DETERMINISTIC`; full verifier suite and `PATCH_SYNCED`
  re-verified.

- **C6 encoded-string and CmdIndustrySetText increment**: Added
  `engine/strings.blood` with `EncodedString` raw storage, `GetEncodedStringWithArgs`
  encoding and the supported `FormatString`/`DecodeEncodedString` subset
  (`STR_JUST_*`, raw fallback, params/nested string, explicit failures for
  unimplemented IDs/control codes). Ported `CmdIndustrySetText` into
  `engine/industry_commands.blood`, changed `Industry.text` to `EncodedString`,
  added command 51 args/dispatch and cloned `CommandArgs` across test/execute
  runs. Added oracle `industry-set-text-post IND_ID TEXT_HEX [ERR]` and optional
  `textrawhex` in `OTTD-INDSTATE 1`, synced and documented. Added deterministic
  `make_c6_industry_text_golden.sh` (10 commands, 4 INDSTATE checkpoints
  covering UTF-8, params, nested string, big-font raw, plain fallback, invalid
  ID, clearing and empty-decoded raw) plus `tools/c6-verify` replay. Evidence:
  `C6 INDUSTRY TEXT OK record=10 states=4`;
  `C6_TEXT_AND_EXISTING_GOLDENS_DETERMINISTIC`; `blood test -> passed=50
  failed=0`; prior C4/C5/C6 checks and `PATCH_SYNCED` re-verified.

- **C6 TransportIndustryGoods cargo base increment**: Ported
  `EconomyIsInRecession` and `TransportIndustryGoods` with the
  `MoveGoodsToStation` empty-`stations_near` early return, clamps,
  `minimal_cargo`, recession halving and `history[THIS_MONTH]` accumulation.
  Added non-save `stations_near` to `Industry`, threaded the unreachable
  `custom_news` `EncodedString` argument through `CmdIndustrySetProduction` and
  command-52 record decoding, and added oracle `set-economy-fluct` (synced and
  documented). Added deterministic `make_c6_industry_cargo_golden.sh`
  (`flat.sav`: 10,000 ticks, 7 tile loops across normal/recession fluct and
  single/multi-produced cargo industries, 7 C4/map/INDSTATE checkpoints plus
  builder-fluct snapshots) and `tools/c6-verify` replay. Evidence:
  `C6 INDUSTRY CARGO OK ticks=10000 loops=7 snapshots=7`;
  `C6_CARGO_GOLDENS_DETERMINISTIC`; `blood test -> passed=50 failed=0`; full
  C4/C5/CMD/CONTENT/CALENDAR/C6 suite and `PATCH_SYNCED` re-verified.

- **C6 deity-prospect CmdBuildIndustry golden increment**: Added deterministic
  `make_c6_industry_prospect_golden.sh` on flat.sav with three `fund=false`
  deity prospect commands (two coal mines, one power station) and before/p1/p2/p3
  C4/map/INDSTATE checkpoints, exercising global Random prospecting, RandomTile,
  RandomRange-layout attempts, OWNER_TOWN temporary company with preserved
  founder and construction costs. Extended `tools/c6-verify` to replay
  command-48 prospect records and check costs/errors/company/RNG/map/industry
  state. Evidence: `C6 INDUSTRY PROSPECT OK record=3 states=4`;
  `C6_PROSPECT_GOLDENS_DETERMINISTIC`; full C6 verifier replay passed.

- **C6 non-deity CmdBuildIndustry/settings increment**: Added oracle
  `set-raw-industry-construction` script op and `build-industry-company-post`
  injection (synced/documented). Added deterministic `flat.sav` 7-command
  non-deity golden with company funding, raw construction=1 normal build,
  =2 prospect failures/successes, =0 rejection, 8 C4/map/INDSTATE checkpoints
  and before/after CMDSTATE money snapshots; extended `tools/c6-verify` to
  replay as company 0 and check parsed company money. Evidence:
  `C6 INDUSTRY NONDEITY OK record=7 states=8 money_ok`;
  `C6_NONDEITY_GOLDENS_DETERMINISTIC`; full C6 verifier replay passed.

- **C6 lumber-mill construction/ChopLumberMillTrees increment**: Added
  deterministic `make_c6_industry_lumber_golden.sh` on tropic.sav: build type25
  mill, complete all four tiles with 64 tile-loop calls, run 1,024 industry
  ticks to trigger two tree cuts, with 4 C4/map/INDSTATE checkpoints.
  Extended `tools/c6-verify` to replay construction loops, tree clearing, RNG
  and cargo state. Evidence: `C6 INDUSTRY LUMBER OK record=1 loops=64
  ticks=1024 states=4`; `C6_LUMBER_GOLDENS_DETERMINISTIC`; full C6 verifier
  suite passes.

- **C6 map-generation construction increment**: Ported the
  `_generating_world` branches in `engine/industry_build.blood` (TerraGenesis
  slope relaxation, platform pre-check, tile counter/stage 3/2, initial
  history production and valid-history setup, construction type 2), added
  `ignore_industry_restrictions` state and oracle `set-generating-world`.
  Added deterministic flat.sav 1-command/6-tile-loop worldgen golden with
  before/built/completed checkpoints and extended `tools/c6-verify` replay.
  Evidence: `C6 INDUSTRY WORLDGEN OK record=1 loops=6 states=3`;
  `C6_WORLDGEN_GOLDENS_DETERMINISTIC`; full C6 verifier replay passed.

- **C6 farm PlantOnBuild increment**: Added deterministic flat.sav 1-command
  golden building a type-9 farm at tile 1491, verifying 50-iteration
  PlantOnBuild field/fence placement, map checksum and full industry state;
  extended `tools/c6-verify` replay. Evidence: `C6 INDUSTRY FARM OK record=1
  states=2`; `C6_FARM_GOLDENS_DETERMINISTIC`; full C6 verifier suite passes.

- **C6 GenerateIndustries map-fill increment**: Added Map::ScaleBySize1D,
  ScaleByLandProportion and CountLandTiles, and ported PlaceInitialIndustry,
  GetScaledIndustryGenerationProbability, GetScaledProbabilities,
  GetNumberOfIndustries and GenerateIndustries (land/water probability passes,
  forced/weighted placements and builder reset). Added oracle
  generate-industries op (synced/documented) and deterministic flat.sav
  before/after C4/map/INDSTATE/builder golden where Normal-density generation
  adds 11 industries (11 -> 22, wanted_inds 720896 -> 1441792). Extended
  tools/c6-verify replay. Evidence: `C6 INDUSTRY GENERATE OK states=2
  industries=22 builder_ok`; `C6_GENERATE_GOLDENS_DETERMINISTIC`; full C6
  verifier suite passes.

- **C6 custom-density GenerateIndustries increment**: Added
  CommandState custom_industry_number (default 1), custom-density
  GetNumberOfIndustries and oracle set-custom-industry-number. Added
  deterministic flat.sav custom-density (count 5) generation golden: 11 -> 21
  industries, wanted_inds 1376256, before/after C4/map/INDSTATE/builder
  checkpoints; extended tools/c6-verify replay. Evidence:
  `C6 INDUSTRY CUSTOMGEN OK states=2 industries=21 builder_ok`;
  `C6_CUSTOM_GOLDENS_DETERMINISTIC`; full C6 verifier suite passes.

- **C6 farm destructor field-cleanup increment**: Added deterministic
  flat.sav build-farm then editor ClearTile_Industry golden verifying
  Industry::~Industry field ownership cleanup and tile removal with
  before/built/cleared checkpoints and record costs. Extended tools/c6-verify
  replay. Evidence: `C6 INDUSTRY FARMDEL OK record=2 states=3`;
  `C6_FARMDEL_GOLDENS_DETERMINISTIC`; full C6 verifier suite passes.

- **C7 rail map accessors and base CmdBuildRail increment**: Started C7 with
  `docs/port-notes/rail.md` inventory and `engine/rail.blood` porting base
  rail map accessors/reservation/signal helpers, `MakeRailNormal`/
  `MakeRailDepot`, track/slope foundation checks and `CmdBuildSingleRail`
  clear/plain-rail construction; added command 2 dispatch and exposed water
  flooding rail-halftile behaviour. Added deterministic flat.sav 5-command
  rail-build golden and `tools/c7-verify` replay. Evidence:
  `C7 RAIL BUILD OK record=5 map=ok money_ok`;
  `C7_RAIL_BUILD_GOLDENS_DETERMINISTIC`; full suite re-verified.

- **C7 long-track build/remove and single-track removal increment**:
  Ported trackdir/auto-drag validation, `CmdRailTrackHelper`,
  `CmdBuildRailroadTrack`, `CmdRemoveRailroadTrack`, and plain-rail
  `CmdRemoveSingleRail`; wired commands 0/1/3. Added oracle
  `remove-rail`/`remove-rail-long` injection ops and a deterministic
  16-command coast/grass flat golden; extended `tools/c7-verify`. Evidence:
  `C7 RAIL TRACK OK record=16 map=ok money_ok`;
  `C7_RAIL_TRACK_GOLDENS_DETERMINISTIC`; `blood test passed=53 failed=0`.

- **C7 rail depot and ClearTile_Rail increment**: Ported
  `CmdBuildTrainDepot`, `RemoveTrainDepot`, `ClearTile_Rail`,
  `CanBuildDepotByTileh`, depot prices/helpers and command 7 dispatch;
  added Company `avail_railtypes` default rail-only check so unavailable
  railtypes fail like the 1950 corpus. Added deterministic 15-command flat
  depot golden and extended `tools/c7-verify`. Evidence:
  `C7 RAIL DEPOT OK record=15 map=ok money_ok`;
  `C7_RAIL_GOLDENS_DETERMINISTIC`; `blood test passed=54 failed=0`.

- **C7 signal build/convert/copy/remove increment**: Ported signal map
  type/variant/side accessors and tables, `CmdBuildSingleSignal`,
  `CmdRemoveSingleSignal`, signal auto-removal in `CmdBuildSingleRail` and
  signal removal in `CmdRemoveSingleRail`/`ClearTile_Rail`; wired commands
  8/9 and added oracle `remove-signal`. Added deterministic 34-command flat
  signal golden and extended `tools/c7-verify`. Evidence:
  `C7 RAIL SIGNAL OK record=34 map=ok money_ok`;
  `C7_RAIL_GOLDENS_DETERMINISTIC`; `blood test passed=55 failed=0`.

- **C7 rail conversion increment**: Ported `RailConvertCost`, plain/depot
  `CmdConvertRail`, command 15 dispatch and `CmdBuildSingleRail` build-time
  conversion branch; added oracle `convert-rail` and test-setup
  `set-company-avail-railtypes` ops. Added deterministic 21-command
  conversion golden and extended `tools/c7-verify`. Evidence:
  `C7 RAIL CONVERT OK record=21 map=ok money_ok`;
  `C7_RAIL_GOLDENS_DETERMINISTIC`; `blood test passed=56 failed=0`.

- **C7 rail/road level crossing increment**: Added crossing map
  accessors/MakeRoadCrossing and road build/clear costs; implemented rail
  crossing build/remove/convert paths, road-side crossing build and
  ClearTile_Road crossing handling. Added deterministic 23-command crossing
  golden and extended `tools/c7-verify` (town loading + command 26). Evidence:
  `C7 RAIL CROSSING OK record=23 map=ok money_ok`;
  `C7_RAIL_GOLDENS_DETERMINISTIC`; `blood test passed=57 failed=0`.

- **C7 rail/depot slope foundation golden increment**: Added deterministic
  22-command flat slope golden covering six track orientations, four depot
  directions and sloped track stacking; extended `tools/c7-verify`. Evidence:
  `C7 RAIL SLOPE OK record=22 map=ok money_ok`;
  `C7_RAIL_GOLDENS_DETERMINISTIC`; `blood test passed=57 failed=0`.

- **C7 signal track drag/autofill increment**: Ported
  `CmdSignalTrackHelper`, `CmdBuildSignalTrack`, `CmdRemoveSignalTrack`,
  `AdvanceSignalAutoFill`, trackdir bit/reach tables and rail/road/tunnelbridge
  track-status subset; wired commands 114/115 and added oracle
  `build-signal-long`/`remove-signal-long`. Added deterministic 25-command
  flat signal-track golden and extended `tools/c7-verify`. Evidence:
  `C7 RAIL SIGNAL TRACK OK record=25 map=ok money_ok`;
  `C7_RAIL_GOLDENS_DETERMINISTIC`; `blood test passed=58 failed=0`.

- **C7 rail bridge/tunnel construction and conversion increment**: Ported
  `MakeRailBridgeRamp`, `MakeRailTunnel`, `ClearTile_TunnelBridge`,
  `CheckBuildAbove` handlers, rail bridge/tunnel construction paths in
  `CmdBuildBridge`/`CmdBuildTunnel`, tunnelbridge conversion in
  `CmdConvertRail`, command 5/13 replay and oracle build-bridge/build-tunnel.
  Added deterministic 12-command golden and extended `tools/c7-verify`.
  Evidence: `C7 RAIL TUNNEL BRIDGE OK record=12 map=ok money_ok`;
  `C7_RAIL_GOLDENS_DETERMINISTIC`; `blood test passed=59 failed=0`.
- **C7 train/vehicle base and rail-depot build increment**: Added
  `docs/port-notes/trains.md` inventory and runtime engine/vehicle support:
  `engine/engines.blood` loads `content/base/engines.txt` + save `ENGN`
  (`saveload/engine_sl.blood`) and ports `IsEngineBuildable`, `GetPrice`,
  `Engine::GetCost`, `CanCarryCargo`, `GetLifeLengthInDays` and base cargo
  label resolution; `engine/vehicle.blood` ports `Vehicle` defaults/pool,
  unit number use/release and save `VEHS` scalar loading
  (`saveload/vehicle_sl.blood`); `engine/train.blood` ports the
  `CmdBuildVehicle` rail-depot base-engine path and
  `CmdBuildRailVehicle` single-head engine path including cargo/refit
  validation, cost/error/unit-number/RNG behavior and temporary refit
  purchase rollback. Added oracle `build-vehicle-post` + deterministic
  `set-interactive-random` test-setup op (patch synced), deterministic
  12-command flat train-build golden with before/after vehicle state and
  extended `tools/c7-verify` to decode command 34 and compare all oracle
  vehicle lines. Evidence: `C7 TRAIN BUILD OK record=12 map=ok money_ok`;
  `C7_TRAIN_BUILD_GOLDENS_DETERMINISTIC`; `blood test` -> `passed=60
  failed=0`; all prior C7 verifier cases pass.

- **C7 train single-engine sale increment**: Added `CmdSellVehicle` command 35
  single free-standing rail engine subset in `engine/train.blood`
  (buildable/ownership/crashed/stopped-in-depot checks, refund `-value`,
  pool slot/unit-number release, `sell_chain`/`backup_order` behavior),
  command 35 dispatch, oracle `sell-vehicle-post` op (synced), deterministic
  12-command flat `c7_train_sell` golden and c7-verify replay comparing
  before/after oracle vehicle state. Evidence:
  `C7 TRAIN SELL OK record=12 map=ok money_ok`;
  `C7_TRAIN_SELL_GOLDENS_DETERMINISTIC`; `blood test` -> `passed=60 failed=0`.

- **C7 base wagon build and free-wagon sale increment**: Added
  `CmdBuildRailWagon` base free-wagon path (railtype compatibility, depot
  placement, cargo/capacity/dates/RNG, `WAGON|FREE_WAGON` subtype) and
  extended single-vehicle sale to free wagons; identical-free-wagon linking
  is gated until `CmdMoveRailVehicle`. Added deterministic 11-command flat
  `c7_wagon_build` golden (wagons 27/28 PASS/MAIL capacities, costs, sale
  refunds/errors, slot reuse, invalid cargo) and extended `tools/c7-verify`.
  Evidence: `C7 WAGON BUILD OK record=11 map=ok money_ok`;
  `C7_WAGON_BUILD_GOLDENS_DETERMINISTIC`; `blood test` -> `passed=60
  failed=0`.

- **C7 free-wagon consists and engine normalization increment**: Ported
  `Vehicle::SetNext`, `GetFreeWagonsInDepot`, `RemoveFromConsist`,
  `InsertInConsist`, `NormaliseSubtypes`, `NormaliseTrainHead` unit
  assignment, `CmdMoveRailVehicle` whole-chain move subset and
  `NormalizeTrainVehInDepot`; wired same-type free-wagon linking and
  engine `use_free_vehicles` attach, corrected `TrackBits::Depot` to `0x80`.
  Added oracle `dump-vehicle-detail` (`OTTD-VEHICLES 1`, synced and
  documented), deterministic 7-command flat consist golden and c7-verify
  full-detail comparison. Evidence: `C7 WAGON CONSIST OK record=7 map=ok
  money_ok`; `C7_WAGON_CONSIST_GOLDENS_DETERMINISTIC`; `blood test` ->
  `passed=60 failed=0`.

- **C7 chained consist sale increment**: Extended `CmdSellVehicle`/
  `CmdSellRailWagon` to base linked engine/wagon chains (whole-chain or
  single-part detach, per-part refunds, remaining-head subtype normalization,
  front-engine config/unit transfer subset, chain deletion/unit release).
  Added deterministic 10-command flat `c7_consist_sell` golden with mid-run
  `dump-vehicle-detail` snapshots and extended `tools/c7-verify` to compare
  mid and final detail state. Evidence: `C7 CONSIST SELL OK record=10
  map=ok money_ok`; `C7_CONSIST_SELL_GOLDENS_DETERMINISTIC`; `blood test`
  -> `passed=60 failed=0`.

- **C7 train reverse-direction increment**: Added command 41
  `CmdReverseTrainDirection` base subset (single-unit `Flipped` toggle with
  multihead/callback/depot checks; whole-train depot no-op with front/crashed
  checks), oracle `reverse-train-post`, deterministic 12-command flat golden
  and c7-verify detail-state comparison. Evidence: `C7 REVERSE OK record=12
  map=ok money_ok`; `C7_REVERSE_GOLDENS_DETERMINISTIC`; `blood test` ->
  `passed=60 failed=0`.

- **C7 move rail vehicle command increment**: Extended `CmdMoveRailVehicle`
  whole-chain subset to move tail subchains and normalize both source and
  destination heads, added command 39 dispatch and oracle
  `move-rail-vehicle-post`, deterministic 12-command flat golden and
  c7-verify detail comparison. Evidence: `C7 MOVE OK record=12 map=ok
  money_ok`; `C7_MOVE_GOLDENS_DETERMINISTIC`; `blood test` -> `passed=60
  failed=0`.

- **C7 train refit validation increment**: Added command 36
  `CmdRefitVehicle` base validation/no-op path for empty base train refit
  masks, oracle `refit-vehicle-post`, deterministic 12-command flat golden
  and c7-verify detail comparison. Evidence: `C7 REFIT OK record=12 map=ok
  money_ok`; `C7_REFIT_GOLDENS_DETERMINISTIC`; `blood test` -> `passed=60
  failed=0`.

- **C7 train start/stop increment**: Added `GroundVehicle::PowerChanged`
  cached-power subset and command 121 `CmdStartStopVehicle` base train depot
  path (primary/owner/crashed/no-power checks, `Stopped` toggle), oracle
  `start-stop-vehicle-post`, deterministic 12-command flat golden and
  c7-verify detail comparison. Evidence: `C7 START STOP OK record=12 map=ok
  money_ok`; `C7_START_STOP_GOLDENS_DETERMINISTIC`; `blood test` ->
  `passed=60 failed=0`.

- **C7 change service interval increment**: Added service interval clamp,
  default company intervals and command 47 `CmdChangeServiceInt` base train
  path, oracle `change-service-interval-post`, deterministic 14-command flat
  golden and c7-verify detail comparison. Evidence: `C7 SERVICE OK record=14
  map=ok money_ok`; `C7_SERVICE_GOLDENS_DETERMINISTIC`; `blood test` ->
  `passed=60 failed=0`.

- **C7 train consist cache increment**: Ported base non-GRF
  `Train::ConsistChanged`/`CargoChanged`/`PowerChanged`/`UpdateAcceleration`/
  `MarkDirty` cache subset and cargo-spec climate lookup; added oracle
  `dump-vehicle-cache` (`OTTD-VEHICLE-CACHE 1`, synced/documented),
  deterministic 7-command flat golden and c7-verify full cache comparison.
  Evidence: `C7 CACHE OK record=7 map=ok money_ok`;
  `C7_CACHE_GOLDENS_DETERMINISTIC`; `blood test` -> `passed=60 failed=0`.
- **C7 train movement tick increment**: Ported base train tick/movement
  (`Train::Tick`/`TrainLocoHandler`/`UpdateSpeed`/`GetAcceleration`,
  `TrainController` plain-rail/depot motion, `CheckTrainStayInDepot`,
  `VehicleServiceInDepot`, reservations, slope pixel Z/foundations,
  follow-track/`CheckNextTrainTile` plain rail subset, `CallVehicleTicks`
  counters/caches), oracle `vehicle-ticks`/`dump-train-motion` ops,
  deterministic `c7_train_move` golden and c7-verify replay. Evidence:
  `C7 TRAIN MOVE OK record=4 ticks=200 map=ok money_ok`; `blood test` ->
  `passed=60 failed=0`.

- **C7 wagon, reversal and signal movement increments**: Added linked-wagon
  movement, line-end slowdown/flip reversal, `UpdateStatusAfterSwap`/wagon
  advance swap, depot re-entry, conventional signal segment
  exploration/update and red-signal stopping; added deterministic
  `c7_train_move_wagon`, `c7_train_move_reverse`,
  `c7_train_move_reverse_wagon`, `c7_train_move_signal` and
  `c7_train_move_signal_red` goldens. Evidence: corresponding
  `C7 TRAIN MOVE ... OK` verifier outputs; `blood test` -> `passed=60
  failed=0`.

- **C7 curved train movement golden**: Added deterministic 15-command
  `c7_train_move_curve` golden traversing X straight, LOWER curve, Y,
  UPPER curve and X straight with checkpoints every 100 ticks through line
  end reversal and depot return. Evidence: `C7 TRAIN MOVE CURVE OK
  record=15 ticks=600 map=ok money_ok`; `DETERMINISTIC_CURVE`; `blood test`
  -> `passed=60 failed=0`.

- **C7 rail tunnel train movement golden**: Added deterministic 9-command
  1200-tick `c7_train_move_tunnel` golden on flat.sav's natural 5-tile
  inclined tunnel pair (4134->4140, depot 4132 exit east) covering tunnel
  ramp entry, visibility-frame hiding, wormhole traversal, exit, line-end
  reversal, return tunnel traversal and depot return. Evidence:
  `C7 TRAIN MOVE TUNNEL OK record=9 ticks=1200 map=ok money_ok`;
  `DETERMINISTIC_TUNNEL`; `blood test` -> `passed=60 failed=0`.

- **C7 rail bridge train movement increment**: Ported tunnel/bridge
  `GetSlopePixelZ_TunnelBridge`, `GetTileTrackStatus_TunnelBridge`,
  rail tunnel/bridge reservations, `TunnelBridgeIsFree`,
  `PrepareToEnterBridge`, `VehicleEnterTile_TunnelBridge` train subset,
  bridge speed limiting in `Train::GetCurrentMaxSpeed`, `TrainController`
  wormhole traversal, `UpdateStatusAfterSwap` wormhole handling,
  `ClearPathReservation`/`FreeTrainTrackReservation` tunnel/bridge
  branches, wormhole collision scanning and TunnelBridge signal segment
  exploration. Added deterministic 11-command 1200-tick
  `c7_train_move_bridge` golden covering bridge entry, wormhole traversal,
  exit, line-end reversal, return crossing and depot return. Evidence:
  `C7 TRAIN MOVE BRIDGE OK record=11 ticks=1200 map=ok money_ok`;
  `DETERMINISTIC_BRIDGE`; `blood test` -> `passed=60 failed=0`.

- **C7 rail level-crossing movement and barrier increment**: Ported
  `IsTrain`/`TrainOnCrossing` (via active vehicle tile scan matching
  `HasVehicleOnTile`), `TrainApproachingCrossingEnum`/`TrainApproachingCrossing`,
  `CheckLevelCrossing`, `UpdateLevelCrossingTile`, `UpdateLevelCrossing`,
  `UpdateAdjacentLevelCrossingTilesOnLevelCrossingRemoval` and
  `MaybeBarCrossingWithSound`, plus `GetSlopePixelZ_Road` tile-type dispatch
  for train Z updates on crossing tiles. Wired crossing reservation/barrier
  updates into `TryReserveRailTrack`/`UnreserveRailTrack`, rail/road crossing
  build/removal, `TrainCheckIfLineEnds`, `TrainController` leaving a crossing
  tile and `ReverseTrainDirection`. Added deterministic 5-command 1000-tick
  `c7_train_move_crossing` golden checking map checksum, train detail/motion,
  and barrier reservation bits every 10 ticks through crossing entry, pass and
  release. Evidence: `C7 TRAIN MOVE CROSSING OK record=5 ticks=1000
  map=ok money_ok`; `DETERMINISTIC_CROSSING`; `blood test` ->
  `passed=60 failed=0`.

- **C7 signal-chain movement golden**: Added deterministic 10-command
  600-tick `c7_train_move_signals` golden over a block/entry/exit/combo
  presignal chain with train departure, passage, line-end reversal and return,
  sampling state every 10 ticks. No engine changes were needed; the existing
  conventional-signal exploration/state update and `TrainController` paths
  match the oracle map checksums, train detail/motion, RNG and money at all
  61 checkpoints. Evidence: `C7 TRAIN MOVE SIGNALS OK record=9 ticks=600
  map=ok money_ok`; `blood test` -> `passed=60 failed=0`.

- **C7 PBS.1 groundwork and oracle golden**: Added signal-buffer state/drain, station map/reservation accessors, follower/PBS query helpers, `ExtendTrainReservation`, `ChooseTrainTrack` (single-track PBS/quick path plus explicit YAPF failures), `TryPathReserve`, `FreeTrainTrackReservation`, `ClearPathReservation`, `MarkTrainAsStuck`, and wired `CheckNextTrainTile`, `CheckTrainStayInDepot`, `ReverseTrainDirection`, `TrainController` red-signal/PBS hooks, `TrainLocoHandler` stuck/leaving-station branches, `ExploreSegment` station branch, `EnsureNoVehicleOnGround`, and `CmdBuildSingleSignal` reservation/PBS/signal-buffer hooks. Added deterministic 60-file `c7_train_move_pbs` oracle golden (`oracle/scripts/make_c7_train_move_pbs_golden.sh`; determinism diff empty). WIP commit `2c50b49`; verifier branch and golden run follow in the next commit.

- **2026-12-27 C7 PBS.2 straight-line PBS movement golden**: Wired `TrainController` force-proceed/red-signal/PBS reservation hooks, `TrainLocoHandler` stuck/leaving-station/reversing branches, `CheckNextTrainTile` full `ChooseTrainTrack` call, `ReverseTrainDirection` PBS branch, `ExploreSegment` station branch, real `EnsureNoVehicleOnGround`, `CmdBuildSingleSignal` reservation/PBS/signal-buffer hooks, and missing `UpdateSignalsInBuffer()` on command early-return. Added `c7_train_move_pbs` verifier branch (build map/state, before goldens, checkpoints t=0..300 map/vehicles/cache/motion/state). Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> all 31 C7 cases pass including `C7 TRAIN MOVE PBS OK record=7 ticks=300 map=ok money_ok`; `blood test` -> `ok listed=0 picked=60 executed=31 passed=60 failed=0 skipped=0 refused=0 cached=29`.

- **2026-12-27 C7 PBS.3 removal cleanup golden**: Ported `EnsureNoTrainOnTrackBits`, reservation/train lookup and signal-buffer cleanup in `CmdRemoveSingleSignal` and `CmdRemoveSingleRail`, depot reservation/signal-buffer hooks in `CmdBuildTrainDepot`/`RemoveTrainDepot`, signal-buffer notification in `CmdBuildSingleRail`, and `CmdConvertRail` compatibility/train checks, reservation reroute and affected-train `ConsistChanged`. Added deterministic 60-file `c7_pbs_remove` oracle golden (`oracle/scripts/make_c7_pbs_remove_golden.sh`, two reruns 60/60 sha256 identical) and verifier branch. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C7 PBS REMOVE OK record=9 ticks=300 map=ok money_ok` (all 32 C7 cases pass); `blood test` -> `passed=60 failed=0`.

- **2026-12-27 C7 PBS.4 depot edit golden**: Added deterministic 60-file `c7_pbs_depot` oracle golden (`oracle/scripts/make_c7_pbs_depot_golden.sh`, two reruns sha256 identical) covering a failed depot rotation while the train is still on the depot tile, a successful rotation after the train leaves, and depot removal, with map/vehicle/cache/motion checkpoints t=0..300. Added verifier branch. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C7 PBS DEPOT OK record=10 ticks=300 map=ok money_ok` (all 33 C7 cases pass); `blood test` -> `passed=60 failed=0`.

- **2026-12-27 C7 PBS.5 convert-rail reroute golden**: Added deterministic 60-file `c7_pbs_convert` oracle golden (`oracle/scripts/make_c7_pbs_convert_golden.sh`, two reruns sha256 identical) converting reserved rail tile 1489 to monorail while a train is moving on 1490. Fixed `GroundVehicle::GetAcceleration` braking clamp (`std::min(-force - resistance, -10000)`) which affected stuck-train `subspeed`. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C7 PBS CONVERT OK record=8 ticks=300 map=ok money_ok` (all 34 C7 cases pass); `blood test` -> `passed=60 failed=0`.

- **2026-12-27 C7 PBS.6 one-way PBS golden**: Added deterministic 60-file `c7_pbs_oneway` oracle golden (`oracle/scripts/make_c7_pbs_oneway_golden.sh`, two reruns sha256 identical) with PathOneWay signals (type 5) at 1490/1488; verifies one-way PBS signal map bits (`m2` 13/261), reservation handoff and train movement t=0..300. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C7 PBS ONEWAY OK record=7 ticks=300 map=ok money_ok` (all 35 C7 cases pass); `blood test` -> `passed=60 failed=0`.

- **2026-12-27 C7 PBS.7 one-way blocking golden**: Added deterministic 60-file `c7_pbs_oneway_block` oracle golden (`oracle/scripts/make_c7_pbs_oneway_block_golden.sh`, two reruns sha256 identical) with a PathOneWay signal cycled to face against the train (`m3` present 0x04, `m4` red), exercising `HasOnewaySignalBlockingTrackdir`, safe-position stop, line-end reverse and return t=0..300. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C7 PBS ONEWAY BLOCK OK record=7 ticks=300 map=ok money_ok` (all 36 C7 cases pass); `blood test` -> `passed=60 failed=0`.

- **2026-12-27 C7.COL.1 train collision golden**: Extended oracle command injection with `force-train-proceed` (synced in vendor/oracle sources and `oracle/patches/0001-oracle-debug.patch`; oracle rebuilt). Ported `CmdForceTrainProceed`, `DetermineNextTrainForceProceeding`, `Train::Crash`, `TrainCrashed`, `TrainsCrashed`, `Train::ReserveTrackUnderConsist`, `Vehicle::Crash`/`GroundVehicle::Crash` train subset from `src/train_cmd.cpp`, `src/vehicle.cpp`, `src/ground_vehicle.hpp`; added `CargoesPack` passenger-class lookup. Added deterministic 66-file `c7_collision` oracle golden (`oracle/scripts/make_c7_collision_golden.sh`, two reruns sha256 identical) with two trains force-proceeded into one block, checkpoints t=0/30/60/70/80/90/95/96. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C7 COLLISION OK record=12 ticks=96 map=ok money_ok` (all 37 C7 cases pass); `blood test` -> `passed=60 failed=0`.

- **2026-12-27 C7.COL.2 crash animation golden**: Ported `HandleCrashedTrain` RNG/direction-change state subset and `ChangeTrainDirRandomly` from `src/train_cmd.cpp` (effect vehicle creation skipped but its exact RNG consumption preserved; `DeleteLastWagon` beyond state 4440 still explicit gap). Added deterministic 102-file `c7_collision_anim` oracle golden (`oracle/scripts/make_c7_collision_anim_golden.sh`, two reruns sha256 identical) continuing the two-train crash to t=200 with checkpoints t=100/110/120/140/160/200. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C7 COLLISION ANIM OK record=12 ticks=200 map=ok money_ok` (all 38 C7 cases pass); `blood test` -> `passed=60 failed=0`.

- **2026-12-27 C7.COL.3 crash deletion golden**: Ported `DeleteLastWagon` chain/reservation/signal cleanup subset and `HandleCrashedTrain` state>=4440 deletion from `src/train_cmd.cpp` (rail station platform branch left as explicit C11 gap). Added deterministic 85-file `c7_collision_delete` oracle golden (`oracle/scripts/make_c7_collision_delete_golden.sh`, two reruns sha256 identical) with checkpoints through t=4543/4544 where both crashed trains are deleted and signals/reservations clear. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C7 COLLISION DELETE OK record=12 ticks=4544 map=ok money_ok` (all 39 C7 cases pass); `blood test` -> `passed=60 failed=0`.

- **2026-12-27 C8.RV.1 road depot golden**: Ported `CmdBuildRoadDepot`, `RemoveRoadDepot`/`ClearTile_Road` depot branch, `ValParamRoadType` base subset, road depot map accessors and `MakeRoadDepot` from `src/road_cmd.cpp`, `src/road_map.h`, `src/road.cpp`; added command 27 dispatch/verifier decode. Added deterministic 8-file `c8_rv_build` oracle golden (`oracle/scripts/make_c8_rv_build_golden.sh`, two reruns sha256 identical) covering build, no-op same-dir, rotation, invalid direction/roadtype and depot clear. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV BUILD OK record=7 map=ok money_ok`; `blood test` -> `passed=60 failed=0`.

- **2026-12-27 C8.RV.2 road vehicle build golden**: Added `EngineState.roadtype` load, ported `CmdBuildRoadVehicle` base road engine path and `CmdBuildVehicle` road depot branch from `src/roadveh_cmd.cpp`/`src/vehicle_cmd.cpp`, and added deterministic 9-file `c8_rv_build_vehicle` oracle golden (`oracle/scripts/make_c8_rv_build_vehicle_golden.sh`, two reruns sha256 identical) building road engine 116 in depot 1492. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV BUILD VEHICLE OK record=3 map=ok money_ok`; `blood test` -> `passed=60 failed=0`.

- **2026-12-27 C8.RV.3 road start/stop golden**: Extended `CmdStartStopVehicle` (`src/vehicle_cmd.cpp`) to road primary vehicles (front check, no train power check, flip Stopped and zero cur_speed for non-train). Added deterministic 9-file `c8_rv_start_stop` oracle golden (`oracle/scripts/make_c8_rv_start_stop_golden.sh`, two reruns sha256 identical) and verifier branch. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV START STOP OK record=5 map=ok money_ok`; `blood test` -> `passed=60 failed=0`.

- **2026-12-27 C8.RV.4 road vehicle sale golden**: Added `Vehicle.road_state` (set `RVSB_IN_DEPOT` on build), road-aware `vehicle_is_stopped_in_depot`, and the non-train branch of `CmdSellVehicle` from `src/vehicle_cmd.cpp` (refund `-front->value`, release unit id, delete primary vehicle). Added deterministic 9-file `c8_rv_sell` oracle golden (`oracle/scripts/make_c8_rv_sell_golden.sh`, two reruns sha256 identical) and verifier branch. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV SELL OK record=4 map=ok money_ok`; `blood test` -> `passed=60 failed=0`.

- **2026-12-27 C8.RV.5 road service-interval golden**: Extended `CmdChangeServiceInterval` (`src/order_cmd.cpp`) to road front vehicles (same custom-day clamp/reset company default logic). Added deterministic 9-file `c8_rv_service` oracle golden (`oracle/scripts/make_c8_rv_service_golden.sh`, two reruns sha256 identical) covering custom 200-day interval and reset to company default. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV SERVICE OK record=5 map=ok money_ok`; `blood test` -> `passed=60 failed=0`.

- **2026-12-27 C8.RV.6 road refit golden**: Extended `CmdRefitVehicle` (`src/vehicle_cmd.cpp`) to road vehicles with the same depot/ownership/crashed/cargo validation and base zero-refit-mask no-op loop (road expense type on cost). Added deterministic 9-file `c8_rv_refit` oracle golden (`oracle/scripts/make_c8_rv_refit_golden.sh`, two reruns sha256 identical). Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV REFIT OK record=4 map=ok money_ok`; `blood test` -> `passed=60 failed=0`.

- **2026-12-27 C8.RV.7 road build validation errors golden**: Added deterministic 9-file `c8_rv_build_errors` oracle golden (`oracle/scripts/make_c8_rv_build_errors_golden.sh`, two reruns sha256 identical) covering train/ship engines rejected in a road depot (`STR_ERROR_RAIL_VEHICLE_NOT_AVAILABLE + Road`) and build on a non-depot tile. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV BUILD ERRORS OK record=5 map=ok money_ok`; `blood test` -> `passed=60 failed=0`.

- **2026-12-27 C8.RV.8 road depot occupancy errors golden**: Added deterministic 9-file `c8_rv_depot_errors` oracle golden (`oracle/scripts/make_c8_rv_depot_errors_golden.sh`, two reruns sha256 identical) verifying `EnsureNoVehicleOnGround` blocks depot clear and depot rotation while a road vehicle occupies the depot tile (`STR_ERROR_TRAIN_IN_THE_WAY + Road`). Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV DEPOT ERRORS OK record=5 map=ok money_ok`; `blood test` -> `passed=60 failed=0`.

- **2026-12-27 C8.RV.9 road/tram type availability golden**: Corrected base `ValParamRoadType` to only allow Road (flat-save company `avail_roadtypes` excludes Tram), added deterministic 8-file `c8_rv_tram_depot` oracle golden (`oracle/scripts/make_c8_rv_tram_depot_golden.sh`, two reruns sha256 identical) verifying tram depot build/rotate fail and clear no-op. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV TRAM DEPOT OK record=4 map=ok money_ok`; `blood test` -> `passed=60 failed=0`.

- **2026-12-27 C8.RV.10 road track status groundwork**: Ported `GetTileTrackStatus_Road` road transport subset with `_road_trackbits` table, disallowed-direction multipliers, road-works suppression, crossing barred red-signal masking and depot direction filtering from `src/road_cmd.cpp`; added Blood unit test verifying ROAD_X, disallowed directions and depot trackdir bits (`blood test` -> `passed=61 failed=0`). Full road movement/depot-exit tick still pending `_road_drive_data` extraction and road vehicle cache/state.

- **2026-12-27 C8.RV.10 road drive data extraction**: Added `tools/extract-roadveh-movement.py` generating `engine/road_veh_data.blood` from `src/table/roadveh_movement.h` (road/tram `_road_drive_data`, 384 entries) with `road_drive_entry(tram, idx, frame)` lookup; added unit test for road/tram depot start frame 6 (road (9,9), tram (14,5)). `blood test` -> passed=62 failed=0. Movement controller still pending.

- **2026-12-27 C8.RV.11 road depot-exit/straight-road movement golden**: Added road vehicle fields (`road_frame`, `road_type`, `compatible_roadtypes`, `reverse_ctr`, `overtaking`, `overtaking_ctr`), engine road `tractive_effort`/`air_drag` load, realistic road cache setup on build, and ported `RoadVehicle::Tick`/`RoadVehController`/`RoadVehLeaveDepot`/`IndividualRoadVehicleController` depot-exit/straight-road subset plus `RoadFindPathToDest` no-destination random track selection and `GetAcceleration`/`UpdateSpeed`/`GetCurrentMaxSpeed` from `src/roadveh_cmd.cpp`/`src/ground_vehicle.cpp`. Fixed drive-data diagdir mapping to OpenTTD NE=0/SE=1/SW=2/NW=3. Added deterministic 47-file `c8_rv_move` oracle golden (`oracle/scripts/make_c8_rv_move_golden.sh`, two reruns sha256 identical) with checkpoints t=0..60. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV MOVE OK record=8 ticks=60 map=ok money_ok`; `blood test` -> `passed=62 failed=0`.

- **2026-12-27 C8.RV.12 road dead-end turn-around golden**: Ported `RDE_TURNED`/`RvRev` reversing drive-data handling in `IndividualRoadVehicleController` and corrected reverse table to RvRev NE/SE/SW/NW (6/7/14/15) plus reversing max-speed check (`(state & 7) >= 6`) from `src/roadveh_cmd.cpp`. Added deterministic 107-file `c8_rv_reverse` oracle golden (`oracle/scripts/make_c8_rv_reverse_golden.sh`, two reruns sha256 identical) with dead-end at tile 1490 and checkpoints t=0..160 through turn-around. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV REVERSE OK record=6 ticks=160 map=ok money_ok`; `blood test` -> `passed=62 failed=0`.

- **2026-12-27 C8.RV.13 road curve movement golden**: Added deterministic 95-file `c8_rv_curve` oracle golden (`oracle/scripts/make_c8_rv_curve_golden.sh`, two reruns sha256 identical) with corner tile 1490 (SW|SE bits) and checkpoints t=0..140 verifying direction changes/drive-data curve movement; tile-boundary random path choice into the next Y tile diverges after t=140 (documented gap, `RoadFindPathToDest` random track selection needs investigation). Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV CURVE OK record=8 ticks=140 map=ok money_ok`; `blood test` -> `passed=62 failed=0`.

- **2026-12-27 C8.RV.13 follow-up full curve golden t=0..240**: Fixed `RoadFindPathToDest` to mask trackdirs by `DiagdirReachesTrackdirs(enterdir)` before no-destination random selection (still consuming one `RandomRange(count)` call as C++) and corrected road reverse start frame to 0 (RDE_TURNED uses 1). Full 155-file `c8_rv_curve` golden now passes through t=240 including corner->Y tile entry and dead-end turn-around. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV CURVE OK record=8 ticks=240 map=ok money_ok`; `blood test` -> `passed=62 failed=0`.

- **2026-12-27 C8.RV.14 road return-path and depot-entry code**: Added `VehicleEnterTile_Road` depot-stop detection (frame 11 + `_roadveh_enter_depot_dir`) and road `VehicleEnterDepot` subset (`Hidden`, `Stopped`/`depot_unstop`, service, one random) in `engine/road.blood`; allowed normal entry onto depot tile. Added deterministic 38-file `c8_rv_depot` oracle golden (`oracle/scripts/make_c8_rv_depot_golden.sh`, two reruns sha256 identical) verifying return path to dead-end through t=300; RNG divergence after t=300 (X-road turn-around/return) remains documented gap. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV DEPOT RETURN OK record=6 ticks=300 map=ok money_ok`; `blood test` -> `passed=62 failed=0`.

- **2026-12-27 C8.RV.14 follow-up full depot-return golden t=0..620**: Fixed `VehicleEnteredDepotThisTick` post-loop to reset `Stopped` for road vehicles with `depot_unstop`; extended deterministic 137-file `c8_rv_depot` golden through t=620 verifying dead-end turn-around, return along X road, depot entry (Hidden/Stopped), immediate depot re-exit and second departure. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV DEPOT RETURN OK record=6 ticks=620 map=ok money_ok`; `blood test` -> `passed=62 failed=0`.

- **2026-12-27 C8.RV.15 road tunnel groundwork**: Fixed `calc_closest_town_engine` to use Manhattan distance (`CalcClosestTownFromTile`) instead of squared Euclidean (fixes road tile town IDs). Added road tunnel track-status tunnelbridge support and road `VehicleEnterTile_TunnelBridge` wormhole entry/exit subset in `engine/road.blood`; added deterministic 23-file `c8_rv_tunnel` oracle golden (`oracle/scripts/make_c8_rv_tunnel_golden.sh`, two reruns sha256 identical) verifying tunnel construction + depot/road approach through t=100. Divergence at t=150 during tunnel ramp entry remains documented gap. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV TUNNEL OK record=9 ticks=100 map=ok money_ok`; `blood test` -> `passed=62 failed=0`.

- **2026-12-27 C8.RV.15 follow-up full road tunnel golden t=0..600**: Fixed `get_tile_track_status_road` tunnelbridge trackdirs to convert diag track to trackbit before `track_bits_to_trackdir_bits` (was returning 0 causing turnaround at tunnel ramp), and added unit test. Extended deterministic 83-file `c8_rv_tunnel` golden through t=600 verifying tunnel construction, approach, wormhole entry/exit, dead-end turn-around and return. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV TUNNEL OK record=9 ticks=600 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.16 road bridge groundwork**: Added road bridge branch in `VehicleEnterTile_TunnelBridge` (speed limit, `PrepareToEnterBridge`, wormhole entry/exit state) and deterministic 17-file `c8_rv_bridge` oracle golden (`oracle/scripts/make_c8_rv_bridge_golden.sh`, two reruns sha256 identical) verifying road bridge construction and approach through t=100. Divergence at bridge ramp t=200 (z/position/speed 18 vs17, 908 vs909, 64 vs63) remains documented gap. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV BRIDGE OK record=12 ticks=100 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.16 follow-up full road bridge golden t=0..800**: Added road z/inclination update (`UpdateZPositionAndInclination`/`UpdateZPosition` fast path with `GoingUp/GoingDown` gv_flags) and bridge speed limit in `RoadVehicle::GetCurrentMaxSpeed` (`state == Wormhole` visible, `GetBridgeSpec()->speed * 2`). Extended deterministic 59-file `c8_rv_bridge` golden through t=800 verifying ramp approach, bridge wormhole traversal, exit, dead-end turn-around and return. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV BRIDGE OK record=12 ticks=800 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.17 road moving stop/start golden**: Added deterministic 29-file `c8_rv_stop` oracle golden (`oracle/scripts/make_c8_rv_stop_golden.sh`, two reruns sha256 identical) with commands stopping a moving road vehicle at t=100 (`Stopped`, cur_speed 0) and restarting at t=150, verifying `CmdStartStopVehicle` road branch and `RoadVehController` stopped branch through t=250. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV STOP OK record=10 ticks=250 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.18 road turn-around command golden**: Added oracle `turn-road-vehicle-post` injection (synced vendor/oracle sources + `oracle/patches/0001-oracle-debug.patch`; oracle rebuilt), ported `CmdTurnRoadVeh` command 70 (`src/roadveh_cmd.cpp`) and verifier decode, and added deterministic 35-file `c8_rv_turn` oracle golden (`oracle/scripts/make_c8_rv_turn_golden.sh`, two reruns sha256 identical) verifying turn command on a moving road vehicle, boundary reverse_ctr turn-around, return to depot and re-departure through t=350. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV TURN OK record=9 ticks=350 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.19 road turn-around validation errors golden**: Added deterministic 9-file `c8_rv_turn_errors` oracle golden (`oracle/scripts/make_c8_rv_turn_errors_golden.sh`, two reruns sha256 identical) verifying `CmdTurnRoadVeh` rejects a vehicle in depot and invalid vehicle ID with no state change. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV TURN ERRORS OK record=5 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.20 road refit validation errors golden**: Added deterministic 9-file `c8_rv_refit_errors` oracle golden (`oracle/scripts/make_c8_rv_refit_errors_golden.sh`, two reruns sha256 identical) verifying `CmdRefitVehicle` rejects invalid cargo 64 and invalid vehicle ID 999 for road vehicles. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV REFIT ERRORS OK record=5 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.21 road level-crossing wait golden**: Added deterministic 77-file `c8_rv_crossing_wait` oracle golden (`oracle/scripts/make_c8_rv_crossing_wait_golden.sh`, two reruns sha256 identical) with train stopped on a road/rail crossing tile and a road vehicle approaching/stopping before the barred crossing, checkpoints t=0..210. Also filtered oracle save effect vehicles (type 4) from non-train vehicle detail comparisons. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV CROSSING WAIT OK record=12 ticks=210 map=ok money_ok`; `blood test` -> `passed=63 failed=0`. Divergence at t=220 (RNG) documented gap.

- **2026-12-27 C8.RV.22 road crossing crash golden**: Fixed `RoadFindPathToDest` no-destination order to pick a random trackdir from the masked trackdir set before `FilterRedSignal` (matching C++ RNG consumption while waiting at a barred crossing), extended `c8_rv_crossing_wait` verification through t=250, and ported `RoadVehCheckTrainCrash`/`RoadVehCrash`/`RoadVehicle::Crash`/`RoadVehIsCrashed`/`RoadVehSetRandomDirection`/`DeleteLastRoadVeh` (with road `crashed_ctr`). Added deterministic 114-file `c8_rv_crash` oracle golden (`oracle/scripts/make_c8_rv_crash_golden.sh`) covering approach, stopped road vehicle on crossing, train collision at t=135, crash status/direction randomisation, and deletion at t=2368 through t=2380. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV CROSSING WAIT OK record=12 ticks=250 map=ok money_ok` and `C8 RV CRASH OK record=12 ticks=2380 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.23 road vehicle following/overtaking golden**: Ported `FindClosestBlockingRoadVeh`, `RoadVehFindCloseTo`, `CheckRoadBlockedForOvertaking`, `RoadVehCheckOvertake`, road `blocked_ctr`, and overtaking timeout handling in `IndividualRoadVehicleController`; wired blocking checks into depot exit, wormhole, next-tile, turn-around and normal movement. Added deterministic 83-file `c8_rv_overtake` oracle golden (`oracle/scripts/make_c8_rv_overtake_golden.sh`) with two buses leaving the same depot, following each other, stopping the leading bus at t=100, and the trailing bus overtaking on the opposite lane through t=400. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV OVERTAKE OK record=11 ticks=400 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.24 road tunnel following/blocking golden**: Added deterministic 74-file `c8_rv_tunnel_follow` oracle golden (`oracle/scripts/make_c8_rv_tunnel_follow_golden.sh`) with two buses leaving the same depot and following each other through a road tunnel, verifying `RoadVehFindCloseTo` wormhole/tile-occupancy blocking and exit through t=600. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV TUNNEL FOLLOW OK record=11 ticks=600 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.25 road bridge following/blocking golden**: Added deterministic 54-file `c8_rv_bridge_follow` oracle golden (`oracle/scripts/make_c8_rv_bridge_follow_golden.sh`) with two buses leaving one depot and following through a road bridge, verifying wormhole occupancy blocking, bridge speed limit and exit through t=800. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV BRIDGE FOLLOW OK record=14 ticks=800 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C11.RS.1 road stop map accessors + CmdBuildRoadStop build golden**: Added `engine/station.blood` with station type constants, `Station` state, `MakeStation`/`MakeRoadStop`/`MakeDriveThroughRoadStop`, station road-stop map accessors, authority/joining-station checks, and base `CmdBuildRoadStop` (command 22) including station creation RNG consumption and cost/clear/road-overbuild branches; added `stations` to `CommandState` and verifier command-22 decoding. Added deterministic 8-file `c11_road_stop_build` oracle golden (`oracle/scripts/make_c11_road_stop_build_golden.sh`) covering normal bus stop, drive-through truck stop, drive-through bus stop over existing road, and rejection of normal stop on road, comparing final map/money/RNG. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C11 ROAD STOP BUILD OK record=7 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C11.RS.2 road stop clear/removal golden**: Added `RemoveRoadStop`/`CanRemoveRoadWithStop`/`ClearTile_Station` road-stop subset and wired `TILE_STATION` into `clear_tile_proc`, with clear-station bus/truck prices. Added deterministic 8-file `c11_road_stop_clear` oracle golden (`oracle/scripts/make_c11_road_stop_clear_golden.sh`) building normal bus, drive-through truck and drive-through bus stops then clearing all three, comparing final map/money/RNG. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C11 ROAD STOP CLEAR OK record=8 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C11.RS.3 remove-road-stop command 23 golden**: Added oracle `remove-road-stop` injection (synced vendor/oracle sources + regenerated `oracle/patches/0001-oracle-debug.patch`, oracle rebuilt), ported `CmdRemoveRoadStop`/`RemoveGenericRoadStop` command 23 including drive-through road restoration and tram-owner remap, and added deterministic 8-file `c11_road_stop_remove` oracle golden (`oracle/scripts/make_c11_road_stop_remove_golden.sh`) covering normal bus removal, drive-through truck removal keeping road, and drive-through bus removal with road removed. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C11 ROAD STOP REMOVE OK record=8 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.26 road drive-through station tile traversal golden**: Added station road-stop track status in `GetTileTrackStatus_Road` (bay and drive-through axis/dir), station `GetSlopePixelZ` max-z branch, and foundation cost in `CmdBuildRoadStop`. Added deterministic 63-file `c8_rv_station_drive` oracle golden (`oracle/scripts/make_c8_rv_station_drive_golden.sh`) with a bus driving across a drive-through truck stop tile (mismatched stop type so no loading stop) through t=200, verifying station tile pathfinding/positions/speed/RNG. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV STATION DRIVE OK record=9 ticks=200 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.27 matching drive-through bus stop entry/loading golden**: Added vehicle `load_unload_ticks`/`LoadingFinished`, station `loading_vehicle`, CallVehicleTicks pre-loop loading tick decrement, drive-through stop state bit `RVS_IN_DT_ROAD_STOP` on frame 0, stop frame 11 `RVS_ENTERED_STOP`/`OT_LOADING`/`cur_speed=0`/`refit_cap=cargo_cap` and immediate leave-station sequence. Added deterministic 63-file `c8_rv_station_stop` oracle golden (`oracle/scripts/make_c8_rv_station_stop_golden.sh`) with a bus driving across a matching drive-through bus stop through t=200. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV STATION STOP OK record=9 ticks=200 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.28 two-bus drive-through stop golden**: Added deterministic 113-file `c8_rv_station_stop2` oracle golden (`oracle/scripts/make_c8_rv_station_stop2_golden.sh`) with two buses leaving one depot and sequentially stopping/loading at the same matching drive-through bus stop through t=400, verifying multi-vehicle following, per-vehicle stop frame timing and loading/leave sequence. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV STATION STOP2 OK record=11 ticks=400 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.29 simultaneous opposite-direction drive-through stop golden**: Replaced station scalar `loading_vehicle` with `loading_vehicles` vector and added station add/remove helpers; CallVehicleTicks decrements all active loading vehicles. Added deterministic 88-file `c8_rv_station_both` oracle golden (`oracle/scripts/make_c8_rv_station_both_golden.sh`) with two buses from opposite depots arriving at the same drive-through bus stop simultaneously (both at speed 0 on the stop tile), loading and leaving through t=300. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV STATION BOTH OK record=13 ticks=300 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.30 multi-tile drive-through stop continuation golden**: Added `IsDriveThroughRoadStopContinuation` and stop-frame continuation skip (advance frame/position/inclination instead of stopping on the first tile of a contiguous stop), verifying buses only load at the last tile of a two-tile drive-through stop. Added deterministic 88-file `c8_rv_station_cont` oracle golden (`oracle/scripts/make_c8_rv_station_cont_golden.sh`) through t=300. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV STATION CONT OK record=9 ticks=300 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.31 RoadStop occupancy/bays/entrances state + dump golden**: Added oracle `dump-roadstop-state` (`OTTD-ROADSTOPS 1`) instrumentation (synced vendor/oracle sources + regenerated patch, oracle rebuilt), ported RoadStop state/counters (`status` bays/base-entry/entry-busy, east/west entry length+occupied), drive-through entry/leave occupancy updates, bay enter/leave allocation helpers, and continuation state preservation. Added deterministic 38-file `c8_rv_station_occ` oracle golden (`oracle/scripts/make_c8_rv_station_occ_golden.sh`) verifying both opposite-direction buses occupy east/west entries by 8 units at t=180/200 and release to 0 by t=220. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV STATION OCC OK record=13 ticks=300 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.32 bay road-stop entry/stop frame golden**: Extended road drive-data extraction to all 64 road/tram entries including `_rv_station_*` bay drive data; implemented `RoadFindPathToDest` bay stop orientation/owner/type/free-bay checks, bay stop frame table and `RVS_IN_ROAD_STOP` stop-frame block (entered-stop bit, `last_station_visited`, entrance-busy set), and fixed oracle `dump-roadstop-state` for bay stops (null entries). Added deterministic 135-file `c8_rv_station_bay` oracle golden (`oracle/scripts/make_c8_rv_station_bay_golden.sh`) with a bus entering, traversing and leaving a bay stop with bay0 allocated/entrance busy (status 130) and release back to status 3 through t=400. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV STATION BAY OK record=9 ticks=400 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.33 bay-stop loading with explicit station order golden**: Added oracle `road-order-station` injection (synced vendor/oracle sources + regenerated patch, oracle rebuilt), ported base `CmdInsertOrder` command 46 single GOTO_STATION order storage/validation, `ProcessOrders` single-order destination setup, `RoadFindPathToDest` single-track destination branch, bay stop ordered BeginLoading path (entrance busy clear, TimetableStarted flag, current_order_time reset, loading/leave), and verifier command-46 decoding. Added deterministic 135-file `c8_rv_station_bay_order` oracle golden (`oracle/scripts/make_c8_rv_station_bay_order_golden.sh`) with a bus ordered to station0, stopping/loading at the bay stop (speed 0 then 4, vehicle_flags 9, refit_cap 31, roadstop status 130 then 3) through t=400. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV STATION BAY ORDER OK record=10 ticks=400 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.34 multi-order station cycling golden**: Extended oracle `road-order-station` with optional insert position, added two-order scalar order list fields (`order_count`, `order_index`, `order_dest0/1`), `CmdInsertOrder` insertion shifting, `ProcessOrders` current-order selection by index, order-index increment on `LeaveStation`, and TimetableStarted flag for ordered drive-through loading. Added deterministic 195-file `c8_rv_station_orders` oracle golden (`oracle/scripts/make_c8_rv_station_orders_golden.sh`) with a bus ordered to two drive-through stations, stopping/loading at both, reversing at the road end and cycling back through t=600. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV STATION ORDERS OK record=13 ticks=600 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.35 skip-to-order command golden**: Added oracle `skip-to-order` injection (synced vendor/oracle sources + regenerated patch, oracle rebuilt), ported `CmdSkipToOrder` command 44 two-order subset (leave loading if needed, set order_index), verifier command-44 decoding, and fixed HandleLoading order-index increment to only advance when current order destination matches last_station_visited plus TimetableStarted only at order index 0. Added deterministic 177-file `c8_rv_station_skip` oracle golden (`oracle/scripts/make_c8_rv_station_skip_golden.sh`) with two drive-through stations and skip to order1 at tick100 through t=600. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV STATION SKIP OK record=14 ticks=600 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.36 delete-order command golden**: Added oracle `delete-order` injection (synced vendor/oracle sources + regenerated patch, oracle rebuilt), ported `CmdDeleteOrder` command 45 two-order subset with index adjustment, verifier command-45 decoding, and `GetOrderStationLocation` last_station_visited invalidation when re-targeting the last visited station. Added deterministic 177-file `c8_rv_station_delete` oracle golden (`oracle/scripts/make_c8_rv_station_delete_golden.sh`) deleting order0 at tick100 and verifying return/stop cycling through t=600. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV STATION DELETE OK record=14 ticks=600 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.37 modify-order command golden**: Added oracle `modify-order` injection (synced vendor/oracle sources + regenerated patch, oracle rebuilt), ported `CmdModifyOrder` command 43 MOF_NON_STOP two-order subset, stored per-order non-stop flags, verifier command-43 decoding, and drive-through stop `ShouldStopAtStation` non-stop flag check. Added deterministic 177-file `c8_rv_station_modify` oracle golden (`oracle/scripts/make_c8_rv_station_modify_golden.sh`) modifying order1 to non-stop and skipping order1 at tick100, verifying station0 is skipped and station1 stops/cycles through t=600. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV STATION MODIFY OK record=15 ticks=600 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.38 modify-order FullLoad golden**: Extended `CmdModifyOrder` with MOF_LOAD (load type) and per-order order flags storage; CallVehicleTicks loading tick now evaluates FullLoad/FullLoadAny cargo capacity before setting LoadingFinished, keeping the bus waiting indefinitely with no cargo. Added deterministic 195-file `c8_rv_station_full_load` oracle golden (`oracle/scripts/make_c8_rv_station_full_load_golden.sh`) modifying order1 to FullLoad before departure, verifying station0 load/leave and permanent wait at station1 (speed 0, vehicle_flags 8) through t=600. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV STATION FULL LOAD OK record=14 ticks=600 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.39 station cargo loading quantities golden**: Added oracle `station-add-cargo` injection with recorded `event station-add-cargo` line and `dump-station-cargo` (`OTTD-STATIONCARGO 1`) instrumentation (synced vendor/oracle sources + regenerated patch, oracle rebuilt). Ported Station goods waiting vector, loading from station cargo into vehicle (base load amount 5, road gradual wait 20 ticks, StopLoading flag, refit_cap, NewCargo 2x Random trigger), and verifier station-cargo comparator/event replay. Added deterministic 226-file `c8_rv_station_cargo` oracle golden (`oracle/scripts/make_c8_rv_station_cargo_golden.sh`) loading 3 passengers at station0 (waiting 3 -> 0, vehicle cargo 3, flags 72 then 9) through t=600. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV STATION CARGO OK record=13 ticks=600 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.40 order flags modify-order golden**: Extended `CmdModifyOrder` for MOF_UNLOAD (bits0-2, values 0/1/2/4, rejects GoVia) and GoVia reset semantics on MOF_NON_STOP (clears load/unload when bit 0x02 set) plus MOF_LOAD GoVia rejection. Added oracle `dump-order-state` (`OTTD-ORDERS 1`) instrumentation synced into vendor/oracle sources and regenerated patch; oracle rebuilt. Added deterministic 25-file `c8_rv_station_order_flags` golden with 39 recorded commands covering valid/invalid non-stop/unload/load modifications and order-state dumps. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV STATION ORDER FLAGS OK record=39 ticks=0 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.41 cargo unloading transfer golden**: Ported PrepareUnload CargoUnloading flag (Transfer/Unload on non-accepting stations), gradual unload slice (5), transfer to station cargo waiting, Empty vehicle randomisation trigger (1x Random), minimal CargoPacket metadata (first station/source tile/travelled vector/periods/feeder share), GetTransportedGoodsIncome/BigMulS/PayTransfer (75% feeder share), and CargoPayment visual transfer finalization into profit_this_year. Added deterministic 226-file `c8_rv_station_unload_transfer` golden through t=600. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV STATION UNLOAD TRANSFER OK record=14 ticks=600 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.42 NoUnload golden**: Added deterministic 226-file `c8_rv_station_no_unload` golden (loaded bus stops at second station with order unload=NoUnload; cargo remains 3, profit 0, no transfer) and verifier coverage. No engine code changes needed; validates PrepareUnload NoUnload guard and CargoUnloading behavior. Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV STATION NO UNLOAD OK record=14 ticks=600 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C8.RV.43 station acceptance + UnloadIfPossible delivery golden**: Added oracle `dump-station-acceptance` (`OTTD-STATIONACCEPT 1`) instrumentation synced into vendor/oracle sources and regenerated patch; oracle rebuilt. Ported station spread tracking and UpdateStationAcceptance/GetAcceptanceAroundStation base subset (bus/truck catchment radius 3, house default cargo acceptance over catchment, facility class gating), verifier houses pack loading and acceptance comparator. Ported UnloadIfPossible/Unload accepted final-delivery staging and CargoPayment route/visual profit finalization (company money + vehicle profit). Added deterministic 200-file `c8_rv_station_accept_deliver` golden on flat save house-adjacent stops (station masks 1; 3 passengers delivered at station1, profit 512, station waiting 0). Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C8 RV STATION ACCEPT DELIVER OK record=13 ticks=460 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C11.RS.4 industry station acceptance golden**: Ported AddAcceptedCargo_Industry default tile-spec subset (label/ca slots 0..2, skips NewGRF callbacks and AcceptsAllCargo tiles pending industry accepted list), wired into UpdateStationAcceptance catchment for TILE_INDUSTRY, and loaded industries content pack in verifier. Added deterministic 13-file `c11_station_industry_accept` golden building truck stops near flat-save oil industry tile 2264 (both station masks 8 = OIL_ acceptance 8). Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C11 STATION INDUSTRY ACCEPT OK record=9 ticks=0 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C11.RS.5 station ratings/decay golden**: Added oracle `station-ticks` and `dump-station-ratings` (`OTTD-STATIONRATINGS 1`) instrumentation synced into vendor/oracle sources, regenerated patch and rebuilt oracle. Ported Station goods rating fields (rating/pickup/last_speed/last_age/max_waiting/rating flag), initial time_since_load/unload 255, transfer Rating marking, loading/unloading stats updates, UpdateStationRating base subset (clamp step ±2, waiting truncation/random branches, decay), and station_ticks small/big tick driver. Added deterministic 29-file `c11_station_rating` golden with transfer setup + 4x185 station ticks (station1 rating 175->177->179->181->179 as pickup passes 3). Evidence: `/tmp/c7_verify /workspace/openttd-blood` -> `C11 STATION RATING OK record=14 ticks=1080 map=ok money_ok`; `blood test` -> `passed=63 failed=0`.

- **2026-12-27 C11.RS.6-RS.8 industry delivery, mixed labels, cargo weight**: Added oracle dump-industry-cargo instrumentation (synced vendor/oracle + patch, oracle rebuilt). Ported station industries_near tracking, station always_accepted mask, climate-aware cargo label/mixed-label resolution, AcceptsAllCargo tile support, DeliverGoods/DeliverGoodsToIndustry, TriggerIndustryProduction base subset, and road CargoChanged weight/slope/axle/max_te recalculation on cargo change. Added deterministic c11_station_industry_delivery (13 cmds, ticks=300; OIL_ truck delivers 3 to oil refinery, profit 768, industry accepted history/produced waiting update) and c11_station_mixed_accept (5 cmds; factory tiles accept GRAI/LVST/STEL mask 592) goldens. Evidence: /tmp/c7_verify exit=0; blood test passed=63 failed=0.

- **2026-12-27 C8.RV.44 build-time road refit no-op golden**: Removed Malformed stub for road CmdBuildVehicle refitting; base road vehicles have no refit mask beyond default cargo and CmdRefitVehicle is a cost-0 no-op. Added deterministic c8_rv_build_refit golden (build bus with cargo2 arg, vehicle remains cargo_type 0). Evidence: /tmp/c7_verify exit=0; blood test passed=63 failed=0.

- **2026-12-27 C8.RV.45 full road order list golden**: Moved vehicle order storage to CommandState.vehicle_orders Vec<Vec<OrderEntry>> (keeping Vehicle copyable) and migrated insert/skip/delete/modify, road ProcessOrders/loading/stop frames, train loading flags, and verifier order-state comparison to arbitrary-length lists. CmdInsertOrder now inserts at any index with C++ index update rules; CmdDeleteOrder supports arbitrary deletion and sel_ord>=count declone; CmdModifyOrder updates any order. Added deterministic c8_rv_order_list golden (21 cmds: 5-order list, insert middle, modify unload/nonstop, skip, delete, declone). Evidence: /tmp/c7_verify exit=0; blood test passed=63 failed=0.

- **2026-12-27 C8.RV.46/C11.RS.9 order cycling + multi-packet cargo**: Added deterministic c8_rv_order_cycle (3-order road cycle through station0/1/0, ticks=600) and c11_station_multipacket (two cargo origins at station1, transfer + 5/2 gradual load slices, two vehicle packets, profit 256, ticks=460) goldens. Implemented CargoPacket lists per station cargo and per vehicle (CommandState.vehicle_cargo_packets), packet merge/append/load split/transfer/deliver paths, and fixed gradual slice StopLoading condition (loaded==slice cap does not set StopLoading). Evidence: /tmp/c7_verify exit=0; blood test passed=63 failed=0.

- **2026-12-27 C7.RS.1 reverse_at_signals=true golden**: Added oracle set-pf-settings script op (sync patch, rebuilt oracle), CommandState pf settings defaults/getters, and ported train red-signal reverse wait counters (oneway/twoway thresholds with DAY_TICKS*2), PBS block guard, and stuck train wait_for_pbs_path/path_backoff_interval logic. Added deterministic c7_reverse_at_signals golden (two trains, red block signal, train5 reverses after wait_oneway threshold and repeats). Evidence: /tmp/c7_verify exit=0; blood test passed=63 failed=0.

- **2026-12-27 C7.MT.1 parallel multi-track signal golden**: Added deterministic c7_train_move_multitrack golden with two parallel rail lines/depots/signals/trains through t=400. Evidence: /tmp/c7_verify exit=0; blood test passed=63 failed=0.

- **2026-12-27 C7.MT.2 crossover multi-track signal golden**: Added deterministic c7_train_move_multitrack_crossover golden with two parallel land rail lines connected by a vertical crossover, signals on both entry tracks, and two trains; second train correctly stops at red signal while first traverses shared block. Evidence: /tmp/c7_verify exit=0; blood test passed=63 failed=0.

- **2026-12-27 M1 Order/OrderList real structure**: Replaced `OrderEntry` and the side `CommandState.vehicle_orders: Vec<Vec<OrderEntry>>` with the real `Order` fields (`type`, `flags`, `dest`, `refit_cargo`, `wait_time`, `travel_time`, `max_speed`) and `OrderList` (`num_manual_orders`, `num_vehicles`, `first_shared`, `orders`, `old_order_index`, `timetable_duration`, `total_duration`) stored in `CommandState.order_lists`; `Vehicle` now carries `current_order: Order`, `orders: OrderListID`, `cur_real_order_index`, `cur_implicit_order_index`. Ported real order-index update rules for insert/skip/delete and order cycling. Evidence: `/tmp/c7_verify /workspace/openttd-blood` exit=0; `blood test` passed=64 failed=0.

- **2026-12-27 M1 GoodsEntry/CargoPacket/StationCargoList/VehicleCargoList**: Replaced the parallel station cargo vectors (`goods_waiting`, `goods_meta`, `goods_packets`, ratings/pickup/speed/age/max-waiting) with `Vec<GoodsEntry>` using real `status`, `time_since_pickup`, `rating`, `last_speed`, `last_age`, `max_waiting_cargo`, `amount_fract` and `StationCargoList`; `CargoPacket` now has real `Source`, `count: u16`, `periods_in_transit`, `feeder_share`, `source_xy`, `travelled`, `first_station`, `next_hop` fields. Replaced `CommandState.vehicle_cargo_packets` side vector with `vehicle_cargo_lists: Vec<VehicleCargoList>` referenced from `Vehicle.cargo_list`. Evidence: `/tmp/c7_verify /workspace/openttd-blood` exit=0; `blood test` passed=64 failed=0.

- **2026-12-27 M1 RoadStop real Entry/Entries fields**: Replaced flat `east_len/east_occ/west_len/west_occ` fields with `RoadStopEntry { length, occupied }` nested in `RoadStopEntries { east, west }` and added `next`; road-stop enter/leave and verifier dump use the real nested fields. Evidence: `/tmp/c7_verify` exit=0.

- **2026-12-27 M1 station acceptance in GoodsEntry.status**: Moved the station acceptance mask from a separate `goods_acceptance` field into `GoodsEntry.status` `Acceptance` bit; `station_accepts_cargo` and `station_goods_acceptance` derive from GoodsEntry as in station_base.h. Removed unused Vehicle scalar cargo metadata fields. Evidence: `/tmp/c7_verify` exit=0.

- **2026-12-27 M1 remove Vehicle.cargo_count stand-in**: Cargo amount is now derived from `VehicleCargoList.count` via `vehicle_cargo_count`; capacity changes truncate packets through `vehicle_cargo_truncate`; save load reconstructs the vehicle cargo packet. Evidence: `/tmp/c7_verify` exit=0; `blood test` passed=64 failed=0.

- **2026-12-27 M2 OTTN savegame writer foundation**: Added `write_savegame_none` (decompress OTTX chunk stream and emit an uncompressed OTTN container with the original version bytes) and `read_raw_chunks`; added `tools/save-rewrite`. Evidence: `/tmp/save_rewrite oracle/saves/flat.sav /tmp/flat_ottn.sav` -> `wrote OTTN 243485 chunks ...`; oracle `load-raw /tmp/flat_ottn.sav` + `dump-map` is byte-identical to `oracle/saves/flat.map` (`MAP_IDENTICAL`).

- **2026-12-27 V1 fndiff harness**: Added `tools/fndiff` (C++ harness linked against `random_func.cpp.o` + Blood counterpart) comparing 10,000 Randomizer::Next/ScaleToLimit cases with edge limits 0/1/0xFFFFFFFF; output `FNDIFF OK case=rng lines=10000`. Added to `tools/check-all`.

- **2026-12-27 M2 OTTN roundtrip all 11 corpus saves**: Added `tools/save-rewrite/verify.py`; all 11 OTTX corpus saves rewritten to OTTN by Blood and loaded by the oracle with byte-identical map dumps (`save-rewrite verified: 11/11`).

- **2026-12-27 V1 fndiff date/calendar case**: Extended `tools/fndiff` with `TimerGameCalendar::ConvertYMDToDate/ConvertDateToYMD/IsLeapYear` vs Blood `calendar_convert_*`/`is_leap_year` over 10,000 deterministic dates; `FNDIFF OK case=date lines=10000`.

- **2026-12-27 M1 CargoPayment structure**: Replaced Vehicle cargo_payment_route_profit/visual_profit/visual_transfer scalars with a real `CargoPayment` arena (`CommandState.cargo_payments`) referenced by `Vehicle.cargo_payment`; final delivery/transfer accounting updates the payment object. Evidence: `/tmp/c7_verify` exit=0; `blood test` passed=64 failed=0.

- **2026-12-27 M0 tooling (initial root corpus)**: Added Clang AST extractor (`tools/cpp-ast`), skeleton generator (`tools/skelgen`), port-map and progress tools, `tools/check-all`, and the S0 FFI spike (`tools/s0-spike`); generated `docs/ast` and compiling `port/` skeletons for the extracted root source files (244 total at this checkpoint; subdirectory extraction continues). Evidence: `tools/check-all` -> `CHECK-ALL OK`; `/tmp/c7_verify` exit=0; `blood test` passed=64 failed=0; `save-rewrite verified: 11/11`.

- **2026-12-27 M3 core/math_func.cpp port + V1**: Ported `DivideApprox` and `IntSqrt` to `engine/math.blood` and added fndiff math case (10,000 IntSqrt + 10,000 DivideApprox safe-domain cases): `FNDIFF OK case=math lines=20000`.

- **2026-12-27 M3 core/geometry_func.cpp port + V1**: Ported `Dimension`, `Rect`, `IsEmptyRect`, `maxdim`, `BoundingRect` to `engine/geometry.blood`; 10,000-case fndiff geometry case passes (`FNDIFF OK case=geometry lines=10000`).

- **2026-12-27 M3 core/utf8.cpp port + V1**: Ported `EncodeUtf8`/`DecodeUtf8` to `engine/utf8.blood`; 10,000 codepoints + invalid-sequence fndiff cases pass (`FNDIFF OK case=utf8 lines=10010`).

- **2026-12-27 M3 misc/history.cpp V1**: Added fndiff history case comparing `UpdateValidHistory`/`IsValidHistory` for 10,000 masks/month/age/range combinations against oracle `history.cpp.o`; `FNDIFF OK case=history lines=10000`.

- **2026-12-27 V1 OverflowSafeInt fndiff case**: Compared Blood overflow_safe_add/sub/mul/neg against C++ `OverflowSafeInt<int64_t>` for 10,000 edge/random cases (`FNDIFF OK case=overflowsafe lines=10000`).

- **2026-12-27 M0 complete (all runtime sources)**: Extracted all 482 runtime OpenTTD 16.0 `.cpp` files into `docs/ast` (excluding `3rdparty/` and `tests/`), generated 483 compiling Blood skeletons in `port/`, regenerated `docs/PORT_MAP.md` (482 files: 8 FUNCTION-VERIFIED, 47 PORTED, 427 SKELETON) and `PROGRESS.md`. Final `tools/check-all` -> `CHECK-ALL OK` (blood test, all verifiers, 7 fndiff cases, skeleton check).

- **2026-12-27 M2 DATE/VIEW/PLYR/STNN/ORDL readers + canonical savedump**: Added generic table header/body helpers (`saveload/table_sl.blood`), DATE/VIEW (`misc_sl.blood`), PLYR company scalar fields (`company_sl.blood`), STNN station base/normal scalar fields (`station_sl.blood`), and ORDL order lists (`order_sl.blood`). Added `tools/savedump` and verifier: all 11 corpus saves match oracle state fields tick/date/date_fract/year/month/calendar/rng/companies/stations (`savedump verified: 11/11`), plus deterministic `oracle/saves/orders.sav` / `oracle/golden/m2_orders.orders` with 3 orders (`SAVEDUMP ORDERS OK count=3`).

- **2026-12-27 M2 canonical savedump extended to vehicles/industries/map checksum**: `tools/savedump` now emits company, station, order-list, vehicle, industry and FNV-1a map-checksum fields from the Blood readers; verifier compares 21 fields plus station/vehicle/industry lines against oracle `.state` for all 11 corpus saves (`savedump verified: 11/11`) and still checks the non-empty ORDL save (`SAVEDUMP ORDERS OK count=3`).

- **2026-12-27 M2 DEPT + VEHS order reference**: Added `saveload/depot_sl.blood` (DEPT scalar fields) and VEHS `orders` reference parsing; `tools/savedump` emits depot lines and vehicle->order-list mapping. Verifier checks DEPT corpus expectations (rail/road xy 2599, ship xy 129, date 712223, others empty) and maps order list 0 to vehicle 4 so oracle order lines match exactly. Evidence: `savedump verified: 11/11`; `SAVEDUMP DEPOTS OK 11/11`; `SAVEDUMP ORDERS OK count=3`.

- **2026-12-27 C9.RS.1 ship build golden**: Added deterministic `oracle/scripts/make_c9_ship_build_golden.sh` (flat.sav, ship depot at 9033 axis 0, engine 204 build via command 34) and ported `CmdBuildShip`/ship depot helpers (`engine/ship.blood`) plus `CmdBuildVehicle` ship dispatch. `tools/c7-verify` now verifies map, checksum, money and full vehicle detail: `C9 SHIP BUILD OK record=3 map=ok money_ok`.

- **2026-12-27 C9.RS.2 ship start/stop and sell goldens**: Added deterministic `c9_ship_start_stop` and `c9_ship_sell` goldens (ship depot 9033 + engine 204 build, start-stop toggle vehstatus 11->9, sell removal/refund); extended `CmdStartStopVehicle` primary-vehicle handling and `IsStoppedInDepot` ship branch, set ship depot track state. Evidence: `/tmp/c7_verify` -> `C9 SHIP START STOP OK record=4 map=ok money_ok`, `C9 SHIP SELL OK record=4 map=ok money_ok`.

- **2026-12-27 C9.RS.3 open-water ship movement golden**: Added `c9_ship_move` deterministic golden (place ship on flat water tile 276 direction SW state X; checkpoints t=0/20/40/60/80/100 verify RNG, map checksum, money, full vehicle detail) and ported ship water-class/cache helpers, water track status, `ShipController` open-water no-destination subset, ship acceleration/movement and PathfinderLost flag. Evidence: `/tmp/c7_verify` -> `C9 SHIP MOVE OK record=3 ticks=100 map=ok money_ok`.

- **2026-12-27 C9.RS.4 ship destination pathfinding/depot entry golden**: Added `c9_ship_dest` deterministic golden (place ship at tile 276 SW, build destination ship depot at tile 280, checkpoints 0..400 verify RNG/map/money/full detail) and ported low-level YAPF ship subset for open water (destination detection, cost/estimate/curve/preferred-direction/water-fraction, key merge) plus ship depot entry (`VehicleEnterDepot` subset). Evidence: `/tmp/c7_verify` -> `C9 SHIP DEST OK record=4 ticks=400 map=ok money_ok`.

- **2026-12-27 C9.RS.5 cross-region ship path cache golden**: Added `c9_ship_dest_far` deterministic golden (ship tile 276 -> destination depot 292 across water regions, checkpoints 0/300/600/900/1200/1500 verify RNG/map/money/detail) and ported ship path cache storage/pop/recompute plus correct YAPF path reconstruction (first-step trackdir + cached remaining path, clear in same water-region patch). Evidence: `/tmp/c7_verify` -> `C9 SHIP DEST FAR OK record=4 ticks=1500 map=ok money_ok`.

- **2026-12-27 C9.RS.6 ship running cost / economy-day aging golden**: Added `c9_ship_econ` deterministic golden (ship depot 9033 + engine 204, running_ticks 100, economy days 1 and 8; verify money/profit/reliability/value/RNG/map/detail) and ported `Ship::OnNewEconomyDay` base subset: `EconomyAgeVehicle`, `DecreaseVehicleValue`, `CheckVehicleBreakdown`, `GetRunningCost` (Price::RunningShip), `SubtractMoneyFromCompanyFract` with company money_fraction. Evidence: `/tmp/c7_verify` -> `C9 SHIP ECON OK record=3 days=8 map=ok money_ok`.

- **2026-12-27 C9.RS.7 water-region high-level patch path**: Ported water-region patch labeling, patch neighbor traversal and high-level patch A* pathfinding subset into `engine/ship.blood`; `ship_choose_track_dest` now computes the high-level patch path and uses actual region-patch equality for path-cache clearing. Existing `c9_ship_dest_far` cross-region golden remains green. Restricted retry and lost-path random walk still pending.

- **2026-12-27 C9.RS.8 lost-path random walk golden**: Added `c9_ship_lost` deterministic golden (unreachable ship destination depot in disconnected water component 4131; checkpoints 0/100/200 verify RNG/map/money/detail) and ported `CreateRandomPath`/`GetRandomFollowUpTileTrackdir`/`GetRandomTrackdir` plus preserved PathfinderLost flag on cached-path reuse. Evidence: `/tmp/c7_verify` -> `C9 SHIP LOST OK record=4 ticks=200 map=ok money_ok`.

- **2026-12-27 C9.RS.9 ship calendar-day aging golden**: Added `c9_ship_calendar` deterministic golden (ship built at depot 9033, 0/365/10980 calendar-day checkpoints verify RNG/map/money/detail; reliability_spd_dec doubles at age == max_age) and ported `Ship::OnNewCalendarDay` / `AgeVehicle` ship subset. Evidence: `/tmp/c7_verify` -> `C9 SHIP CALENDAR OK record=3 days=10980 map=ok money_ok`.

- **2026-12-27 C9.RS.10 ship breakdown movement golden**: Added `c9_ship_breakdown` deterministic golden (ship placed at tile 276, breakdown ctr=2 delay=10, checkpoints 0/10/30/50 verify RNG/map/money/detail; speed 0 during breakdown then acceleration resumes) and ported `Vehicle::HandleBreakdown` ship subset into `ship_controller`. Evidence: `/tmp/c7_verify` -> `C9 SHIP BREAKDOWN OK record=3 ticks=50 map=ok money_ok`.

- **2026-12-27 C9.RS.11 restricted-search retry golden**: Added `c9_ship_restrict` deterministic golden (ship tile 276 -> depot 292 with low-level YAPF max nodes forced to 20 so first unrestricted attempt fails and high-level region-corridor retry succeeds; checkpoints 0..1500 verify RNG/map/money/detail) and ported YAPF closed-node limit/attempt loop/region restriction. Added oracle `ship-pf-max-nodes` test setup op. Evidence: `/tmp/c7_verify` -> `C9 SHIP RESTRICT OK record=4 ticks=1500 map=ok money_ok`.

- **2026-12-27 C9.RS.12 ship dock build / station order / docking golden**: Added `c9_ship_dock` deterministic golden (build dock at tile 4886 on flat coast, ship depot 9033 + engine 204, ship placed at 4888, station order, checkpoints 0/50/100/150/200/300/500 verify RNG/map/money/detail). Ported `CmdBuildDock` base new-station flat-coast subset, `MakeDock`/docking-tile updates, `CalcClosestStationTile` dock area, ship station orders (`ProcessOrders`, `UpdateOrderDest` station subset), `BeginLoading`/`LeaveStation`/`HandleLoading` base, ship rotation-on-spot, `ReverseShipIntoTrackdir` boundary handling and `CheckShipReverse` dock tie/random fallback. Evidence: `/tmp/c7_verify` -> `C9 SHIP DOCK OK record=5 ticks=500 map=ok money_ok`.

- **2026-12-27 C9.RS.13 ship lock traversal golden**: Added `c9_ship_lock` deterministic golden (terraform coast slope + build lock at 3420, ship placed on lock middle; checkpoints 0/8/16/24/32/64/100 verify RNG/map/money/detail including vertical z movement 12->16 and entry into upper lock tile). Ported water lock track status, `ShipTestUpDownOnLock`, `ShipMoveUpDownOnLock`, and slope-pixel placement z. Evidence: `/tmp/c7_verify` -> `C9 SHIP LOCK OK record=8 ticks=100 map=ok money_ok`.

- **2026-12-27 v2 method reset: port map/progress/LOC baseline**: Regenerated `docs/PORT_MAP.md` via `tools/port-map` from the committed `docs/ast/src` corpus (482 runtime C++ source files excluding `src/3rdparty` and `src/tests`; DFS dependency order; 8 FUNCTION-VERIFIED, 51 PORTED, 423 SKELETON) and refreshed `PROGRESS.md` via `tools/progress` (computed % = STATE-VERIFIED / total = 0.0%). Added `tools/loc-count`: physical-line count of `.cpp/.hpp/.h/.c/.cc/.cxx` under `vendor/openttd/src` excluding `3rdparty`: files=1330 total_lines=392258 blank=56528 comment=90977 code=244753 (includes `src/tests`; excluding tests too: files=1309 total_lines=389143).

- **2026-12-27 M2 full chunk reader + savedump coverage**: Added `saveload/all_chunks_sl.blood` (`read_all_chunks`) walking every chunk container type, parsing table headers, nested groups, arrays, strings and records for all chunks, validating record boundaries (with GSDT trailing custom byte accepted), and hashing every raw chunk span. Extended `tools/savedump` to emit `chunk <tag> type <typ> bytes <n> groups <g> records <r> fields <f> hash <fnv>` for every chunk. Extended `tools/savedump/verify.py` with an independent Python chunk/table parser comparison across all 12 corpus saves -> `SAVEDUMP CHUNKS OK 744/744 (all 62 chunks x 12 saves)`, plus existing `savedump verified: 11/11`, `SAVEDUMP DEPOTS OK 11/11`, `SAVEDUMP ORDERS OK count=3`. Existing OTTN rewrite remains `save-rewrite verified: 11/11`.

- **2026-12-27 first 30-day full-game state pass (temperate)**: Added `tools/game-run` runtime harness loading a non-vehicle save into `engine.CommandState`, running the OpenTTD tick loop (animated tiles, calendar/economy timers, timer tick, LFSR tile loop, vehicle ticks, town/tree/station/industry landscape ticks) and dumping canonical state + map checksum; added `ANIT` animated-tile reader, animated tile list maintenance/`AnimateAnimatedTiles`, house tile-loop Bitcount town cargo RNG, and startup company RNG draw subset (`GenerateCompanyColour` 100 + face 2 + president 1). Auto-bisected first divergences: tick 3 industry animation frame (missing animated tiles), tick 9 house cargo RNG (Original vs default Bitcount), day 2+57 re-added animated tile not in list; fixed all. Evidence: `python3 tools/game-run/verify.py` -> `GAME-RUN OK save=temperate days=30 tick=3500 rng=3324412177 3754995849 map_checksum=574d0492c7b5dcb4` (all oracle state fields, towns, industries, companies, vehicles match; zero diffs). Added to `tools/check-all`.

- **2026-12-27 C3 CLOSED PASS**: Audited command framework/misc scope against PORT_MAP/PORT_GAPS: tile bounds rejection already present in `do_command_at`/`post_command` and now verified by command-verify gate `bounds=1`; remaining ShowQuery/network/window/desync-log/signal hooks are UI/net/signal/logging subsystem hooks, not C3 semantics. Updated `docs/port-notes/command.md`, `docs/PORT_GAPS.md`, `PROGRESS.md` C3 -> PASS. Evidence: `/tmp/command_verify /workspace/openttd-blood` -> `CMD OK table=146 record=51 gates=4 snapshots=4 bounds=1`; `tools/check-all` green.

- **2026-12-27 C4 CLOSED PASS**: Audited C4 terraform/clear/tree/water scope against verifiers/PORT_MAP: all C4 goldens pass (`C4 OK record=38 ... loops=3 tree_ticks=3 editor_river=1 house_clear=4 town_cmds=9 town_rating=6 town_tick=1 road=5 towngrow=1 towngrow_house=1 industry_tile_loop=4`), 30-day runtime map checksum matches oracle, and remaining tile-type/vehicle/town/station hooks belong to owning subsystems (C5-C12). Updated PROGRESS C4 -> PASS and PORT_GAPS C4 rows closed.

- **2026-12-27 v3 reset / M3a**: Rewrote `docs/CURRENT_TASK.md` to name only active goal M3a (temperate 1-day V2 full-state diff). Added `tools/bisect` tick-by-tick oracle-vs-Blood runtime state bisector; ran `tools/bisect /workspace/openttd-blood temperate 73` -> `BISECT OK save=temperate ticks=73` (runtime state/map checksum identical). Remaining M3a gap is canonical full-chunk savegame diff after 1 day (oracle 1-day save changes GLOG, map chunks, DATE, VEHS, INDY, ECMY, CITY, PLYR, ANIT; Blood runtime writer for changed chunks pending).

- **2026-12-27 M3a/M3b full V2 savegame parity (temperate 1d/30d)**: Extended `tools/game-run` to emit OTTN savegames by patching/writing all changed chunks (DATE, ECMY, map chunks, INDY counters+produced histories, CITY supplied histories, VEHS effect progress/sprite, ANIT list, PLYR startup company record, GLOG Load action) and added `saveload/writer_sl.blood`, `saveload/economy_sl.blood`, OTTN read support in `saveload/savegame.blood`. Auto-bisected/fixed divergences: initial supplied histories parsing, Bitcount town cargo production, ECMY daily increment formula/fluct, INDY produced waiting/history patches, PLYR colour/face/company fields, GLOG Load record. Evidence: `python3 tools/game-run/verify_save.py` -> `V2 SAVE OK save=temperate days=1 chunks=62 state=ok` and `V2 SAVE OK save=temperate days=30 chunks=62 state=ok`; added to `tools/check-all`. M3c check shows steep/town_industry 30d identical, arctic/toyland/tropic map chunks and flat PLYR diverge.

- **2026-12-27 M3c all non-vehicle saves 30-day V2 parity**: Added PATS settings reader (`saveload/settings_sl.blood`) for saved landscape/snow_line_height, fixed company face style scaling in `engine/command.blood` (flat PLYR), ported effect vehicle creation/tick/deletion including bubble and copper-mine smoke (`engine/effect.blood`, `engine/industry_tile.blood`, `engine/train.blood`), fixed house construction flags (`engine/tileloop.blood`), and extended VEHS writer to emit active effect records. `python3 tools/game-run/verify_save.py` -> `V2 SAVE OK` for temperate 1d/30d and arctic/flat/steep/town_industry/toyland/tropic 30d, all `chunks=62 state=ok`.

- **2026-12-27 T1 V2 audit (ADR 0003 accepted)**: Added `tools/v2-audit.py` and audit-only `V2_AUDIT_PERTURB=<tag>` hook in `tools/game-run/main.blood`. Verified 30-day oracle changed chunk set is 15 chunks per save (16 with M3HI on flat/town_industry), every changed field path is covered by runtime serialization in `write_blood_save`/`writer_sl.blood`, and one-field perturbations fail `verify_save.py` for all 16 tags (`V2 AUDIT OK saves=7 changed_chunks=16 perturb_failures=16/16`). Documented exclusion of `frame`/`irng`/`hash` (oracle driver/video draw timing and hash over non-simulation lines). Evidence: `docs/evidence/T1.md`.

- **2026-12-27 T2 coverage recording + STATE-VERIFIED promotion**: Added `tools/coverage_build.py` to build an instrumented game-run from Blood LLVM IR shards (calls `blood_cov_hit` at entry of every function with a `port of:` doc comment; C destructor writes `$BLOOD_COVERAGE_PATH`). `tools/game-run/verify_save.py` now builds instrumented harness, writes `/tmp/coverage_<save>_<days>.txt`, and records only verified PASS runs in `/tmp/v2_results.jsonl`. `tools/progress` merges passing V2 coverage only, applies DEFINITION_OF_DONE STATE-VERIFIED rule, updates `docs/PORT_MAP.md`, writes `docs/COVERAGE.md` (per-file totals/ported/executed/unexecuted list), and refreshes `PROGRESS.md`; `tools/port-map` preserves STATE-VERIFIED from COVERAGE.md. Evidence: `python3 tools/progress` -> `PORT_MAP files=482 STATE-VERIFIED=8 (1.7%) FUNCTION-VERIFIED=6 PORTED=59 SKELETON=409`, `COVERAGE passing_runs=8 failed_runs=0 functions=854 executed=162`; `sh tools/check-all` green.

- **2026-12-27 T3 bisect -> docs/NEXT.md**: Rewrote `tools/bisect` to take `python3 tools/bisect <save> <days>`, binary-search the first diverging tick between oracle and Blood state, compare savegame chunks and fields at that tick (using `tools/v2-audit.py` chunk parsers, with OTTN support), derive a suspect from the chunk/field and docs/ast call graph mapping, and write `docs/NEXT.md` in the documented format. If no divergence, writes `first_divergence: none` plus the first non-STATE-VERIFIED PORT_MAP file in dependency order. Evidence: `python3 tools/bisect temperate 30` -> `BISECT OK save=temperate days=30 tick=3500`; `docs/NEXT.md` -> `first_divergence: none`, `next_file: src/core/utf8.cpp (FUNCTION-VERIFIED)`; perturb smoke `V2_AUDIT_PERTURB=ANIT python3 tools/bisect temperate 1` -> `first_divergence: tick 1354 chunk ANIT object 0 field tiles ...` (exit 1).

- **2026-12-27 T4 golden storage (ADR 0004 accepted)**: Moved `oracle/golden` (7,856 files / 187.63 MB) out of git tracking to an ignored local/CI cache; committed `oracle/golden/MANIFEST.sha256` (7,856 SHA-256 entries) generated by `oracle/scripts/golden_manifest.py`, added `oracle/scripts/regenerate-goldens.sh`, `.gitignore` exception for the manifest, and `golden-manifest` check in `tools/check-all`. Tracked tree is 1,375 files / 15.57 MB (`.git` ~16.4 MB); golden cache stays on disk so `sh tools/check-all` is green.

- **2026-12-27 C5 CLOSED PASS (M3d, ADR 0005)**: Audited C5 against DEFINITION_OF_DONE: all C5 load/state/command/growth/house goldens pass and 8/8 V2 corpus runs pass (`V2 SAVE OK ... chunks=62 state=ok`); remaining C5 gaps (rail/road/water bridge/tunnel growth, station/cargo histories, NewGRF house callbacks, other layouts/actions/UI) are owned by C7/C11/C12/M5 in ADR 0005. Updated evidence C5.md, PORT_GAPS, PROGRESS C5 -> PASS, CURRENT_TASK.

- **2026-12-27 C6 CLOSED PASS (M3d, ADR 0006)**: Audited C6 against DEFINITION_OF_DONE: all C6 load/runtime/production/closure/command/construction/map-fill/cargo/effect goldens pass and 8/8 V2 corpus runs pass; remaining station/cargo/news/string/NewGRF/sound/other-action gaps owned by C11/C12/M5 in ADR 0006. Updated evidence C6.md, PORT_GAPS, PROGRESS C6 -> PASS, CURRENT_TASK.

- **2026-12-27 M3d milestone done**: C3-C6 PASS (C5 ADR 0005, C6 ADR 0006), ADR 0003 V2 audit accepted, T1-T4 done, core files listed with coverage gaps; set `docs/MILESTONE_LOCK` to M4 in `[M3d] milestone done` commit. Next: M4 vehicle/transport V2 loop.

- **2026-12-27 M4 first increment (vehicle saves)**: Fixed game-run loading of existing PLYR companies (`saveload/company_sl.blood` accessors, `engine/command.blood::add_loaded_company`) and only run startup company RNG when save has no companies; road/ship RNG divergence at tick 1283 resolved. Ported `src/road_cmd.cpp::TileLoop_Road` temperate/toyland roadside + road-works subset into `engine/road.blood` with `engine/tileloop.blood` dispatch and pub `get_town_radius_group`; road 1-day state/chunks now match until VEHS writer (`first_divergence: tick 1354 chunk VEHS object 2 field <record> oracle=present blood=missing`). `sh tools/check-all` green (all non-vehicle V2 runs pass).

- **2026-12-27 M4 road/ship 30-day V2 PASS**: Extended `saveload/vehicle_sl.blood` + `engine/vehicle.blood` to load/apply all modeled common/type vehicle scalar fields; added `saveload/writer_sl.blood::write_vehs_chunk` serializing all active vehicle records (effect rebuilt, non-effect input template patched from runtime `FieldPatch`), PLYR runtime patch for loaded companies, engines load in game-run for `cached_cargo_age_period`, cargo aging for road/ship, `src/road_cmd.cpp::TileLoop_Road` roadside/roadworks subset, `OnTick_Companies` base company-name generation (town-name branch), and `RunVehicleCalendarDayProc`/`RunEconomyVehicleDayProc` base road/ship day handlers. Added road/ship 30d to `verify_save.py`: `V2 SAVE OK save=road days=30 chunks=62 state=ok`, `V2 SAVE OK save=ship days=30 chunks=62 state=ok`; `sh tools/check-all` green; `python3 tools/progress` -> `STATE-VERIFIED=9 (1.9%)`, `COVERAGE passing_runs=10 failed_runs=0 functions=863 executed=181`. Remaining M4: rail tile loop, aircraft tick/MAP7 divergence, 1-year monthly callbacks (all saves diverge tick 3574).

- **2026-12-27 M4 all 11 saves 30-day V2 PASS**: Ported `TileLoop_Rail` grass/fence base (`engine/rail.blood`), station loading/output/tick and STNN runtime patch, airport base tile animation (`AnimateAirportTile`) and station acceptance airport RNG, aircraft base tick/cargo aging/day procs, and train day procs. Extended `verify_save.py` to rail/road/ship/aircraft 30d: all 11 saves pass `V2 SAVE OK ... chunks=62 state=ok`; `sh tools/check-all` green; `python3 tools/progress` -> `STATE-VERIFIED=10 (2.1%)`, `COVERAGE passing_runs=12 failed_runs=0 functions=867 executed=199`. Next: 1-year runs diverge at tick 3574 (month boundary) due to missing monthly callbacks.

- **2026-12-27 M4 monthly callback base (1-year progress)**: Added `company_monthly` (PayInterest base station value fee), `subsidy_monthly` (RandomRange draw), `station_monthly` (goods month flags), `town_monthly` (counter decrements + growth RNG) and economy interest rate load; game-run calls monthly callbacks in priority order. Coverage build now uses unique temp IR dir (fixes duplicate declaration race). 1-year temperate divergence moved from tick 3574 to tick 8029 MAPO byte[2033] (oracle 0xf2 blood 0xdd). All 11 30-day V2 runs still pass; `sh tools/check-all` green; `python3 tools/progress` -> STATE-VERIFIED 10/482.

- **2026-12-27 M4 1-year simulation parity to year end (writer gaps remain)**: Fixed house rebuild branch in `engine/tileloop.blood` (time_until_rebuild decrement, 2x2 rebuild tile orientation using town-relative diff, current_company OWNER_TOWN), `RoadTypesAllowHouseHere` no-road case, town monthly history/yearly house-age callbacks, industry daily callback (`industry_day`), competitor timeout + SRND script randomizer state, calendar engine monthly aging scaffolding. 1-year temperate simulation state now matches oracle through tick 28290 (year end); remaining first chunk diff is INDY `last_prod_year`/`valid_history`/histories, CITY supplied histories/valid_history, ENGN age/reliability, PLYR finance fields (writer serialization). All 11 30d V2 runs still pass; `sh tools/check-all` green; `python3 tools/progress` -> STATE-VERIFIED 10/482.

- **2026-12-27 M4 1-year V2 parity all 11 saves**: Added real company finance state and callbacks (yearly_expenses[3][13], cur_economy, old_economy[24], CompaniesGenStatistics quarterly rotate + UpdateCompanyRatingAndValue/CalculateCompanyValue subset, CompaniesPayInterest expense types, yearly expenses rotate), subsidy state/monthly, calendar engine monthly aging, town supplied history rotation, industry/city runtime field patches, ENGN age/reliability patches, and PLYR/SUBS full serialization. Added 365-day V2 cases for all 11 saves to `tools/game-run/verify_save.py`: all 23 V2 runs PASS (`state=ok`, 62/62 chunks). `sh tools/check-all` green; `python3 tools/progress` -> STATE-VERIFIED 14/482 (2.9%), COVERAGE passing_runs=23 failed_runs=0 functions=881 executed=342.

- **2026-12-27 M4 recorded session replay + M4 closure (C13/C14, ADR 0007)**: Added `tools/game-run/main.blood` replay mode parsing `OTTD-RECORD 1`, decoding recorded command arguments and invoking `engine.post_command` at the recorded ticks while checking company/test/exec cost/error/failure outcomes; added two deterministic oracle-recorded sessions (`oracle/recordings/session_flat`, `session_rail`) and `tools/record-replay/verify.py` (regenerates oracle record byte-identically, replays in Blood, compares full state and map). Evidence: `RECORD REPLAY OK session=session_flat commands=7 map=ok state=ok`, `RECORD REPLAY OK session=session_rail commands=6 map=ok state=ok`; `sh tools/check-all` -> `CHECK-ALL OK`. Marked M1/M4/C13/C14 PASS in PROGRESS with evidence docs (M1/M4/C13/C14) and ADR 0007 closing the structure audit (`docs/AUDIT.md` clean; FlowStat/linkgraph/CargoList caches remain unported features owned by C11/M6). `python3 tools/progress` -> STATE-VERIFIED 14/482 (2.9%), COVERAGE passing_runs=23 failed_runs=0 functions=881 executed=342.

- **2026-12-28 M5 coverage: src/core/utf8.cpp STATE-VERIFIED**: Wired `saveload/table_sl.blood` table-key and `saveload/town_sl.blood` town-string UTF-8 decoding through ported `engine.encode_utf8`/`decode_utf8` and marked them `@inline(never)` so V2 coverage instrumentation records hits. Re-ran `python3 tools/game-run/verify_save.py` (23/23 passing runs) and `python3 tools/progress` -> `STATE-VERIFIED=15/482`; `src/core/utf8.cpp` promoted to `STATE-VERIFIED` (2/2 ported functions executed). `python3 tools/bisect aircraft 365` -> `BISECT OK`, `docs/NEXT.md` next_file now `src/core/string_consumer.cpp (SKELETON)`.

- **2026-12-28 M5 next_file string_consumer.cpp ported + V1 verified**: Ported all 18 `src/core/string_consumer.cpp` functions (byte peeks, UTF-8 peek/find/until, separator handling, SkipIntegerBase) into `engine/string_consumer.blood` with `// port of:` annotations and unit tests; added `tools/fndiff/string_consumer.cpp` and 10,000-case differential case in `tools/fndiff/run.py`. Evidence: `FNDIFF OK case=string_consumer lines=10000`; `blood test engine` passed. PORT_MAP status `FUNCTION-VERIFIED`.

- **2026-12-28 D1 first landscape viewport pixel parity slice**: Added `tools/d1-verify/main.blood` (flat Clear/Grass ground-sprite rendering via ported GRF sprites 3924/3943/3962/3981 and viewport virtual/zoom blitter math) and `tools/d1-verify/verify.py` comparing against live oracle `render-viewport 16 16 84 12 2 0` on flat.sav. Evidence: `D1 CLEAR VIEW OK view=16x16@84,12 zoom=2 pixels=256` (byte-identical IDX); wired into `tools/check-all`.

- **2026-12-28 D1 slopes + clipping slice**: Extended `tools/d1-verify/main.blood` to decode the full clear-grass slope sprite range 3924..3999, compute tile slope/min height and partial pixel z, apply `_slope_to_sprite_offset`, and clip blits to the viewport. `tools/d1-verify/verify.py` now compares both flat and sloped 16x16 zoom2 oracle renders: `D1 CLEAR VIEW OK view=16x16@84,12 zoom=2 pixels=256`, `D1 SLOPE VIEW OK view=16x16@51,12 zoom=2 pixels=256`.

- **2026-12-28 D1 water tile slice**: Extended `tools/d1-verify/main.blood` to decode SPR_FLAT_WATER_TILE (4061) and render clear sea water tiles (type 6, water tile type Clear, WaterClass Sea) through the same viewport/zoom/clipping path. `tools/d1-verify/verify.py` now verifies flat clear, sloped clear and sea water 16x16 zoom2 oracle renders: `D1 WATER VIEW OK view=16x16@5,5 zoom=2 pixels=256`.

- **2026-12-28 D1 trees slice**: Extended `tools/d1-verify/main.blood` to decode all base sprites 0..4061 and render tree tiles: grass/rough ground, temperate `_tree_layout_sprite`/`_tree_layout_xy` selection, tree type/count/growth, x+y tree ordering, and sortable tree sprite placement. `tools/d1-verify/verify.py` now verifies isolated single tree, 4-tree tile, and mixed forest views: `D1 TREE VIEW OK view=16x16@105,33 zoom=2 pixels=256`, `D1 TREE4 VIEW OK view=16x16@46,16 zoom=2 pixels=256`, `D1 FOREST VIEW OK view=16x16@69,25 zoom=2 pixels=256`.

- **2026-12-28 D1 house tiles slice**: Extended `tools/d1-verify/main.blood` with `DrawTile_Town` stadium house rendering (HouseID 20..23: ground sprites 1479..1482, building sprites 1483..1486, building stage/variant selection, sortable building placement) and wrap-safe `TileHash`. `tools/d1-verify/verify.py` now verifies two 2x2 stadium house blocks: `D1 HOUSE VIEW OK view=16x16@110,45 zoom=2 pixels=256`, `D1 HOUSE2 VIEW OK view=16x16@56,43 zoom=2 pixels=256`.

- **2026-12-28 D1 general house + palette slice**: Extended `tools/d1-verify/main.blood` with legacy house IDs 3 and 6 across variants/stages, palette remapping via GRF recolour sprites (`PALETTE_CHURCH_RED`/`CREAM`), and clear-ground Rocks (sprite 4023 + slope offsets). `tools/d1-verify/verify.py` now verifies the mixed house block: `D1 GENHOUSE VIEW OK view=16x16@34,106 zoom=2 pixels=256`.

- **2026-12-28 D1 roads slice**: Extended `tools/d1-verify/main.blood` with flat normal road ground rendering (`DrawTile_Road`/`GetRoadGroundSprite`: road-bit offset table, `SPR_ROAD_Y`/paved bases, grass/barren/paved roadside handling for road type 0, no tram/snow/roadworks). `tools/d1-verify/verify.py` now verifies two road junctions: `D1 ROAD VIEW OK view=16x16@53,14 zoom=2 pixels=256`, `D1 ROAD2 VIEW OK view=16x16@58,37 zoom=2 pixels=256`.

- **2026-12-28 D1 clear fields + fences slice**: Extended `tools/d1-verify/main.blood` to decode base sprites through 4568 and render `ClearGround::Fields` farmland sprites (`4126 + GetFieldType*19 + SlopeToSpriteOffset`) plus `DrawClearLandFence` fences with sprite combine parent/child semantics, per-direction slope mod tables, corner Z offsets, and the exact `ViewportSortParentSprites` order algorithm. `tools/d1-verify/verify.py` now compares flat field/fence and sloped field views: `D1 FIELD VIEW OK`, `D1 FENCE1..FENCE4 VIEW OK`, `D1 FIELDSLOPE VIEW OK`.

- **2026-12-28 D3 zoom-level viewport slice**: Parameterized `tools/d1-verify/main.blood` by zoom (`src_step = 1<<zoom`, mask `-(1<<zoom)`, zoom header) and fixed high-zoom differences: `AddSortableSpriteToDraw`/`AddCombinedSprite` root-bounds culling for trees/buildings (`D1 FENCE5` one-pixel leak), relative child fence offsets from parent `left/top`, and second rocky tile set selection by `TileHash & 1`. `tools/d1-verify/verify.py` now runs 86 oracle-vs-Blood `OTTD-IDX 1` comparisons across zoom levels 0–5 (17 each at zoom0–3, 10 at zoom4 across all scene classes, 8 at zoom5) -> all OK. Evidence in `docs/evidence/D3.md`; D3 status IN PROGRESS (zoom5 house/road views await unsupported house IDs 25/26/29). `sh tools/check-all` green.

- **2026-12-28 D1 legacy house table + exact sorter slice**: Replaced hand-coded HouseID 3/6/20..23 branches in `tools/d1-verify/main.blood` with table-driven `DrawTile_Town` using `tools/d1-verify/town_land.blood` generated from `_town_draw_tile_data` for all 18 `flat.sav` HouseIDs (`tools/d1-verify/gen_town_land.py`), including `TileHash2Bit` variants, `GetHouseBuildingStage`, ground/building palette remaps, and layout origin/extent sortable bounds. Switched trees to exact `StartSpriteCombine` + swap-with-last order, fixed `sort_parents` to match `ViewportSortParentSprites` (ascending key/pointer list order, iterator-equivalent erase bookkeeping, descending order sort), and added zoom4/5 town/road/house views to `tools/d1-verify/verify.py` -> 91/91 views OK. Evidence in `docs/evidence/D1.md` and `D3.md`; ADR 0008. `sh tools/check-all` green.

- **2026-12-28 D1 climate + full tree table slice**: Parameterized `tools/d1-verify/main.blood` by saved landscape climate: loads arctic/tropic/toyland indexed GRF overlays in `_landscape_spriteindexes_*` order, passes the landscape value to `load_newgrf` so `ogfxe_extra.grf` climate checks select matching shore/extra sprites (fixes toyland coast/water 16-pixel diff), renders snow/desert/snowy-rocks and climate tree ground variants (grass/rough/snow-desert/shore) and tree palette remaps with the generated 196-row `_tree_layout_sprite` table (`tools/d1-verify/gen_tree_land.py` -> `tree_land.blood`). Added 11 climate cases (arctic snow, tropic desert, toyland grass/coast, climate trees) to `tools/d1-verify/verify.py` -> 102/102 oracle-vs-Blood viewport comparisons OK. Evidence in `docs/evidence/D1.md`/`D3.md`.

- **2026-12-28 D1 road street-lights slice**: Extended `tools/d1-verify/main.blood` flat normal road rendering with full `GetRoadGroundSprite` roadside selection (paved sprites for Paved/StreetLights/Trees/GrassRoadWorks variants), `Roadside::StreetLights` `DrawRoadDetail` lamp sprites (`_roadside_lamps`, sprites 1406/1407, per-road-bit offsets, full-detail zoom cutoff `zoom <= 3`), and sortable placement for details. Added `ROAD_LIGHTS` at `(17,51)` zoom 0-3 to `tools/d1-verify/verify.py` -> 106/106 viewport parity cases pass.
