# Current task

## Active milestone
- **M4** (TARGET v3 section 13): DONE per docs/DEFINITION_OF_DONE.md — 30d/1y V2 parity on all 11 saves, two recorded sessions replay identically, AUDIT clean (ADR 0007). Next milestone after MILESTONE_LOCK update: M5 visuals/UI.

## Current divergence
- None for the 11 corpus saves at 30d or 365d; `python3 tools/bisect <save> 365` reports `BISECT OK` for all 11.

## C++ files/functions in scope
- M5 visuals/UI: `src/viewport.cpp`, `src/landscape.cpp` draw paths, `src/vehicle*` draw, `src/*_gui.cpp` windows/toolbars, sound triggers.

## Blood files touched recently
- Finance/state callbacks: `engine/command.blood`, `engine/engines.blood`, `engine/history.blood`, `engine/town.blood`, `engine/subsidy.blood`.
- Save readers/writers: `saveload/writer_sl.blood`, `saveload/company_sl.blood`, `saveload/industry_sl.blood`, `tools/game-run/main.blood` (replay mode).
- Verification: `tools/game-run/verify_save.py` (30d+365d all 11 saves), `tools/record-replay/verify.py`, `oracle/recordings/`.

## DONE / IN PROGRESS
- DONE: all 11 saves PASS V2 at 30 days and 365 days; recorded sessions PASS (`RECORD REPLAY OK session=session_flat commands=7 map=ok state=ok`, `session_rail commands=6 map=ok state=ok`); AUDIT clean; `sh tools/check-all` green; `python3 tools/progress` -> STATE-VERIFIED 14/482, passing_runs=23.
- NEXT: set MILESTONE_LOCK to M5 and begin D1 landscape viewport parity.

## Exact next command
`python3 tools/record-replay/verify.py`
