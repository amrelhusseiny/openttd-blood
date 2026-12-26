# Port gaps

Each entry names the exact C++ location, what is missing and why. Gaps are
never faked; they block only the checkpoints that depend on them.

| Date | C++ location | Subsystem | What is missing | Why / status |
|---|---|---|---|---|
| 2026-12-25 | (whole tree) | tooling | `git`, `curl`, C/C++ toolchain absent in the base Alpine image | Installed via `apk add`; documented in README. |
| 2026-12-25 | (whole tree) | tooling | Blood prebuilt binary needs glibc; sandbox is musl | Runs through Alpine `gcompat`; native builds use `clang`/`lld`. |
| 2026-12-25 | (whole tree) | port | All subsystems beyond A1 skeleton | Work in progress, tracked per checkpoint in PROGRESS.md. |
| 2026-12-26 | `src/saveload/*` | B2/C | Non-map savegame chunks (DATE, VEHS, CITY, INDY, STNN, PLYR, ...) are walked and skipped, not decoded | B2 map equality (11/11 saves, 0 diffs) is proven; decoding game-object chunks is the next saveload increment needed for C2+ state parity. |
| 2026-12-26 | `src/timer/timer_game_*.cpp` | C2 | No concrete simulation callbacks are registered yet (town growth, industry production, vehicle aging, ...), and `TimerGameTick` (tick-based timers) is not ported | The generic `TimerManager`/IntervalTimer/TimeoutTimer dispatch for calendar/economy triggers is ported and tested; C2 date fields match all 11 saves at 30d/1y. Concrete callbacks belong to the town/industry/vehicle subsystems tracked in C5–C12. |
| 2026-12-26 | `src/command.cpp` / `command_func.h` | C3 | Framework + 6 standalone misc command procs ported and verified; other 140 command procs await map/company/vehicle/town/industry/station subsystems | Registry (146 IDs/procs/flags), pause levels, InternalPost/Execute/ProcessResult and misc loan/pause/cheat/bank commands verified against command goldens (`CMD OK table=146 record=51 gates=4 snapshots=4`). |
| 2026-12-26 | `src/command.cpp` / `src/misc_cmd.cpp` | C3 | Tile bounds rejection in `InternalPost`, `ShowQuery` unsafe-unpause UI path, `NetworkHandlePauseChange`/window dirtying, desync logging and signal updates not ported | Depend on map bounds, net/UI/window/signal subsystems; documented in `docs/port-notes/command.md`. |
| 2026-12-26 | `src/newgrf.cpp`, `src/newgrf/newgrf_act*.cpp` | B1 | Unexercised NewGRF branches: generic GRM allocation/cross-GRF parameter reads (`ParamSet`), Action 14 parameter defaults, full TTDPatch flags table, GRF-ID/cargo/rail/road condition checks, and `ActivateOldTramDepot` WithTrack path | Base `openttd.grf` + `ogfxe_extra.grf` now match all four `sprites_full_*` digests (`extras checked=13702 diffs=0`, base/climate 6992, palette 16386). Gaps are only outside the base-set corpus and must be ported before arbitrary third-party NewGRFs. |
| 2026-12-26 | `src/table/palette_convert.h` | B1 | `_palmap_w2d` / `_palmap_d2w` Windows<->DOS recolour remap path not yet exercised against oracle | DOS palette base+animation and 257-byte recolour payloads are verified; OpenGFX is a DOS baseset so remap path is not active in corpus. |
| 2026-12-26 | `src/economy_type.h`, `table/pricebase.h`, `table/cargo_const.h`, `table/engines.h`, ... | B3 | Only command registry extracted into `content/base/`; engines/cargos/industries/houses/economy constants pending | Extraction tool framework in `tools/content-extract` is in place; additional table parsers needed. |
| 2026-12-26 | `tools/progress` | tooling | `tools/progress` generation tool not yet implemented; PROGRESS.md updated manually with real outputs | Needed before automated checkpoint reporting. |
