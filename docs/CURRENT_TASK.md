# Current task

## Active milestone
- **M3d** (TARGET v3 section 13): T1-T4 done, C5 CLOSED PASS (ADR 0005), C6 CLOSED PASS (ADR 0006); next set MILESTONE_LOCK=M4 in `[M3d] milestone done` commit, then continue TARGET.md M4 -> M6, stop at M7.
- M3a/M3b/M3c DONE: all non-vehicle corpus saves 30-day V2 parity (`V2 SAVE OK ... chunks=62 state=ok`).

## Current divergence
- None on non-vehicle 30-day V2 savegame parity (`python3 tools/bisect temperate 30` -> `BISECT OK save=temperate days=30 tick=3500`).

## C++ files/functions in scope
- M4: Vehicles/transport (train, roadveh, ship, aircraft, YAPF, orders, stations, cargo, linkgraph) using V2 loop on vehicle saves: 30 days then 1 year identical on all 11 saves; recorded sessions replay identically; unfreeze C9 and start C10; replace invented structures (OrderList, cargo lists, GoodsEntry, RoadStop).

## Blood files touched recently
- `docs/adr/0005-c5-scope-closure.md`, `docs/adr/0006-c6-scope-closure.md`, `docs/evidence/C5.md`, `docs/evidence/C6.md`, `PROGRESS.md`, `docs/PORT_GAPS.md`.

## DONE / IN PROGRESS
- DONE: T1 V2 audit, T2 coverage (`STATE-VERIFIED=8/482`), T3 bisect, T4 golden storage (`GOLDEN MANIFEST OK files=7856`, tracked tree 15.57 MB), T5 C5+C6 CLOSED PASS; M3a/M3b/M3c V2 parity.
- IN PROGRESS: T6 M3d milestone done -> MILESTONE_LOCK=M4, then M4.

## Exact next command
`sh tools/check-all && python3 tools/progress`
