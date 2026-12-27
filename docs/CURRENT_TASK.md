# Current task

## Active milestone
- **M3d** (TARGET v3 section 13): T1 audit, T2 coverage, T3 bisect NEXT.md, T4 golden storage done; next T5 close C5 then C6 per DEFINITION_OF_DONE.md.
- M3a/M3b/M3c DONE: all non-vehicle corpus saves 30-day V2 parity (`V2 SAVE OK ... chunks=62 state=ok`).

## Current divergence
- None (`python3 tools/bisect temperate 30` -> `BISECT OK save=temperate days=30 tick=3500`, `docs/NEXT.md` has `first_divergence: none`).

## C++ files/functions in scope
- T5: close C5 (`src/town_cmd.cpp`, `src/town_map.h`, `src/house.h`) then C6 (`src/industry_cmd.cpp`, `src/industry_map.h`, `src/effectvehicle.cpp`) as real PASS per docs/DEFINITION_OF_DONE.md; work loop run V2 -> bisect -> port function in NEXT.md -> fndiff case -> check-all -> commit.
- T6 after M3d: set MILESTONE_LOCK=M4 in `[M3d] milestone done` commit, continue M4 -> M6, stop at M7.

## Blood files touched recently
- `oracle/scripts/golden_manifest.py`, `oracle/scripts/regenerate-goldens.sh`, `oracle/golden/MANIFEST.sha256`, `.gitignore`, `tools/check-all`.

## DONE / IN PROGRESS
- DONE: T1 V2 audit, T2 coverage (`STATE-VERIFIED=8/482`), T3 bisect, T4 golden storage (`GOLDEN MANIFEST OK files=7856`, tracked tree 5.84 MB); M3a/M3b/M3c V2 parity.
- IN PROGRESS: T5 C5 closure.

## Exact next command
`sh tools/check-all && python3 tools/progress`
