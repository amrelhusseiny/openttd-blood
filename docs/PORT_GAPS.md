# Port gaps

Each entry names the exact C++ location, what is missing and why. Gaps are
never faked; they block only the checkpoints that depend on them.

| Date | C++ location | Subsystem | What is missing | Why / status |
|---|---|---|---|---|
| 2026-12-25 | (whole tree) | tooling | `git`, `curl`, C/C++ toolchain absent in the base Alpine image | Installed via `apk add`; documented in README. |
| 2026-12-25 | (whole tree) | tooling | Blood prebuilt binary needs glibc; sandbox is musl | Runs through Alpine `gcompat`; native builds use `clang`/`lld`. |
| 2026-12-25 | (whole tree) | port | All subsystems beyond A1 skeleton | Work in progress, tracked per checkpoint in PROGRESS.md. |
| 2026-12-26 | `src/saveload/*` | B2/C | Non-map savegame chunks (DATE, VEHS, CITY, INDY, STNN, PLYR, ...) are walked and skipped, not decoded | B2 map equality (11/11 saves, 0 diffs) is proven; decoding game-object chunks is the next saveload increment needed for C2+ state parity. |
| 2026-12-26 | `src/timer/timer_game_*.cpp` | C2 | Timer callback dispatch/registration (`TimerManager::Elapsed` loops over registered Interval/Timeout timers) not ported | Date/calendar/economy date field transitions match oracle 30d/1y goldens; callbacks belong to town/industry/vehicle systems not yet ported. |
| 2026-12-26 | `src/command.cpp` / `command_func.h` | C3 | Test/execute/cost/error parity for every command not ported; only registry (146 IDs/procs/flags) extracted and verified against oracle | Full command procs require map/company/vehicle subsystems. |
| 2026-12-26 | `src/newgrf.cpp`, `src/newgrf/newgrf_act*.cpp` | B1 | NewGRF action processing for `media/baseset/openttd.grf` and `ogfxe_extra.grf` (actions 0,5,18,7,12,11,20,8,2,10,13,9,16,1,3,6) not ported | Base 4896 sprites + all 3 climate indexed files (6992 checked) match oracle byte-for-byte; extras cover IDs 4896+ (~3376 sprite cache entries). |
| 2026-12-26 | `src/table/palettes.h`, `src/palette.cpp` | B1 | Palette table, `_extra_palette_values`, `DoPaletteAnimations`, Windows<->DOS `_palmap_w2d/_palmap_d2w` remap not ported/verified against oracle | Recolour sprite payload bytes are decoded and matched for the DOS OpenGFX base palette; palette colours and animation frames still pending. |
| 2026-12-26 | `src/economy_type.h`, `table/pricebase.h`, `table/cargo_const.h`, `table/engines.h`, ... | B3 | Only command registry extracted into `content/base/`; engines/cargos/industries/houses/economy constants pending | Extraction tool framework in `tools/content-extract` is in place; additional table parsers needed. |
| 2026-12-26 | `tools/progress` | tooling | `tools/progress` generation tool not yet implemented; PROGRESS.md updated manually with real outputs | Needed before automated checkpoint reporting. |
