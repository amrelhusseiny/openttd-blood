# C6 Industries port notes

## Scope
C6 will port OpenTTD 16.0 industry loading, state, generation/placement, monthly
production, cargo acceptance/production, closure/construction, and the industry
commands/actions, then verify 30-day/1-year parity on the corpus saves.

## Reference C++ files/functions
- `src/industry.h` / `src/industry.cpp`: `Industry` fields, pool, iterate,
  `GetIndustrySpec`, acceptance/production helpers.
- `src/saveload/industry_sl.cpp`:
  - `INDYChunkHandler::Load` / `Save` (industry object array)
  - `_industry_desc` scalar fields (`location.tile`, `location.w`, `location.h`,
    `town`, `neutral_station`, `prod_level`, `counter`, `type`, `owner`,
    `random_colour`, `last_prod_year`, `was_cargo_delivered`, `ctlflags`,
    `founder`, `construction_date`, `construction_type`, `selected_layout`,
    `exclusive_supplier`, `exclusive_consumer`, `psa`, `random`, `text`,
    `valid_history`)
  - `SlIndustryAccepted` / `SlIndustryProduced` nested cargo lists and monthly
    history lists
- `src/industry_cmd.cpp` (next increments): `IndustryTick`, production and
  cargo delivery, `CmdBuildIndustry`, `CmdFundIndustry`, `CmdIndustrySetFlags`,
  `CmdIndustrySetExclusiveSupplier/Consumer`, `ChangeIndustryProduction`,
  `CanBuildIndustry`, `PlaceIndustry`, `GenerateIndustries`, industry tile
  procs.
- `src/industry_map.h` / `src/industrytype.h` / `src/newgrf_industries.cpp`:
  map accessors, industry specs/layouts, NewGRF callbacks.

## Implemented increments
### C6 INDY scalar load increment
- `saveload/industry_sl.blood` ports `INDYChunkHandler::Load` scalar decode for
  the active OTTD 16.0 `_industry_desc` fields using the on-disk table header
  and object length-delimited records. Nested `accepted`/`produced` cargo and
  history descriptors remain skipped (recorded in `docs/PORT_GAPS.md`).
- `tools/c6-verify` loads all 11 corpus saves and compares decoded industry
  `id/type/tile/prod_level/counter` against the oracle `OTTD-STATE 1` industry
  lines in `oracle/saves/<save>.state`.

## Remaining gaps
- Nested accepted/produced cargo arrays, waiting counters and monthly histories.
- Runtime `Industry` engine state, industry tile loop/map accessors, monthly
  production/closure, cargo delivery/acceptance, industry construction and all
  industry commands/actions, NewGRF industry callbacks/layouts.
