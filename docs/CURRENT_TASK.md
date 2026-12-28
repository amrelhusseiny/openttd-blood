# Current task

## Active milestone
- **M3d** (TARGET v3.1 §13): close C5, then C6 as real PASS under `docs/DEFINITION_OF_DONE.md`;
  then set `docs/MILESTONE_LOCK` to M4.

## Current divergence
- None for the 1-day V2 corpus: all 7 non-vehicle saves pass
  `V2 SAVE OK save=<save> days=1 chunks=62 state=ok`; `tools/bisect <save> 1` -> `BISECT OK tick=1354`.

## C++ files/functions in scope
- M3d closure audit only: C5 (`src/town_cmd.cpp`, `src/town_growth.cpp`, `src/road_cmd.cpp`,
  `saveload/town_sl.cpp`) and C6 (`src/industry_cmd.cpp`, `src/industry_tile.cpp`,
  `saveload/industry_sl.cpp`); no new divergence fix required.

## Blood files
- Docs/evidence closure: `docs/adr/0005-c5-scope-closure.md`,
  `docs/adr/0006-c6-scope-closure.md`, `docs/evidence/C5.md`, `docs/evidence/C6.md`,
  `docs/PORT_GAPS.md`, `PROGRESS.md`.

## DONE / IN PROGRESS
- DONE: M3a `temperate` 1 day identical; M3b all 7 non-vehicle corpus saves 1 day identical (7/7 runs).
- DONE §13.2: 1-day V2 audit `V2 AUDIT OK saves=7 changed_chunks=15 perturb_failures=15/15`;
  ADR 0003 updated with runtime writer proof and timing-dependent `hash`/`irng` probe evidence.
- DONE §13.3: coverage via `tools/progress` -> `STATE-VERIFIED=10 (2.1%)`, passing_runs=7, executed=163.
- DONE §13.4: `python3 tools/bisect tropic 1` -> `BISECT OK`, `docs/NEXT.md` current (`first_divergence: none`).
- DONE §13.5: `python3 oracle/scripts/golden_manifest.py` -> `GOLDEN MANIFEST OK files=7856`;
  `tools/golden-guard` -> `GOLDEN GUARD OK`; only `oracle/golden/MANIFEST.sha256` tracked.
- IN PROGRESS §13.6: close C5 then C6 as M3d.

## Exact next command
`sh tools/check-all`

## Last check output
```
V2 SAVE OK save=temperate days=1 chunks=62 state=ok
V2 SAVE OK save=tropic days=1 chunks=62 state=ok
PORT_MAP files=482 STATE-VERIFIED=10 (2.1%) FUNCTION-VERIFIED=6 PORTED=58 SKELETON=408 STATE-VERIFIED=10
COVERAGE passing_runs=7 failed_runs=0 functions=904 executed=163
GOLDEN MANIFEST OK files=7856
```
