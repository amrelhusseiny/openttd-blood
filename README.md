# OpenTTD-Blood

A function-by-function port of OpenTTD 16.0 to the
[Blood](https://github.com/anomalyco/blood) programming language, targeting
Blood -> WebAssembly in the browser with a native Blood server, verified
against the original OpenTTD 16.0 binary (the "oracle").

- Status: see [PROGRESS.md](PROGRESS.md) and [docs/JOURNAL.md](docs/JOURNAL.md)
- Architecture: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- Known gaps: [docs/PORT_GAPS.md](docs/PORT_GAPS.md)
- Pinned sources: [SOURCES.md](SOURCES.md)

## Status

- Active milestone: see `docs/MILESTONE_LOCK`; next task: `docs/NEXT.md`
- Progress (STATE-VERIFIED files): see the generated summary at the top of `PROGRESS.md`
- Highlights: savegame parity (all 62 chunks) on all non-vehicle corpus saves after 30 days (M3a–M3c)
- Rules for agents: `AGENTS.md`; goal and method: `TARGET.md`; decisions: `docs/adr/`

## Build and run

Prerequisites (Alpine 3.24 in the sandbox): `git curl build-base cmake
pkgconf zlib-dev libpng-dev xz-dev freetype-dev fontconfig-dev icu-dev
gcompat libstdc++ clang lld`.

```sh
sh scripts/fetch-sources.sh          # vendors OpenTTD 16.0, Blood, assets
export PATH="$PWD/vendor/blood:$PATH"
blood test                           # workspace tests
sh oracle/build.sh                   # build headless oracle (dedicated + 8bpp + oracle driver)
sh oracle/scripts/make_corpus.sh     # regenerate A4 base saves
sh oracle/scripts/make_goldens.sh    # regenerate 30d/1y state-hash goldens
```

Oracle outputs are documented in `oracle/FORMAT.md`.

## Layout

| Path | Contents |
|---|---|
| `engine/` | core simulation in Blood (map, commands, rng, timers, subsystems) |
| `saveload/` | `.sav` reader/writer |
| `grf/` | GRF decoder, sprite cache, palette |
| `render/` | viewport, sprite sorting, skins (classic) |
| `ui/` | windows, widgets, strings, fonts |
| `audio/` | sound and music |
| `net/` | lockstep server/client protocol |
| `script/` | AI/GameScript bridge |
| `mods/` | mod loader, hot reload, WASM rule modules (phase G) |
| `content/base/` | generated vanilla content pack |
| `web/` | browser entry point / WASM host |
| `server/` | native Blood server binary |
| `oracle/` | oracle build, patches, formats, saves, goldens, recordings |
| `tools/` | diffstate, diffimage, progress, content-extract |
| `tests/` | unit, property and parity tests |
| `docs/` | architecture, gaps, journal, subsystem port notes |

## License

GPL-2.0. See [LICENSE](LICENSE) and [CREDITS.md](CREDITS.md).
