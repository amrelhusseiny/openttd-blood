# Oracle output formats (version 1)

The oracle is OpenTTD 16.0 (commit `c86acf0b05839aa7b973bef5f8591a60caa8a13a`)
with `oracle/patches/0001-oracle-debug.patch` applied. It is built by
`oracle/build.sh` with `OPTION_DEDICATED=ON` plus the patched 8bpp-simple blitter and
`oracle` video driver, and runs headlessly with the (in-memory 8bpp palette-index screen, 8bpp-simple
blitter), `null` sound and `null` music. In oracle mode wall-clock realtime
timers and window animation deltas are frozen so runs are deterministic.

All multi-byte numeric values in the text formats are decimal unless noted.

## Command line

```sh
OTTD_ORACLE=1 OTTD_ORACLE_SCRIPT=script.txt \
OTTD_ORACLE_RES=640x480 HOME=oracle/home \
oracle/build/openttd -v oracle -s null -m null -b 8bpp-simple \
  -I OpenGFX -g oracle/saves/basic.sav
```

`OTTD_ORACLE=1` enables instrumentation. `OTTD_ORACLE_SCRIPT` is a script
executed by the oracle video driver after the initial game/world is ready
(see below). `OTTD_ORACLE_RES` sets the screen resolution.

## Oracle script (version 1)

One command per line, whitespace separated; `#` starts a comment line.

| Line | Effect |
|---|---|
| `ticks N` | Advance N game ticks (GameLoop + InputLoop + UpdateWindows). |
| `run-days N` | Advance until `TimerGameEconomy::date` has increased by N days. |
| `at FRAME` | Advance ticks until the oracle frame counter equals FRAME. |
| `rng-seq PATH COUNT SEED` | Write COUNT values of a fresh `Randomizer` seeded with SEED, one 8-hex-digit value per line. |
| `dump-map PATH` | Write a map dump (below). |
| `dump-map-checksum PATH` | Write an `OTTD-MAPCHECKSUM 1` snapshot (below) with the 64-bit FNV-1a map tile checksum. |
| `dump-state PATH` | Write a state dump including hash line. |
| `dump-hash PATH` | Write `<16 hex digits>\n` (FNV-1a 64 of state body). |
| `dump-command-state PATH` | Write an `OTTD-CMDSTATE 1` command/company/pause snapshot (below). |
| `dump-vehicle-detail PATH` | Write an `OTTD-VEHICLES 1` snapshot with detailed vehicle scalar fields and chain links (below). |
| `dump-vehicle-cache PATH` | Write an `OTTD-VEHICLE-CACHE 1` snapshot of train consist caches (below). |
| `dump-train-motion PATH` | Write an `OTTD-TRAIN-MOTION 1` snapshot of train tick/movement state (below). |
| `vehicle-ticks N` | Advance `TimerGameTick::counter` by one and call `CallVehicleTicks()` `N` times without running the economy/tile/landscape loops (used for train movement/vehicle-tick goldens). |
| `tile-loop TILE` | Run the ported tile-loop proc for tile index `TILE` on the current map and game tick (used for C4 clear/tree/water loop goldens). |
| `tree-ticks N` | Advance `TimerGameTick::counter` by one and call `OnTick_Trees()` `N` times (used for C4 periodic tree-spread goldens). |
| `town-ticks N` | Advance `TimerGameTick::counter` by one and call `OnTick_Town()` `N` times (used for the C5 town tick golden). |
| `industry-ticks N` | Advance `TimerGameTick::counter` by one and call `OnTick_Industry()` `N` times (used for C6 industry production goldens). |
| `set-economy-date DATE FRACT DAYS` | Call `TimerGameEconomy::SetDate(DATE, FRACT)` and set `days_since_last_month = DAYS`; used to position targeted C6 monthly-update goldens. |
| `set-economy-fluct N` | Set `_economy.fluct` to the signed int16 value `N`; used by C6 cargo/recession goldens. |
| `set-raw-industry-construction N` | Set `_settings_game.construction.raw_industry_construction` to `N` (0 none, 1 normal, 2 prospect); used by C6 non-deity build goldens. |
| `set-generating-world 0|1` | Set `_generating_world`; used by C6 map-generation construction goldens. |
| `set-custom-industry-number N` | Set `_settings_game.game_creation.custom_industry_number`; used by C6 custom-density generation goldens. |
| `generate-industries` | Call `Map::CountLandTiles()` then `GenerateIndustries()` with `_generating_world=true`; used by C6 map-fill goldens. |
| `industry-month` | Run the economy monthly industry callback body (`_industry_builder.EconomyMonthlyLoop`, `UpdateIndustryStatistics`, closure/`ChangeIndustryProduction`); used by C6 industry monthly goldens. |
| `industry-day N` | Run the economy daily industry callback body N times (`ChangeIndustryProduction(false)` random industry loop; FundedOnly no-place verification). |
| `set-industry-settings TYPE DENSITY` | Set `_settings_game.economy.type` and `_settings_game.difficulty.industry_density` ordinals (used by C6 original-economy daily goldens). |
| `dump-economy-state PATH` | Write an `OTTD-ECONOMY 1` snapshot of industry daily counter/increment, wanted industries, economy type and industry density (below). |
| `dump-builder-state PATH` | Write an `OTTD-BUILDER 1` snapshot of economy fluct, wanted_inds and all 240 IndustryBuildData entries (below). |
| `set-game-mode N` | Set `_game_mode` to the `GameMode` ordinal (0 Menu, 1 Normal, 2 Editor, 3 Bootstrap); used by the C4 editor river golden. |
| `dump-town-state PATH` | Write an `OTTD-TOWNSTATE 1` snapshot of all town decoded fields (below). |
| `dump-industry-state PATH` | Write an `OTTD-INDSTATE 1` snapshot of detailed industry state, cargo slots and histories (below). |
| `render-viewport PATH W H TILEX TILEY ZOOM PALFRAME` | Render a standalone world viewport centred on tile (TILEX,TILEY), size W x H, zoom 0..5. |
| `render-window PATH CLASS NUM W H PALFRAME` | Render a window region from the current screen (NUM=-1 picks the first window of CLASS). |
| `render-screen PATH PALFRAME` | Render the full current screen. |
| `cmd NAME ARGS...` | Inject a command at the current frame (see `oracle_cmd.cpp`): `terraform`, `money-cheat`, `increase-loan`, `decrease-loan`, `set-company-max-loan`, `change-bank-balance`, `build-industry-post`, `build-industry-company-post TILE TYPE FIRST_LAYOUT FUND SEED COMPANY [ERR]`, `industry-set-flags-post`, `industry-set-exclusivity-post`, `industry-set-text-post IND_ID TEXT_HEX [ERR]` (TEXT_HEX is the raw serialized `EncodedString`, or `-` for empty), `industry-set-production-post`, `remove-rail TILE TRACK`, `remove-rail-long END START TRACK`, `remove-signal TILE TRACK`, `build-signal-long TILE END TRACK SIGTYPE SIGVAR MODE AUTOFILL MINIMISE_GAPS DENSITY`, `remove-signal-long TILE END TRACK AUTOFILL`, `build-bridge END START TRANSPORT BRIDGE RAILTYPE ROADTYPE`, `build-tunnel START TRANSPORT RAILTYPE ROADTYPE`, `convert-rail END START TOTYPE DIAGONAL`, `set-company-avail-railtypes COMPANY MASK` (test setup), `set-interactive-random SEED` (test setup: seeds `_interactive_random` only), `build-vehicle-post TILE ENGINE USE_FREE CARGO` (railed-vehicle command via `Post` so test/exec costs and RNG are recorded; `build-vehicle` remains the legacy direct `Do` helper), `sell-vehicle-post VEHICLE SELL_CHAIN BACKUP_ORDER` (rail vehicle sale via `Post`, location taken from the target vehicle tile or 0), `reverse-train-post VEHICLE REVERSE_SINGLE` (rail direction flip via `Post`, location taken from the target train tile or 0), `move-rail-vehicle-post SRC DEST MOVE_CHAIN` (rail chain move via `Post`, location taken from the source train tile or 0), `refit-vehicle-post VEHICLE CARGO SUBTYPE AUTO_REFIT ONLY_THIS NUM_VEHICLES` (rail refit via `Post`, location taken from the target vehicle tile or 0), `start-stop-vehicle-post VEHICLE EVALUATE_CB` (rail start/stop via `Post`, location taken from the target vehicle tile or 0), `change-service-interval-post VEHICLE INTERVAL CUSTOM PERCENT` (vehicle service interval via `Post`), and existing build ops. |
| `set-vehicle-dest VEHICLE TILE` | Test setup: directly set a vehicle's `dest_tile` (used by ship movement experiments). |
| `place-ship VEHICLE TILE DIR STATE` | Test setup: place a ship on a water tile with direction and TrackBits state (used by ship movement goldens). |
| `ship-dest VEHICLE TILE` | Test setup: set a ship destination with a non-order-list depot order to exercise destination pathfinding. |
| `ship-set-running-ticks VEHICLE N` | Test setup: set a ship `running_ticks` for running-cost tests. |
| `ship-economy-day VEHICLE N` | Test call: invoke `Ship::OnNewEconomyDay()` N times. |
| `ship-calendar-day VEHICLE N` | Test call: invoke `Ship::OnNewCalendarDay()` N times. |
| `ship-set-breakdown VEHICLE CTR DELAY` | Test setup: set ship breakdown counter/delay for movement tests. |
| `ship-pf-max-nodes N` | Test setup: override ship low-level YAPF max search nodes (default 5120). |

| `load PATH` | Load a savegame (switch to LoadGame mode and tick once). |
| `load-raw PATH` | Load a savegame directly without advancing a tick (map == saved map). |
| `save PATH` | Save the current game to PATH. |
| `record PATH INITIAL_SAVE` | Begin recording commands to PATH. |
| `record-end` | End the recording. |
| `quit` | Stop the script and exit. |

`PALFRAME` is the palette animation frame counter value recorded in the
output header; when > 0 the driver advances `DoPaletteAnimations()` that many
times before rendering.

## OTTD-MAP 1 (text)

```
OTTD-MAP 1
size_x <uint>
size_y <uint>
tiles <uint>
<tile_index> <type> <height> <m1> <m2> <m3> <m4> <m5> <m6> <m7> <m8>
...
```

One line per tile in ascending tile index order, all raw `TileBase` fields
(`type`, `height`, `m1`..`m5`) and `TileExtended` fields (`m6`..`m8`).

## OTTD-VEHICLES 1 (text)

Deterministic detailed vehicle snapshot produced by `dump-vehicle-detail PATH`
(used by train/vehicle goldens to verify hidden transport state, chain links,
unit numbers, random bits and depot state):

```
OTTD-VEHICLES 1
vehicles <count>
vehicle <id> type <VehicleType> subtype <uint8> tile <TileIndex> dest <TileIndex>
    x <int32> y <int32> z <int32> dir <Direction> owner <Owner>
    engine <EngineID> unit <uint16> speed <uint16> cargo_type <CargoType>
    cargo <uint32> cargo_cap <uint16> refit_cap <uint16>
    profit <int64> profit_last <int64> value <int64>
    reliability <uint16> rel_spd <uint16> max_age <int32>
    service_date <int32> service_date_ngrf <int32> service_interval <uint16>
    build_year <int32> random <uint16> group <GroupID>
    vehstatus <uint8> vehicle_flags <uint16>
    rail_flags <uint16> railtypes <uint64> track <uint8>
    spritenum <uint8> next <VehicleID> prev <VehicleID>
    first <VehicleID> last <VehicleID>
```

Null pointers are printed as `4294967295`. For non-train vehicles `rail_flags`
and `railtypes` are `0` and `track` is `255`.

## OTTD-VEHICLE-CACHE 1 (text)

Deterministic train cache snapshot produced by `dump-vehicle-cache PATH`:

```
OTTD-VEHICLE-CACHE 1
vehicles <count>
cache <id> type <VehicleType> power <uint32> max_te <uint32> weight <uint32>
    axle <uint32> slope <uint32> air_drag <uint32> total_length <uint16>
    veh_length <uint8> max_speed <uint16> max_track_speed <uint16>
    acceleration <uint8> first_engine <EngineID> cargo_cap <uint16>
    refit_cap <uint16> railtypes <uint64> compatible <uint64>
    rail_flags <uint16>
```

For non-train vehicles the train-only cache fields are emitted as `0`
(`first_engine` as `65535`).

## OTTD-TRAIN-MOTION 1 (text)

Deterministic train tick/movement snapshot produced by `dump-train-motion PATH`:

```
OTTD-TRAIN-MOTION 1
trains <count>
train <id> tick_counter <uint8> running_ticks <uint8>
    current_order_time <int32> subspeed <uint8> progress <uint8>
    acceleration <uint8> motion_counter <uint32> wait_counter <uint16>
    force_proceed <uint8> crash_anim_pos <uint16> flags <uint16>
    cargo_age_counter <uint16> cargo_age_period <uint16>
    day_counter <uint8> breakdown_ctr <uint8> breakdown_delay <uint8>
    breakdown_chance <uint8> breakdowns <uint8> gv_flags <uint16>
    last_speed <uint16> max_curve_speed <uint16>
    curve_speed_mod <int16> tilt <0|1> order_type <uint8>
```

Only train vehicles are emitted (`trains` is the train count). `flags` is the
train `VehicleRailFlag` bitset.

## OTTD-STATE 1 (text)

```
OTTD-STATE 1
frame <uint64>
tick <uint64 TimerGameTick::counter>
date <int32 TimerGameEconomy::date>
date_fract <uint16>
year <int32>
month <uint8>
calendar_date <int32>
calendar_date_fract <uint16>
calendar_year <int32>
calendar_month <uint8>
rng <uint32 state0> <uint32 state1>
irng <uint32 state0> <uint32 state1>
companies <count>
company <id> money <Money> inaugurated <year> ai <0|1>
vehicles <count>
vehicle <id> type <VehicleType> tile <TileIndex> dest <TileIndex> speed <uint16>
        dir <Direction> owner <Owner> cargo_type <CargoType> cargo <uint>
        cargo_cap <uint16> profit <Money>
towns <count>
town <id> xy <TileIndex> population <uint32> houses <uint32>
industries <count>
industry <id> type <IndustryType> tile <TileIndex> prod <uint8> counter <uint16>
stations <count>
station <id> xy <TileIndex> owner <Owner> facilities <uint8> cargo <uint>
cargo_packets <uint>
map_checksum <16 hex digits FNV-1a 64 over raw tile bytes>
hash <16 hex digits FNV-1a 64 over all preceding bytes>
```

`map_checksum` hashes tile fields in tile index order using the 11 raw bytes
per tile (`type, height, m1, m2 lo, m2 hi, m3, m4, m5, m6, m7, m8 lo, m8 hi`).
`hash` is the 64-bit FNV-1a hash (offset basis `1469598103934665603`, prime
`1099511628211`) of the dump text without the final `hash` line.

## OTTD-IDX 1 (binary-ish palette-index buffer)

```
OTTD-IDX 1\n
width <W>\n
height <H>\n
zoom <Z>\n
camera <X> <Y>\n
palette_frame <P>\n
```

Immediately followed by `W * H` raw bytes, row-major top-to-bottom,
left-to-right. Each byte is an OpenTTD 8bpp palette index (the 8bpp-simple
blitter target buffer). For viewport renders `camera` is the centre tile
coordinate, `zoom` the ZoomLevel; for window/screen renders `camera` is the
window top-left or `0 0`.

## OTTD-ECONOMY 1 (text)

Industry/economy settings and daily-change counters used by C6 daily goldens:

```
OTTD-ECONOMY 1
industry_daily_change_counter <uint32>
industry_daily_increment <uint32>
wanted_inds <uint32>
economy_type <uint8 ordinal>
industry_density <uint8 ordinal>
```

## OTTD-BUILDER 1 (text)

Normal-density industry builder state used by C6 builder goldens:

```
OTTD-BUILDER 1
fluct <int16>
wanted_inds <uint32>
build <itype> probability <uint32> min_number <uint8> target_count <uint16>
      max_wait <uint16> wait_count <uint16>
... (all 240 industry types in ascending order)
```

## OTTD-MAPCHECKSUM 1 (text)

Deterministic map-only checksum snapshot used by C6 tick goldens (avoids the
time-seeded interactive RNG fields of full `OTTD-STATE 1` dumps):

```
OTTD-MAPCHECKSUM 1
map_checksum <16 hex digits FNV-1a 64 over raw tile bytes>
```

`map_checksum` uses the same per-tile byte sequence and FNV-1a hash as
`OTTD-STATE 1`.

## OTTD-CMDSTATE 1 (text)

Command-system state snapshot used to verify pause and company money/loan mutations.

```
OTTD-CMDSTATE 1
pause_mode <uint8 bitset of PauseMode>
current_company <uint8>
local_company <uint8>
companies <count>
company <id byte> money <int64> current_loan <int64> max_loan <int64> max_loan_effective <int64>
...
```

The `<id byte>` is `CompanyID::base()` streamed as a raw byte; in company 0
snapshots this is a NUL byte between `company ` and ` money`.

## OTTD-RECORD 1 (text)

Gameplay recorder of a real session. The header names the initial savegame;
each executed command records its exact oracle frame, game tick, date,
date_fract, company, command id/name, serialized arguments (hex, network
encoding `EndianBufferWriter<CommandDataBuffer>`), test/exec cost, failure
flags and error string ids.

```
OTTD-RECORD 1
save <path>
frame <N>
cmd <frame> <tick> <date> <date_fract> <company> <cmd_id> <name> <args_hex>
    <test_cost> <test_failed> <test_err> <exec_cost> <exec_failed> <exec_err> <failed>
...
end <frame>
```

## OTTD-CMDSTATE 1 (text)

Command-related company and pause state captured by `dump-command-state`.
`company <id>` prints the raw `CompanyID::base()` byte; company 0 therefore
appears as a NUL byte.

```
OTTD-CMDSTATE 1
pause_mode <uint8 PauseModes::base()>
current_company <uint8>
local_company <uint8>
companies <count>
company <id> money <int64> current_loan <int64> max_loan <int64> max_loan_effective <int64>
...
```

`max_loan` is the stored company override (`INT64_MIN` means default);
`max_loan_effective` is `Company::GetMaxLoan()`, which falls back to the
economy maximum loan.

## OTTD-C4SETTINGS 1 (text)

Landscape/terraform command settings, prices, RNG and company limits:

```
OTTD-C4SETTINGS 1
map_height_limit <uint8>
max_bridge_height <uint8>
freeform_edges <0|1>
extra_dynamite <0|1>
extra_tree_placement <uint8>
build_on_slopes <0|1>
autoslope <0|1>
landscape <uint8>
snow_line_height <uint8>
dist_local_authority <uint8>
construction_cost <int>
vehicle_costs <int>
inflation_prices <int>
current_company <uint8>
local_company <uint8>
tick <uint64 TimerGameTick::counter>
trees_tick_ctr <uint8 _trees_tick_ctr>
rng0 <uint32>
rng1 <uint32>
price <index> <int>
...
company <id> money <int> terraform_limit <uint32> clear_limit <uint32> tree_limit <uint32>
...
```

`dump-c4-settings PATH` writes this format. Script command additions for C4
(command-recorded via `Post`): `terraform-post TILE SLOPE UP`,
`level-post END START DIAGONAL MODE`, `clear-area-post END START DIAGONAL`,
`build-canal-post TILE START WATERCLASS DIAGONAL`, `build-lock-post TILE`,
`town-cargo-goal-post TOWN TAE GOAL [ERR]`, `town-growth-rate-post TOWN RATE [ERR]`,
`town-rating-post TOWN COMPANY RATING [ERR]`.
C4 tile-loop goldens additionally use `tile-loop TILE` with the committed
`c4_loops_<climate>.tiles` lists and compare the resulting map and
`OTTD-C4SETTINGS 1` snapshot. C4 periodic tree goldens use `tree-ticks N`
(4096 ticks for flat/arctic/tropic) and compare the map, RNG,
`trees_tick_ctr` and tick fields.


## OTTD-TOWNSTATE 1 (text)

One line per `Town::Iterate()` entry, used by C5 town-load verification:

```
OTTD-TOWNSTATE 1
town <id> xy <TileIndex> grfid <uint32> nametype <uint16> nameparts <uint32>
    namehex <hex bytes> flags <uint8> statues <uint16> have_ratings <uint16>
    ratings <count> <uint16 raw>... unwanted <count> <uint8 raw>...
    goal <count> <uint32>... time_until_rebuild <uint16> grow_counter <uint16>
    growth_rate <uint16> fund_buildings_months <uint8> road_build_months <uint8>
    exclusivity <uint8> exclusive_counter <uint8> larger_town <0|1>
    layout <uint8> valid_history <uint64> population <uint32> houses <uint32>
```

`namehex` hex-encodes the stored custom town name bytes. `ratings` values are
the raw two's-complement `int16_t` bit patterns; `unwanted` raw `int8_t` byte
patterns. Each line is space-separated. Nested cargo histories and encoded
text are not included in this version.


## OTTD-INDSTATE 1 (text)

One line per `Industry::Iterate()` entry, used by C6 industry-state
verification:

```
OTTD-INDSTATE 1
industries <count>
industry <id> type <uint8> tile <TileIndex> w <uint8> h <uint8>
    town <id|65535> neutral_station <id|65535> prod <uint8> counter <uint16>
    owner <uint8> random_colour <uint8> last_prod_year <int32>
    was_cargo_delivered <uint8> ctlflags <uint8> founder <uint8>
    construction_date <int32> construction_type <uint8>
    selected_layout <uint8> exclusive_supplier <uint8>
    exclusive_consumer <uint8> psa <id|0> random <uint16>
    texthex <hex bytes> [textrawhex <hex bytes>] valid_history <uint64>
    accepted <count> [cargo waiting last_accepted accumulated_waiting hcount
        (accepted waiting)*hcount]...
    produced <count> [cargo waiting rate hcount
        (production transported)*hcount]...
```

`accepted`/`produced` encode variable cargo slots. `hcount` is 0 for a null
accepted history or 61 (`HISTORY_RECORDS`) when present; each history record
is a pair of `uint16_t` fields. `texthex` hex-encodes the decoded encoded text.
`textrawhex` is emitted only when the stored raw `EncodedString` is non-empty
and contains its serialized bytes (without the command-buffer NUL terminator).
