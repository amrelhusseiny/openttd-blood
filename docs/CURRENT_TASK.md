# Current task

## Active milestone
- **M3d** (TARGET v3 section 13): T1 audit, T2 coverage, T3 bisect NEXT.md done; next T4 golden storage (`docs/adr/0004`), T5 close C5 then C6.
- M3a/M3b/M3c DONE: all non-vehicle corpus saves 30-day V2 parity (`V2 SAVE OK ... chunks=62 state=ok`).

## Current divergence
- None (`python3 tools/bisect temperate 30` -> `BISECT OK save=temperate days=30 tick=3500`, `docs/NEXT.md` has `first_divergence: none`).

## C++ files/functions in scope
- T4: golden storage per docs/adr/0004 (hash manifest + regeneration or Git LFS; repo under 50 MB; check-all green).
- Then T5 C5 then C6.

## Blood files touched recently
- `tools/bisect` (state/chunk first divergence + docs/NEXT.md generator), `tools/v2-audit.py` (OTTN raw chunk support), `docs/NEXT.md` (generated).

## DONE / IN PROGRESS
- DONE: T1 V2 audit, T2 coverage (`STATE-VERIFIED=8/482`), T3 bisect (`BISECT OK save=temperate days=30 tick=3500`); M3a/M3b/M3c V2 parity.
- IN PROGRESS: T4 golden storage.

## Exact next command
`python3 tools/bisect temperate 30`
