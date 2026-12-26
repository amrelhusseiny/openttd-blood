# Subsystem: savegame reader (`src/saveload/*`)

Verified present in OpenTTD 16.0 (`vendor/openttd`, commit `c86acf0`):

| C++ item | File | Port |
|---|---|---|
| `SlReadSimpleGamma` | `src/saveload/saveload.cpp` | `saveload::read_simple_gamma` |
| `SlLoadChunk` chunk header dispatch (`Riff`, `Array`, `SparseArray`, `Table`, `SparseTable`) | `saveload.cpp` | chunk walker in `saveload::read_save_map` |
| `SlReadUint16/32` big-endian | `saveload.cpp` | `read_be16` / `read_be32` |
| OTTX LZMA/XZ savegame container | `saveload.cpp` | `decompress_savegame` via Blood `xz` package |
| `MAPSChunkHandler` (`dim_x`, `dim_y`) | `src/saveload/map_sl.cpp` | MAPS table parse in `read_save_map` |
| `MAPT` (`Tile::type`) | `map_sl.cpp` | `SaveMap.tiles[i].tile_type` |
| `MAPH` (`Tile::height`) | `map_sl.cpp` | `.height` |
| `MAPO` (`Tile::m1`) | `map_sl.cpp` | `.m1` |
| `MAP2` (`Tile::m2`, U16) | `map_sl.cpp` | `.m2` |
| `M3LO` (`Tile::m3`), `M3HI` (`Tile::m4`) | `map_sl.cpp` | `.m3`, `.m4` |
| `MAP5` (`Tile::m5`), `MAPE` (`Tile::m6`), `MAP7` (`Tile::m7`), `MAP8` (`Tile::m8`, U16) | `map_sl.cpp` | `.m5`..`.m8` |

## Current coverage (B2)

- Parses the complete OTTX/XZ container and walks every chunk of the 11
  corpus saves (62 chunks in `temperate.sav`) to extract the 11 map chunks.
- Reproduces the oracle `OTTD-MAP 1` dump exactly: 11/11 saves, 0 differing
  fields (`verify_maps` -> `MAP OK <name>` for every save).
- `CITY` is decoded by `saveload/town_sl.blood` (table header + scalar town
  fields; nested cargo/profile fields skipped); `docs/port-notes/towns.md`
  tracks the C5 town loader and confirms all 11 corpus saves match oracle town
  state (`C5 LOAD OK saves=11 towns=64`).
- Other non-map chunks (`DATE`, `INDY`, `STNN`, `PLYR`, ...) are still
  skipped by the chunk walker; decode increments follow C5-C12.
- `saveload/engine_sl.blood` decodes the `ENGN` scalar table (engine runtime
  reliability/age/availability fields) and `saveload/vehicle_sl.blood` decodes
  the `VEHS` table header tree plus common/effect scalar fields (nested
  arrays, strings, order/cargo-packet references are skipped). See
  `docs/port-notes/trains.md`; train-only saves and remaining vehicle nested
  data are still gaps.
- Oracle `load-raw PATH` loads a save without advancing a tick so its map
  dump is the saved map; verified 11/11 identical to `oracle/saves/*.map`.
