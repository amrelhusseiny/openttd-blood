# Progress

Generated/updated by `tools/progress` once implemented; until then updated
by hand with real command output. Overall: **A1, A2, A3, A4, B1, B2, B3, C1, C2 PASS**; C3/C4/C5 in progress (C3 framework + 6 misc commands, C4 terrain/tree/water commands + tile loops, and C5 city loading/cache rebuild verified against oracle; remaining procs and 30-day simulation blocked on C5-C12).

| ID | Name | Status | Evidence |
|---|---|---|---|
| A1 | Repo skeleton, pinned sources, Blood toolchain hello test | PASS | `SOURCES.md`; `blood test` -> passed=5 failed=0 (engine RNG/date tests + tools/tests hello); commit 3561dcc |
| A2 | Oracle builds reproducibly from pristine 16.0 + patches | PASS | clean `ORACLE_BUILD_DIR=/tmp/oracle-build-verify sh oracle/build.sh` from pristine tag 16.0 + patch -> `[100%] Built target openttd_test` / `OpenTTD norev0000`; clean binary `cmd-table` matches `oracle/golden/cmdtable.txt` and `rng_1m` matches golden byte-for-byte (sha256 `fcf09c0e…`) |
| A3 | Oracle dumps + determinism | PASS | `oracle/FORMAT.md`; map/state/hash/viewport/window/screen/commands/recorder tested; two smoke runs byte-identical (`DETERMINISTIC`, sha256 state d6a845... / view 523399...); evidence in docs/JOURNAL.md |
| A4 | Test corpus + goldens | PASS | 11 saves + maps/states + 30d/365d goldens in `oracle/saves/` and `oracle/golden/`; `oracle/saves/MANIFEST.md` |
| B1 | GRF decoder | PASS | `/tmp/verify_grf /workspace/openttd-blood` -> `sprites checked=6992 diffs=0`, `palette digests checked=16386 diffs=0`, `extras checked=13702 diffs=0`, `GRF OK: verified 6992 base/climate sprites + 13702 extra sprites + 16386 palette/animation digests against oracle` (all 4 climates, deterministic repeated output; includes 257-byte recolour sprites). NewGRF loader: `grf/newgrf.blood` ports staged LabelScan/Init/Reserve/Activation loading, InitOnly fallback `openttd.grf`, and Actions 0x01/0x05/0x07/0x09/0x0A/0x0D/0x10/0x12 + ActivateOldShore flags |
| B2 | Savegame reader | PASS | `saveload/savegame.blood` OTTX/XZ + chunk walker + map chunks; `/tmp/verify_maps oracle/saves` -> 11/11 `MAP OK`, `maps verified: 11/11`; oracle `load-raw` map dumps 11/11 identical (0 differing fields). Non-map chunks skipped (documented in port-notes/saveload.md) |
| B3 | Content extraction | PASS | Blood `tools/content-extract` generates all 8 base tables + `CHECKSUMS.txt` from C++ tables: `commands.txt` (146/146 match oracle cmdtable), `landscape_sprites.txt`, `palette.txt` (256+56), `cargoes.txt` (35 specs, 4x12 climate rows), `engines.txt` (256/116/88/11/41 engine/rail/road/ship/aircraft rows), `prices.txt` (71 prices + 16 economy constants), `industries.txt` (37 specs, 60 layouts, 37 lists, 4 sound lists, 175 tiles), `houses.txt` (110 specs). `engine/content_tables.blood` parses and canonically reserializes every table; `/tmp/content_verify /workspace/openttd-blood` -> `CONTENT OK files=8 checksums=8 tables=commands:146,cargoes:35,engines:256/116/88/11/41,prices:71,industries:37/60/175,houses:110`; repeated extraction byte-identical; `blood test` -> `passed=38 failed=0`. Remaining non-default tables tracked in `docs/PORT_GAPS.md` |
| C1 | RNG sequence | PASS | `oracle/golden/rng_1m.txt` (sha256 `fcf09c0e…`, two oracle runs identical); `/tmp/rng_verify` -> `RNG OK: verified 1000000 values`; `blood test engine` passed=7 |
| C2 | Date/calendar/economy timers | PASS | `engine/timers.blood` ports `Trigger/Priority/TPeriod`, `TimerManager` registration/unregistration/period changes, interval/timeout timers and snapshot trigger dispatch; `engine/calendar.blood` ports full economy/calendar `Elapsed` including day/week/month/quarter/year trigger dispatch and max-year wrap. `/tmp/calendar_verify /workspace/openttd-blood` -> `timers verified: 11/11` (`30d=712253 1y=712588` for all 11 saves, tick deltas match oracle goldens); `blood test` -> `passed=25 failed=0` |
| C3 | Command system | IN PROGRESS | `engine/command.blood` ports OverflowSafeInt, CommandCost/flags/types, pause-level lookup, InternalPost/Execute/ProcessResult and standalone misc procs (Increase/DecreaseLoan, SetCompanyMaxLoan, Pause, MoneyCheat, ChangeBankBalance). Oracle goldens `oracle/golden/commands.record` (51 commands) + 4 `commands_*.cmdstate` snapshots; `/tmp/command_verify /workspace/openttd-blood` -> `CMD OK table=146 record=51 gates=4 snapshots=4`; `blood test engine` -> `passed=24 failed=0`; remaining command procs await C4-C12 subsystems |
| C4 | Terraform, clear, trees, water | IN PROGRESS | `engine/map.blood`, `engine/economy.blood`, `engine/terrain.blood`, `engine/tree.blood`, `engine/water.blood`, `engine/tileloop.blood`, `engine/command.blood`; oracle goldens `oracle/golden/c4.record` (38 commands), `c4_before/after.{map,c4settings}`, `c4_loops_{flat,arctic,tropic}.{tiles,map}` + before/after settings, `c4_tree_ticks_{flat,arctic,tropic}.{map,c4settings}` + before settings, `c4_editor_river_tropic{_before.c4settings,.map,.c4settings}`; `/tmp/c4_verify /workspace/openttd-blood` -> `C4 LOOPS OK flat tiles=15256 ...`, `C4 LOOPS OK arctic tiles=15134 ...`, `C4 LOOPS OK tropic tiles=15300 ...`, `C4 TREE TICKS OK flat ticks=4096 ...`, `C4 TREE TICKS OK arctic ticks=4096 ...`, `C4 TREE TICKS OK tropic ticks=4096 ...`, `C4 EDITOR RIVER OK tropic tile=13778 rng=2676613847,2158152181 money=96220`, `C5 HOUSE OK record=4 map_tiles=16384 towns=8 rng=109102511,3162215359 money=98033`, `C5 TOWNCMD OK record=9 map_tiles=16384 towns=8 rng=532884953,1895541926`, `C5 TOWNRATING OK record=6 map_tiles=16384 towns=8 rating0=300`, `C5 TOWNTICK OK ticks=1 map_tiles=16384 towns=8 ctr1=1 rng=109102511,3162215359`, `C5 ROAD OK record=5 map_tiles=16384 rng=109102511,3162215359 money=99701`, `C5 TOWNGROW OK ticks=1 map_tiles=16384 towns=8 rng=321376746,3753424838`, `C5 TOWNGROW_HOUSE OK ticks=10000 map_tiles=16384 towns=8 rng=2360196983,2310446376`, `C4 OK record=38 prices=71 map_tiles=16384 rng=119064061,3946163036 loops=3 tree_ticks=3 editor_river=1 house_clear=4 town_cmds=9 town_rating=6 town_tick=1 road=5 towngrow=1 towngrow_house=1`; `blood test` -> `passed=43 failed=0`; remaining C4 gaps: ship depot metadata/infrastructure/vehicles, town ratings, non-supported tile-type procs/loops/foundations, rail halftile/station flood exemptions, non-default `extra_tree_placement`, dynamic GRF snow line, 30-day simulation hashes pending C5-C13 |
| C5 | Towns | IN PROGRESS | `saveload/town_sl.blood` decodes current-format CITY top-level scalar/name/ratings/unwanted/goal fields; `engine/town.blood` holds Town state, rebuilds caches, ports `ClearTile_Town`/`ClearTownHouse`/`ChangeTownRating`/base `CanDeleteHouse`, town growth-state updates and `CmdTownCargoGoal`/`CmdTownGrowthRate`/`CmdTownRating`, `OnTick_Town` and the `TownTickHandler` decrement path; `engine/road.blood` provides road-map accessors/road-bit helpers and the flat Clear/Normal-Road `CmdBuildRoad` subset; `engine/town_growth.blood` provides flat Original-layout road-growth `GrowTown*` path and normal-growth house placement (`TryBuildTownHouse`/`BuildTownHouse`/`MakeTownHouse`); `CommandState` carries towns/houses/cargoes; `tools/c5-verify` -> `C5 TOWNS OK ...`, `C5 LOAD OK saves=11 towns=64`; `c5_house` -> `C5 HOUSE OK record=4 ... money=98033`; `c5_towncmd` -> `C5 TOWNCMD OK record=9 ... rng=532884953,1895541926`; remaining: `TownTickHandler`/`GrowTown` road+house expansion, active stations, received cargo histories, other town commands/actions, house construction, building counts/radius/kd-tree, HIDS/NewGRF callbacks |
| C6 | Industries | NOT STARTED | |
| C7 | Rail, signals, trains, YAPF | NOT STARTED | |
| C8 | Road vehicles | NOT STARTED | |
| C9 | Ships | NOT STARTED | |
| C10 | Aircraft | NOT STARTED | |
| C11 | Stations, cargo, loading, linkgraph | NOT STARTED | |
| C12 | Companies, finance, subsidies, news, disasters | NOT STARTED | |
| C13 | 1-year state hashes | NOT STARTED | |
| C14 | Recorded human session replay | NOT STARTED | |
| D1 | Landscape viewports | NOT STARTED | |
| D2 | Vehicles, effects, animations | NOT STARTED | |
| D3 | Zoom levels | NOT STARTED | |
| E1 | Main toolbar + status bar | NOT STARTED | |
| E2 | Build toolbars | NOT STARTED | |
| E3 | All windows from `src/*_gui.cpp` | NOT STARTED | |
| E4 | Sound triggers + music playback | NOT STARTED | |
| F1 | Full game playable in browser | NOT STARTED | |
| F2 | Lockstep multiplayer | NOT STARTED | |
| F3 | AI/GameScript | NOT STARTED | |
| F4 | 10-year run | NOT STARTED | |
| F5 | User sign-off | NOT STARTED | |
| G1 | Content pack hot reload | NOT STARTED | |
| G2 | WASM rule modules | NOT STARTED | |
| G3 | Skin system | NOT STARTED | |
| G4 | Larger maps | NOT STARTED | |
| G5 | All A-F pass with base + classic | NOT STARTED | |
