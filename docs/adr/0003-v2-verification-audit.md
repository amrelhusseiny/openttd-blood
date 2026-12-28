# ADR 0003: V2 savegame parity audit

- Status: accepted
- Date: 2026-12-28
- Milestone: M3b

## Context
M3a/M3b rely on tools/game-run/verify_save.py: oracle and Blood each run 1 in-game day,
state dumps are compared, then both savegames are compared chunk by chunk (62 chunks). Two risks:
1. `parse_state` skips the `frame`, `irng` and `hash` lines (also in tools/bisect).
2. tools/save-rewrite preserves chunks; if the Blood writer passes some chunks through from the input save instead of serializing Blood state, unchanged-looking chunks would match without proving simulation.

## Required evidence
- For each chunk: does the oracle change it between day 0 and day 1 on each non-vehicle save? List them.
- For every changed chunk: show it is serialized from Blood runtime state (code path), not copied.
- Negative test: deliberately perturb one Blood field per changed chunk; verify_save.py must FAIL.
- Either compare `hash`/`irng` lines or justify the exclusion here.

## Decision
Accepted. Evidence in `docs/evidence/T1.md` and reproducible via
`python3 tools/v2-audit.py` (1-day runs, all 7 non-vehicle corpus saves).

- Changed chunks in 1 day: 15 on temperate/arctic/flat/steep/town_industry and
  13 on toyland/tropic; union 15 chunks:
  `ANIT`, `CITY`, `DATE`, `ECMY`, `GLOG`, `INDY`, `M3LO`, `MAP2`, `MAP5`,
  `MAP7`, `MAPE`, `MAPO`, `MAPT`, `PLYR`, `VEHS`. Every changed field path is
  covered by a runtime serialization path in
  `tools/game-run/main.blood::write_blood_save` + `saveload/writer_sl.blood`
  (patch from `EconomyTimer`/`CalendarTimer`/`CommandState`, full rebuilds from
  runtime state for `PLYR`, `VEHS`, `ANIT`, `GLOG`, and all ten map payloads).
  `tools/v2-audit.py` fails if an oracle changed field is not covered.
- Negative tests: `V2_AUDIT_PERTURB=<tag>` perturbs one Blood runtime field
  per changed chunk; `tools/game-run/verify_save.py` fails for 15/15 tags with
  `V2 CHUNK DIFF`.
- Skipped state lines are justified: `frame` is the oracle driver's UI/script
  frame counter, `irng` is `_interactive_random` advanced by video draw timing
  (not savegame state and not used by non-vehicle tick simulation), and `hash`
  is FNV-1a over the full dump including `frame`/`irng` and oracle-specific
  company formatting. Two identical oracle 1-day runs of `temperate` (same
  tick/date/map checksum) produced different `irng` and `hash` lines:
  `irng 3728660233 3728660233 hash a54e228fdd1fe2b4` vs
  `irng 3747748976 3747748976 hash c58ac433bbe89d8c` (see docs/evidence/T1.md).
  Blood's canonical state dump does not emit `frame`/`irng`/`hash`. V2 instead
  compares every simulation field line-by-line, the map checksum and all 62
  savegame chunk hashes directly, including game RNG in state and `DATE`; this
  is strictly stronger for simulation parity than comparing a timing-dependent
  opaque hash line. The exclusion is intentional and applies to both
  `tools/game-run/verify_save.py` and `tools/bisect`.
- The `save-rewrite` path itself is only a reader/writer preservation test; V2
  uses `write_blood_save` with runtime replacements above, so unchanged chunks
  in a passing V2 run are oracle-unchanged as well as Blood-preserved.

## Evidence (real command output)
`python3 tools/v2-audit.py`:
```
AUDIT changed chunk union: ANIT,CITY,DATE,ECMY,GLOG,INDY,M3LO,MAP2,MAP5,MAP7,MAPE,MAPO,MAPT,PLYR,VEHS
AUDIT changed chunks per save verified runtime-serialized saves=7 union=15
V2 AUDIT OK saves=7 changed_chunks=15 perturb_failures=15/15
```
`sh tools/check-all` stays green with the audit hook in place (normal runs have
no `V2_AUDIT_PERTURB`).

## Consequences
- `tools/v2-audit.py` is the repeatable T1 audit; rerun it whenever the save
  writer or corpus changes.
- `frame`/`irng`/`hash` remain intentionally excluded from `parse_state`;
  this exclusion is now documented and justified rather than implicit.
