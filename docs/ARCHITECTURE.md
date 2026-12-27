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


## S0 hybrid decision (YES)

Blood can call C functions and be called from C, natively and in WASM.
Evidence from `tools/s0-spike` (Blood 0.0.23, clang 22):
- native `blood build s0_spike.main` -> `5 20` (Blood calls C `c_add`, C calls
  exported Blood `blood_mul`).
- wasm `blood build s0_spike.main --target wasm32-unknown-unknown --emit cdylib`
  -> Node instantiates the module with no imports; `spike_add(2,3) == 5`
  (WASM -> C -> WASM) and `blood_mul(4,5) == 20` (WASM -> Blood).
Decision: use hybrid mode as the migration target: the C++ oracle engine is
the host, and ported Blood files replace C++ counterparts file by file behind
explicit ABI boundaries.  The pure-Blood engine remains the long-term target
and is verified against the same oracle; no C++ behavior is changed to
accommodate Blood.


## T1/T2/T3 tooling (M0)

- `tools/cpp-ast/extract.py` invokes the Clang C++ AST helper
  `tools/cpp-ast/ast_extract.cpp` using the oracle `compile_commands.json`
  flags and writes compact per-file JSON under `docs/ast/src/<file>.cpp.json`
  (structs with ordered fields/types, enums with values, constants/tables,
  function signatures and call graph). `ast_filter.c` is the fallback
  streaming filter for `clang -ast-dump=json`.
- `tools/skelgen/skelgen.py` emits `port/src/<file>.blood` skeletons from
  `docs/ast` (types, enums, constants, function stubs carrying
  `// port of: src/...::Function` and `fail std.Malformed` todo bodies).
  `blood check` in `port/` verifies the generated package.
- `tools/port-map` generates `docs/PORT_MAP.md` in topological include order;
  `tools/progress` updates the summary in `PROGRESS.md`; `tools/check-all`
  runs workspace tests, all subsystem verifiers, `tools/fndiff`, and the
  generated skeleton check.
