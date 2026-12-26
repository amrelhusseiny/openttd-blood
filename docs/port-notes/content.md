# Subsystem: vanilla content pack (`content/base/*.txt`)

Verified in OpenTTD 16.0 (`vendor/openttd`, commit `c86acf0b05839aa7b973bef5f8591a60caa8a13a`).
`tools/content-extract` (Blood) reads the C++ tables directly and emits
tab-separated text packs under `content/base/`; `content/base/CHECKSUMS.txt`
records the FNV-1a64 fingerprint of every generated file.

| Generated pack | C++ tables / definitions | Key contents |
|---|---|---|
| `commands.txt` | `src/command_type.h` (`Commands`, `CommandFlag`, `CommandType`), `DEF_CMD_TRAIT` entries in `src/*_h` | 146 commands: id, enum name, proc name, flag bitmask, `CommandType` ordinal |
| `landscape_sprites.txt` | `src/table/landscape_sprite.h` (`_landscape_spriteindexes_arctic`, `_tropic`, `_toyland`) | 22/33/66 inclusive sprite ranges |
| `palette.txt` | `src/table/palettes.h` (`_palette`, `_extra_palette_values`) | 256 DOS base colours + 56 animation colours |
| `cargoes.txt` | `src/table/cargo_const.h` (`_default_cargo`, `_default_climate_cargo`), `src/cargo_type.h`, `src/cargotype.h` (`CargoClass`, `TownAcceptanceEffect`) | 35 cargo specs (bitnum, label, colour, weight, multiplier, classes, initial payment, transit periods, freight/effect, strings, sprite) + 4 climate cargo rows of 12 entries |
| `engines.txt` | `src/table/engines.h` (`_orig_engine_info`, `_orig_rail_vehicle_info`, `_orig_road_vehicle_info`, `_orig_ship_vehicle_info`, `_orig_aircraft_vehicle_info`), `src/engine_type.h`, `src/rail_type.h`, `src/sound_type.h`, `src/economy_type.h`, `src/timer/timer_game_common.h`, `src/timer/timer_game_tick.h` | 256 engine infos, 116 rail vehicles, 88 road vehicles, 11 ships, 41 aircraft, plus base year/intro offset/aging period/invalid ID |
| `prices.txt` | `src/table/pricebase.h` (`_price_base_specs`), `src/economy_type.h`, `src/newgrf.h` (`GrfSpecFeature`) | 71 price base specs (start price, category, feature, fallback) + 16 economy constants (`MIN_CARGO_SCALE`, `LOAN_INTERVAL`, `INITIAL_LOAN`, `MAX_LOAN_LIMIT`, `MAX_INFLATION`, price modifiers, track-bit factors, ...) |
| `industries.txt` | `src/table/build_industry.h` (`_origin_industry_specs` `MI`, `_origin_industry_tile_specs`, `IndustryTileLayout`, layout lists, sound lists), `src/industrytype.h`, `src/industry_type.h`, `src/slope_type.h`, `src/landscape_type.h`, `src/sound_type.h`, `src/cargo_type.h` | 60 tile layouts, 37 layout lists, 4 sound lists, 37 industry specs, 175 tile specs |
| `houses.txt` | `src/table/town_land.h` (`_original_house_specs` `MS`), `src/house.h` (`HouseSpec`, `BuildingFlag`, `HouseZone`, `HOUSE_*`), `src/cargo_type.h`, `src/timer/timer_game_common.h` (`MAX_YEAR`) | 110 original house specs (years, population, removal/rating values, acceptance/labels, flags, zones, defaults) |

Verified C++ symbols/names: `MK`/`MI`/`MS` table macros, `_default_cargo`,
`_default_climate_cargo`, `_orig_engine_info`, `_orig_rail_vehicle_info`,
`_orig_road_vehicle_info`, `_orig_ship_vehicle_info`,
`_orig_aircraft_vehicle_info`, `_price_base_specs`,
`_origin_industry_specs`, `_origin_industry_tile_specs`,
`_original_house_specs`, `_palette`, `_extra_palette_values`,
`_landscape_spriteindexes_*`.

## Formats and checksum test

All files use a version header (`OTTD-<NAME> 1`) and documented column order
implemented symmetrically by `tools/content-extract/main.blood` and
`engine/content_tables.blood` / `grf/palette.blood` / `grf/landscape.blood`.
The loader parses every field into typed structs and reserializes canonical
bytes; `tools/content-verify` checks:
1. reserialized bytes equal `content/base/<file>` byte-for-byte,
2. FNV-1a64 of those bytes equals the C++ extraction entry in
   `content/base/CHECKSUMS.txt`,
3. counts and spot-checked values against the C++ tables (e.g. cargo 0
   passengers, engine 0 intro 703092, price StationValue=100, coal mine
   prospect 0xB3333333, house 0 population 187).

Reproduce with `sh scripts/extract-content.sh`; verify with
`/tmp/content_verify /workspace/openttd-blood` (build:
`blood build content_verify.main -o /tmp/content_verify`).

## Current coverage / gaps

Extracted: commands, landscape sprite indices, palette, cargoes, engines
(engine + rail/road/ship/aircraft), prices/economy constants, industries
(specs/tiles/layouts/sounds), houses (specs). Remaining vanilla tables not yet
extracted (needed by later subsystems): town name tables (`src/table/townname.h`),
bridge/road/rail/airport/station/object definitions, town draw-tile sprite
tables (`_town_draw_tile_data`), industry draw-tile tables, music/sound
playlists, and string tables (`src/lang/english.txt` is handled by the UI string
loader later). NewGRF dynamic content is out of scope for base packs.
