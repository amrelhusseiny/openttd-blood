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

## Current gaps

- Nested CITY supplied/accepted cargo histories, received stats, acceptance
  matrix, persistent storage list and encoded text are skipped by the reader;
  `text` is stored as raw decoded bytes but not covered by the oracle snapshot.
- `InitializeBuildingCounts`/`IncreaseBuildingCount`, town radius/kd-tree
  caches, `Town::UpdateVirtCoord` and station proximity lists are not modeled.
- Town commands, ratings/town actions, town growth (`TownTickHandler`),
  house construction/removal, NewGRF house translation (`HIDS`) and town timer
  callbacks remain for later C5 increments.
- Only current-format 16.0 saves are decoded; pre-16.0 compatibility tables
  are not ported. The oracle `OTTD-TOWNSTATE 1` format is documented in
  `oracle/FORMAT.md`.
