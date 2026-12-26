# Subsystem: GRF container/sprite decoder (`src/spritecache.cpp`, `src/spriteloader/*`, `src/gfxinit.cpp`)

Verified present in OpenTTD 16.0 (`vendor/openttd`, commit
`c86acf0b05839aa7b973bef5f8591a60caa8a13a`):

| C++ item | File | Notes |
|---|---|---|
| `SpriteFile::SpriteFile`, `GetGRFContainerVersion` | `src/spriteloader/sprite_file.cpp` | v2 signature `47 52 46 82 0D 0A 1A 0A`; v1 has no header |
| `_grf_cont_v2_sig` | `src/spriteloader/sprite_file.cpp` | 8-byte container v2 signature |
| `ReadGRFSpriteOffsets` | `src/spritecache.cpp` | parses v2 sprite section offset table (data section pointer, id,length,components,zoom) |
| `LoadNextSprite` | `src/spritecache.cpp` | reads sprite section records; handles `0xFF` recolour, `0xFD` references, old inline sprites |
| `SkipSpriteData` | `src/spritecache.cpp` | skips compressed (`type & 2`) or uncompressed inline sprite bytes |
| `ReadRecolourSprite` | `src/spritecache.cpp` | recolour sprites are always allocated 257 bytes; palette remap via `_palmap_w2d` |
| `ReadSprite` | `src/spritecache.cpp` | decodes loader sprite, resizes zoom levels, calls `encoder->Encode` |
| `GetRawSprite`, `GetSprite`, `GetNonSprite` | `src/spritecache.cpp`, `spritecache.h` | lazy sprite cache entry point |
| `GetSpriteType`, `SpriteExists`, `GetMaxSpriteID` | `src/spritecache.cpp` | sprite cache metadata |
| `IsMapgenSpriteID` | `src/spritecache_internal.h` | mapgen range `SPR_MAPGEN_BEGIN..SPR_MAPGEN_END` |
| `DecodeSingleSprite` | `src/spriteloader/grf.cpp` | GRF LZ77-style decompression + row chunk decoding (`type & 0x08`) |
| `LoadSpriteV1` | `src/spriteloader/grf.cpp` | 8bpp old GRF sprite record: word size, byte type, height, width, x/y offsets |
| `LoadSpriteV2` | `src/spriteloader/grf.cpp` | v2 sprite with zoom/colour components; `zoom_lvl_map[6]` |
| `SpriteLoaderGrf::LoadSprite` | `src/spriteloader/grf.cpp` | dispatches v1/v2 |
| `Blitter_8bppSimple::Encode` | `src/blitter/8bpp_simple.cpp` | encodes only `m` (palette index) channel into `Sprite` + `height*width` bytes |
| `LoadGrfFile`, `LoadGrfFileIndexed` | `src/gfxinit.cpp` | base-set old GRF sequential/indexed loaders |
| `LoadSpriteTables` | `src/gfxinit.cpp` | load order: base (0), logos (4793), climate indexed, extra NewGRFs at `SPR_NEWGRFS_BASE` |
| `_landscape_spriteindexes_arctic/tropic/toyland` | `src/table/landscape_sprite.h` | climate replacement ranges (only when landscape != temperate) |
| `_palmap_w2d`, `_palmap_d2w` | `src/table/palette_convert.h` | Windows<->DOS palette index mapping for recolour sprites |
| `SPR_OPENTTD_BASE`, `SPR_NEWGRFS_BASE`, `SPR_MAPGEN_BEGIN/END`, `MAX_SPRITES` | `src/table/sprites.h` | sprite ID constants |
| `Sprite` layout (`height,width,x_offs,y_offs,data[]`) | `src/spritecache_type.h` | 8bpp-simple payload is palette indices, width*height bytes |

## Implementation sequence (B1)

1. Oracle `sprite-dump` script command dumps every existing 8bpp-simple
   sprite as a deterministic binary `OTTD-SPRITES 1` file
   (`oracle/golden/sprites_temperate.bin`), with `id`, `type`, dimensions,
   offsets and exact encoded `Sprite` bytes.
2. Blood `grf` package ports container v2 header/sprite offsets, old
   GRF v1/v2 sprite record parsing, `SkipSpriteData`/`DecodeSingleSprite`
   decompression, `Blitter_8bppSimple::Encode` equivalent and the
   `LoadGrfFile`/`LoadGrfFileIndexed` base load order.
3. Compare Blood-decoded base/logos/climate sprite records against the oracle
   dump byte-for-byte (hash per sprite + full binary comparison).
4. Remaining B1 work: NewGRF action processing for `openttd.grf` /
   `ogfxe_extra.grf` (Action 5/A/0 etc.), palette + palette animation +
   recolour tables, mapgen sprite special path, and all zoom levels.

## B1 progress status

- Implemented in `grf/grf.blood`, `grf/landscape.blood`,
  `grf/verify_grf.blood`.
- Verified against oracle digests:
  - base `ogfx1_base.grf` + logos `ogfxi_logos.grf`: 4896 sprites, 0 MD5
    differences (`oracle/golden/sprites_base_temperate.bin`);
  - indexed climate files for arctic/tropic/toyland: 343 + 558 + 1195
    sprites mapped by `_landscape_spriteindexes_*`, 0 MD5 differences
    against `sprites_base_{arctic,tropic,toyland}.bin`.
  - Total: `sprites checked=6992 diffs=0`.
- Covered GRF record types: `0xFD` sprite references, `0xFF` recolour,
  compressed streams, flat and row-chunked sprite payloads (`0x08`),
  palette components, zoom levels 0..5, multi-zoom grouped entries,
  Font and MapGen special paths.
- Not yet covered: NewGRF action records in `media/baseset/openttd.grf`
  and `ogfxe_extra.grf` (actions 0/1/2/3/5/6/7/8/9/10/11/12/13/16/18/20),
  which populate sprite IDs 4896+ (~3376 cache entries), and palette /
  palette animation / Windows-DOS remap verification.
