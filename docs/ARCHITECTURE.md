# Architecture

OpenTTD-Blood is a faithful function-by-function port of OpenTTD 16.0 into
Blood. Parity with the original binary is the only measure of correctness;
the oracle is the answer key (see `oracle/FORMAT.md`).

## Layers

1. **Core simulation** (`engine/`): map, RNG, date/timers, command queue,
   economy, towns, industries, vehicles, stations/cargo, companies/finance,
   pathfinding. One Blood package per subsystem, behind an explicit
   interface so Phase G can replace a subsystem with a deterministic WASM
   rule module.
2. **Persistence** (`saveload/`): OpenTTD `.sav` reader/writer. Vanilla saves
   load with identical state; the internal map storage may grow beyond
   vanilla limits without changing vanilla behaviour.
3. **Content** (`grf/`, `content/`): a Blood GRF decoder and sprite cache.
   Vanilla tables (engines, cargos, industries, houses, economy constants)
   are extracted from the C++ source into `content/base/`; the engine reads
   content only through content packs. `base` is vanilla OpenTTD.
4. **Presentation** (`render/`, `ui/`, `audio/`): viewport, sprite sorting,
   windows, widgets, strings, fonts, sound and music. Rendering goes through
   a skin interface; `skins/classic` is pixel-exact OpenTTD.
5. **Network and scripting** (`net/`, `script/`): lockstep multiplayer and
   AI/GameScript bridge.
6. **Mod platform** (`mods/`, Phase G only): content pack hot reload,
   deterministic sandboxed WASM rule modules, skins, larger maps.

## Parity tooling

- `oracle/`: reproducible headless OpenTTD 16.0 build plus debug patches
  that dump map/state/viewport/window buffers, inject commands and record
  human sessions.
- `tools/diffstate`: first differing tick/object/field from two state dumps.
- `tools/diffimage`: first differing pixel -> tile -> sprite from two
  palette-index buffers, plus a diff PNG.
- `tools/progress`: runs all checkpoints and writes `PROGRESS.md`.
- `tests/`: unit, property and parity tests.

## Determinism rules

- Integer math, overflow, rounding, constants, table data, operation order
  and RNG calls match C++ exactly.
- No floating point where C++ uses integers.
- Oracle outputs must be byte-identical across two runs.
- A diff is fixed in the port, never in the oracle or tolerance.
