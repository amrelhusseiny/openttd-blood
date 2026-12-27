# Current task

## Active milestone
- **M3d** (TARGET v3 section 13): T1 audit done; next T2 coverage, T3 bisect NEXT.md, T4 golden storage, T5 close C5 then C6.
- M3a/M3b/M3c DONE: all non-vehicle corpus saves 30-day V2 parity (`V2 SAVE OK ... chunks=62 state=ok`).

## Current divergence
- None on non-vehicle 30-day V2 savegame parity.

## C++ files/functions in scope
- T2: `tools/game-run` executed `// port of:` recording, `tools/progress` passing-V2-only STATE-VERIFIED rule, `docs/COVERAGE.md`, `docs/PORT_MAP.md`.
- Then T3 `tools/bisect` -> `docs/NEXT.md`; T4 `docs/adr/0004` golden storage; T5 C5 then C6.

## Blood files touched recently
- `tools/game-run/main.blood` (V2 audit perturbation hook), `tools/v2-audit.py`, `docs/adr/0003-v2-verification-audit.md`, `docs/evidence/T1.md`.

## DONE / IN PROGRESS
- DONE: T1 V2 audit (`V2 AUDIT OK saves=7 changed_chunks=16 perturb_failures=16/16`), ADR 0003 accepted; M3a/M3b/M3c V2 parity.
- IN PROGRESS: T2 coverage recording + progress STATE-VERIFIED promotion.

## Exact next command
`python3 tools/v2-audit.py` (audit regression); then implement T2 in `tools/game-run` and `tools/progress`.
