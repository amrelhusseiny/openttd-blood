# Progress

Generated/updated by `tools/progress` once implemented; until then updated
by hand with real command output. Overall: **A1, A2, A3, A4, B2, C1 PASS**; B3, C2, C3 in progress.

| ID | Name | Status | Evidence |
|---|---|---|---|
| A1 | Repo skeleton, pinned sources, Blood toolchain hello test | PASS | `SOURCES.md`; `blood test` -> passed=5 failed=0 (engine RNG/date tests + tools/tests hello); commit 3561dcc |
| A2 | Oracle builds reproducibly from pristine 16.0 + patches | PASS | clean `ORACLE_BUILD_DIR=/tmp/oracle-build-verify sh oracle/build.sh` from pristine tag 16.0 + patch -> `[100%] Built target openttd_test` / `OpenTTD norev0000`; clean binary `cmd-table` matches `oracle/golden/cmdtable.txt` and `rng_1m` matches golden byte-for-byte (sha256 `fcf09c0e…`) |
| A3 | Oracle dumps + determinism | PASS | `oracle/FORMAT.md`; map/state/hash/viewport/window/screen/commands/recorder tested; two smoke runs byte-identical (`DETERMINISTIC`, sha256 state d6a845... / view 523399...); evidence in docs/JOURNAL.md |
| A4 | Test corpus + goldens | PASS | 11 saves + maps/states + 30d/365d goldens in `oracle/saves/` and `oracle/golden/`; `oracle/saves/MANIFEST.md` |
| B1 | GRF decoder | IN PROGRESS | `grf/grf.blood` container v2 + `ReadGRFSpriteOffsets` + v2 sprite decode/LZ77/row-chunks + ResizeSprites/PadSprites + old-GRF loader; `/tmp/verify_grf` -> `GRF OK: verified 6992 sprites against oracle digests` (base 4896 + climate indexed ranges 343/558/1195 across arctic/tropic/toyland, 0 md5 diffs). Pending: NewGRF actions for openttd.grf/ogfxe_extra.grf (~3376 sprites), palette + palette animation tables |
| B2 | Savegame reader | PASS | `saveload/savegame.blood` OTTX/XZ + chunk walker + map chunks; `/tmp/verify_maps oracle/saves` -> 11/11 `MAP OK`, `maps verified: 11/11`; oracle `load-raw` map dumps 11/11 identical (0 differing fields). Non-map chunks skipped (documented in port-notes/saveload.md) |
| B3 | Content extraction | IN PROGRESS | Blood `tools/content-extract` generates `content/base/commands.txt` (146/146 IDs/procs/flags match oracle cmd-table) and `content/base/landscape_sprites.txt` (extracted from `src/table/landscape_sprite.h`; used by GRF climate loader); engines/industries/houses/economy tables pending |
| C1 | RNG sequence | PASS | `oracle/golden/rng_1m.txt` (sha256 `fcf09c0e…`, two oracle runs identical); `/tmp/rng_verify` -> `RNG OK: verified 1000000 values`; `blood test engine` passed=7 |
| C2 | Date/calendar/economy timers | IN PROGRESS | `engine/calendar.blood` date fields match oracle 30d/1y goldens (test passes); timer callback dispatch not yet ported (see PORT_GAPS) |
| C3 | Command system | IN PROGRESS | command registry table (146 IDs/flags/procs) verified vs oracle cmd-table; test/execute/cost/error parity for every command pending |
| C4 | Terraform, clear, trees, water | NOT STARTED | |
| C5 | Towns | NOT STARTED | |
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
