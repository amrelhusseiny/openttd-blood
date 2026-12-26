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
- NewGRF loader ported in `grf/newgrf.blood`: staged
  `LabelScan -> Init -> Reserve -> Activation` processing (matching
  `LoadNewGRF` / `LoadNewGRFFileFromFile`), `InitOnly` handling for fallback
  `openttd.grf`, System flag from Action 8, Actions 0x01, 0x05, 0x07, 0x09,
  0x0A, 0x0D, 0x10, 0x12, SkipAct handlers, `ActivateOldShore` flag
  tracking, and base/climate shore sprite duplication in the verifier.
  Full cache verified for all four climates against
  `oracle/golden/sprites_full_*.bin`: `extras checked=13702 diffs=0`.
- Remaining gaps: generic GRM/cross-GRF parameter reads, Action 14
  parameter-default expansion, full TTDPatch flag table and GRF-ID/cargo/
  rail/road condition types, and Windows-DOS recolour remap. None of these
  branches are exercised by the base `openttd.grf` / `ogfxe_extra.grf`
  corpus; see `docs/PORT_GAPS.md`.

## Palette / animation (B1)

- `grf/palette.blood`: ports `src/table/palettes.h::_palette`,
  `_extra_palette_values`, and `src/palette.cpp::DoPaletteAnimations`.
- `content/base/palette.txt` generated by Blood `tools/content-extract`
  from `src/table/palettes.h` (256 + 56 colours).
- Verified against oracle `palette-dump` MD5 digests for the base palette and
  every frame 1..8192 of the full animation cycle, for both temperate and
  toyland water variants: 16,386 checks, 0 diffs.
- Recolour payloads (all 256 2CC map sprites) are verified through the full
  cache digest; remaining: `_palmap_w2d`/`_palmap_d2w` Windows remap path.

## Full sprite cache oracle digests (extras)

- `oracle/golden/sprites_full_{temperate,arctic,tropic,toyland}.bin` are
  clean full-cache digests produced by `GfxLoadSprites()` + `sprite-dump-full`
  (no UI font requests): 8272 sprite cache entries, IDs 0..8346; types:
  7943 Normal, 292 Recolour, 37 MapGen (all four climates identical in
  counts; 3376 entries have ID >= 4896).
- Determinism: repeated temperate run byte-identical (`cmp` passed).
- Verified base+logos+climate subset already matches 6992 entries; remaining
  3376 extra entries come from NewGRF actions in `media/baseset/openttd.grf`
  and `ogfxe_extra.grf`:
  - `openttd.grf`: action counts 0x00:257, 0x05:33, 0x12:29, 0x07:23,
    0x0C:22, 0x0B:3, 0x14:1, 0x08:1, 2611 sprite references.
  - `ogfxe_extra.grf`: 0x00:312, 0x12:122, 0x05:97, 0x02:59, 0x0A:46,
    0x0D:34, 0x09:22, 0x10:11, 0x01:6, 0x03:6, 0x07:5, 0x06:4, 0x0B:2,
    0x14:1, 0x08:1, 3850 sprite references.
  - Only actions 0x0A (SpriteReplace), 0x01 (NewSpriteSet), 0x05
    (GraphicsNew), 0x12 (LoadFontGlyph) call `LoadNextSprite`; Action 0x05
    targets need `SPR_*_BASE` tables (signals 5088, canals 5328, aqueduct
    5393, tracks-for-slopes 5401, slopes 5413, halftile 5487, autorail
    5577, elrail 5632, 2ccmap 5680, shore 5936, airportx 5954, preview
    5969, roadstop 5978, tramway 5986, oneway 6105, palette 6140, road
    waypoints 6141, overlay rocks 6145, bridge decks 6259, NEWGRFS_BASE
    6283). Action 0x07/0x09 conditions use climate/global vars, TTDPatch
    flags, GRF IDs and labels (Action 0x10); Action 0x0D ParamSet writes
    GRF params used by later conditions (e.g. 0x7d/0x7e/0x7f).
  - Completed: Blood NewGRF action loader reproduces all full-cache entries
    across the four climates with 0 differences against `sprites_full_*`.
