# Current task

## Active milestone
- **M3d** (TARGET v3 section 13): T1 audit and T2 coverage done; next T3 `tools/bisect` writes `docs/NEXT.md`, T4 golden storage, T5 close C5 then C6.
- M3a/M3b/M3c DONE: all non-vehicle corpus saves 30-day V2 parity (`V2 SAVE OK ... chunks=62 state=ok`).

## Current divergence
- None on non-vehicle 30-day V2 savegame parity.

## C++ files/functions in scope
- T3: `tools/bisect` must write `docs/NEXT.md` in the format shown in that file (first divergence or `first_divergence: none` plus next unverified PORT_MAP file).
- Then T4 `docs/adr/0004` golden storage; T5 C5 then C6.

## Blood files touched recently
- `tools/coverage_build.py` (LLVM IR coverage instrumentation), `tools/game-run/verify_save.py` (coverage output + passing-run manifest), `tools/progress` (passing-V2-only STATE-VERIFIED promotion + COVERAGE.md), `tools/port-map` (preserve STATE-VERIFIED).

## DONE / IN PROGRESS
- DONE: T1 V2 audit (`V2 AUDIT OK saves=7 changed_chunks=16 perturb_failures=16/16`), T2 coverage (`PORT_MAP files=482 STATE-VERIFIED=8 (1.7%)`, `COVERAGE passing_runs=8 failed_runs=0 functions=854 executed=162`); M3a/M3b/M3c V2 parity.
- IN PROGRESS: T3 `tools/bisect` -> `docs/NEXT.md`.

## Exact next command
`python3 tools/bisect /workspace/openttd-blood temperate 73`
