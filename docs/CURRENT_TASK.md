# Current task

## Active milestone
- **M5** (TARGET v3 section 13): D1–D3 visual/landscape/vehicle pixel parity and E1–E4 UI/audio parity. Coverage progression follows docs/NEXT.md.

## Current divergence
- None for V2 corpus saves at 30d/365d; `python3 tools/bisect aircraft 365` reports `BISECT OK`. `docs/NEXT.md` next_file is `src/core/string_consumer.cpp` (SKELETON).

## C++ files/functions in scope
- M5 visuals/UI: `src/viewport.cpp`, `src/landscape.cpp`, `src/vehicle*` draw, `src/*_gui.cpp`, audio triggers. Next coverage file: `src/core/string_consumer.cpp`.

## Blood files touched recently
- `engine/utf8.blood` (`@inline(never)` to preserve instrumented entry points), `saveload/table_sl.blood` and `saveload/town_sl.blood` (UTF-8 decode via ported EncodeUtf8/DecodeUtf8), `tools/game-run/main.blood` (record replay mode), `tools/record-replay/verify.py`.

## DONE / IN PROGRESS
- DONE: M4 milestone (all 11 saves 30d/365d V2 PASS, recorded sessions PASS, AUDIT clean, ADR 0007); `src/core/utf8.cpp` promoted to STATE-VERIFIED via V2 coverage (2/2 ported functions executed; `tools/progress` -> STATE-VERIFIED 15/482, passing_runs=23).
- NEXT: advance `docs/NEXT.md` next_file (`src/core/string_consumer.cpp`) and begin D1 viewport renderer work.

## Exact next command
`python3 tools/bisect aircraft 365`
