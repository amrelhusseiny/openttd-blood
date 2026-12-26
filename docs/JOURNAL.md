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
