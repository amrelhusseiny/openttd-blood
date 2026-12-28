# Current task

## Active milestone
- **M5** (TARGET v3 section 13): D1–D3 visual/landscape/vehicle pixel parity and E1–E4 UI/audio parity. Coverage progression follows docs/NEXT.md.

## Current divergence
- None for V2 corpus saves at 30d/365d; `python3 tools/bisect aircraft 365` reports `BISECT OK`. `docs/NEXT.md` next_file is `src/core/string_consumer.cpp`, now FUNCTION-VERIFIED (fndiff 10k cases).

## C++ files/functions in scope
- M5 visuals/UI: `src/viewport.cpp`, `src/landscape.cpp`, `src/vehicle*` draw, `src/*_gui.cpp`, audio triggers. Next D1/D3 targets: non-flat save HouseIDs, road details/roadworks/oneway, coasts/canals/rivers, industries, rail/vehicles, foundations, snow/desert; D3 zoom mappings covered for supported scene slices 0-5 (91 views).

## Blood files touched recently
- `engine/string_consumer.blood` (18 string consumer functions), `tools/fndiff/string_consumer.cpp` + `tools/fndiff/run.py` case, `engine/utf8.blood`, `saveload/table_sl.blood`, `saveload/town_sl.blood`, `tools/game-run/main.blood` (record replay), `tools/record-replay/verify.py`.

## DONE / IN PROGRESS
- DONE: M4 milestone (all 11 saves 30d/365d V2 PASS, recorded sessions PASS, AUDIT clean, ADR 0007); `src/core/utf8.cpp` promoted to STATE-VERIFIED via V2 coverage (15/482); `src/core/string_consumer.cpp` ported and V1-verified (`FNDIFF OK case=string_consumer lines=10000`); D1 flat/sloped clear grass+rocks, flat normal roads, sea water, trees, stadium houses, and legacy houses 3/6 with palette remap pixel parity (`D1 CLEAR VIEW OK`, `D1 SLOPE VIEW OK`, `D1 WATER VIEW OK`, `D1 TREE VIEW OK`, `D1 TREE4 VIEW OK`, `D1 FOREST VIEW OK`, `D1 HOUSE VIEW OK`, `D1 HOUSE2 VIEW OK`, `D1 GENHOUSE VIEW OK`, `D1 ROAD VIEW OK`, `D1 ROAD2 VIEW OK`).
- DONE (cont.): D1 clear fields+fences (flat/sloped, `DrawClearLandFence` combine and exact `ViewportSortParentSprites` ordering) pixel parity (`D1 FIELD VIEW OK`, `D1 FENCE1..4 VIEW OK`, `D1 FIELDSLOPE VIEW OK`).
- DONE (cont.): D3 zoom levels 0-5 for supported D1 scene slices (`D1 CLEAR5 VIEW OK`, `D1 FENCE5 VIEW OK`, 86/86 oracle-vs-Blood views OK) with `src_step`/mask zoom mapping, sortable root-bounds culling, relative child fence offsets, and rocky tile set hash selection; evidence `docs/evidence/D3.md`.
- DONE (cont.): D1 all `flat.sav` legacy HouseIDs table-driven (`_town_draw_tile_data` via generated `town_land.blood`), exact tree combine and `ViewportSortParentSprites` sorter fixes; 91/91 zoom0-5 views OK (`D1 HOUSE5 VIEW OK`, `D1 TOWN5 VIEW OK`, `D1 ROAD5 VIEW OK`); ADR 0008, evidence `docs/evidence/D1.md`/`D3.md`.
- NEXT: extend D1/D3 to non-flat save house IDs, road details/roadworks/oneway, snow/desert clear variants, coasts/canals/rivers, foundations, industries, rail/vehicles; then D2 and E1-E4.

## Exact next command
`python3 tools/d1-verify/verify.py`
