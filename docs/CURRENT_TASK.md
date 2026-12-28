# Current task

## Active milestone
- **M5** (TARGET v3 section 13): D1–D3 visual/landscape/vehicle pixel parity and E1–E4 UI/audio parity. Coverage progression follows docs/NEXT.md.

## Current divergence
- None for V2 corpus saves at 30d/365d; `python3 tools/bisect aircraft 365` reports `BISECT OK`. `docs/NEXT.md` next_file is `src/core/string_consumer.cpp`, now FUNCTION-VERIFIED (fndiff 10k cases).

## C++ files/functions in scope
- M5 visuals/UI: `src/viewport.cpp`, `src/landscape.cpp`, `src/vehicle*` draw, `src/*_gui.cpp`, audio triggers. Next D1 targets: general house types/industries/roads/rail/vehicles, coasts/canals/rivers, foundations, and all zoom levels.

## Blood files touched recently
- `engine/string_consumer.blood` (18 string consumer functions), `tools/fndiff/string_consumer.cpp` + `tools/fndiff/run.py` case, `engine/utf8.blood`, `saveload/table_sl.blood`, `saveload/town_sl.blood`, `tools/game-run/main.blood` (record replay), `tools/record-replay/verify.py`.

## DONE / IN PROGRESS
- DONE: M4 milestone (all 11 saves 30d/365d V2 PASS, recorded sessions PASS, AUDIT clean, ADR 0007); `src/core/utf8.cpp` promoted to STATE-VERIFIED via V2 coverage (15/482); `src/core/string_consumer.cpp` ported and V1-verified (`FNDIFF OK case=string_consumer lines=10000`); D1 flat/sloped clear grass+rocks, flat normal roads, sea water, trees, stadium houses, and legacy houses 3/6 with palette remap pixel parity (`D1 CLEAR VIEW OK`, `D1 SLOPE VIEW OK`, `D1 WATER VIEW OK`, `D1 TREE VIEW OK`, `D1 TREE4 VIEW OK`, `D1 FOREST VIEW OK`, `D1 HOUSE VIEW OK`, `D1 HOUSE2 VIEW OK`, `D1 GENHOUSE VIEW OK`, `D1 ROAD VIEW OK`, `D1 ROAD2 VIEW OK`).
- DONE (cont.): D1 clear fields+fences (flat/sloped, `DrawClearLandFence` combine and exact `ViewportSortParentSprites` ordering) pixel parity (`D1 FIELD VIEW OK`, `D1 FENCE1..4 VIEW OK`, `D1 FIELDSLOPE VIEW OK`).
- NEXT: extend D1 to snow/desert clear variants (extra GRF sprites), coasts/canals/rivers, foundations, industries, roads/rail/vehicles, remaining houses, and D3 zoom levels.

## Exact next command
`python3 tools/bisect aircraft 365`
