# ADR 0003: V2 savegame parity audit

- Status: accepted
- Date: 2026-12-27
- Milestone: M3

## Context
M3a–M3c rely on tools/game-run/verify_save.py: oracle and Blood each run N days, state dumps are compared, then both savegames are compared chunk by chunk (62 chunks). Two risks:
1. `parse_state` skips the `frame`, `irng` and `hash` lines (also in tools/bisect).
2. tools/save-rewrite preserves chunks; if the Blood writer passes some chunks through from the input save instead of serializing Blood state, unchanged-looking chunks would match without proving simulation.

## Required evidence
- For each chunk: does the oracle change it between day 0 and day 30 on each save? List them.
- For every changed chunk: show it is serialized from Blood runtime state (code path), not copied.
- Negative test: deliberately perturb one Blood field per changed chunk; verify_save.py must FAIL.
- Either compare `hash`/`irng` lines or justify the exclusion here.

## Decision
Accepted. Evidence in `docs/evidence/T1.md` and reproducible via
`python3 tools/v2-audit.py`.

- Changed chunks in 30 days are the same 15 per save (16 including `M3HI` on
  flat and town_industry): `GLOG`, `MAPT`, `MAPO`, `MAP2`, `M3LO`, `M3HI`,
  `MAP5`, `MAPE`, `MAP7`, `DATE`, `VEHS`, `INDY`, `ECMY`, `CITY`, `PLYR`,
  `ANIT`. Every changed field path is covered by a runtime serialization path
  in `tools/game-run/main.blood::write_blood_save` +
  `saveload/writer_sl.blood` (patch from `EconomyTimer`/`CalendarTimer`/
  `CommandState`, full rebuilds from runtime state for `PLYR`, `VEHS`, `ANIT`,
  `GLOG`, and all ten map payloads). `tools/v2-audit.py` fails if an oracle
  changed field is not covered.
- Negative tests: `V2_AUDIT_PERTURB=<tag>` perturbs one Blood runtime field
  per changed chunk; `tools/game-run/verify_save.py` fails for 16/16 tags with
  `V2 CHUNK DIFF`.
- Skipped state lines are justified: `frame` is the oracle driver's UI/script
  frame counter, `irng` is `_interactive_random` advanced by video draw timing
  (not savegame state and not used by non-vehicle tick simulation), and `hash`
  covers those non-simulation lines plus oracle-specific company formatting;
  V2 compares all simulation fields, the map checksum and all 62 chunk hashes
  directly, including the game RNG in state and `DATE`.
- The `save-rewrite` path itself is only a reader/writer preservation test; V2
  uses `write_blood_save` with runtime replacements above, so unchanged chunks
  in a passing V2 run are oracle-unchanged as well as Blood-preserved.

## Evidence (real command output)
`python3 tools/v2-audit.py`:
```
AUDIT changed chunk union: ANIT,CITY,DATE,ECMY,GLOG,INDY,M3HI,M3LO,MAP2,MAP5,MAP7,MAPE,MAPO,MAPT,PLYR,VEHS
AUDIT changed chunks per save verified runtime-serialized saves=7 union=16
V2 AUDIT OK saves=7 changed_chunks=16 perturb_failures=16/16
```
`sh tools/check-all` stays green with the audit hook in place (normal runs have
no `V2_AUDIT_PERTURB`).

## Consequences
- `tools/v2-audit.py` is the repeatable T1 audit; rerun it whenever the save
  writer or corpus changes.
- `frame`/`irng`/`hash` remain intentionally excluded from `parse_state`;
  this exclusion is now documented and justified rather than implicit.
