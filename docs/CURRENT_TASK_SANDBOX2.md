# Current task (sandbox2 parallel scope)

## Scope
- Assigned by coordinator: M3a/M3b saveload+tools support only, 1-day V2 full-state
  diff (30-day runs NOT required).
- Own ONLY `saveload/` and `tools/savedump`, `tools/save-rewrite`, `tools/bisect`,
  `tools/check-all` support needed for M3a/M3b full-state dump/comparison.
- Do NOT touch `engine/` simulation logic, scenario goldens, or C9/C10/M5 work.
- Current `TARGET.md` / `docs/MILESTONE_LOCK`: M3b (all non-vehicle corpus saves
  1 day identical V2; `tools/game-run/verify_save.py` / `tools/bisect`).

## Readiness inspection (2026-12-28)
- Environment: sandbox2 had no `vendor/`, `oracle/build/`, `oracle/openttd/`, or
  ignored `oracle/golden/` cache. Reused main workspace copies via local
  git-ignored symlinks/hardlinks; no tracked changes outside scope.
- `python3 tools/savedump/verify.py`: PASS
  - `SAVEDUMP CHUNKS OK 744/744 (all 62 chunks x 12 saves)`
  - `savedump verified: 11/11`, `SAVEDUMP DEPOTS OK 11/11`,
    `SAVEDUMP ORDERS OK count=3`
- `python3 tools/save-rewrite/verify.py`: PASS
  - `OTTN MAP OK ...` for all 11 saves; `save-rewrite verified: 11/11`
- `python3 tools/bisect temperate 1`: PASS
  - `BISECT OK save=temperate days=1 tick=1354`
  - Restored pre-existing `docs/NEXT.md` after the readiness probe.
- `tools/check-all`: added missing `save-rewrite` verifier; M3a full-state
  dump/comparison hooks (`savedump`, `game-run`, `game-run-v2`) were already
  present. Targeted checks for this change are green (`savedump`, `save-rewrite`).
- M3b 1-day bisect sweep on all 11 corpus saves (temperate, arctic, tropic,
  toyland, steep, town_industry, flat, rail, road, ship, aircraft): all
  `BISECT OK ... days=1 tick=1354`; restored `docs/NEXT.md` after the probe.
- `python3 tools/game-run/verify_save.py`: PASS
  - `V2 SAVE OK save=temperate days=1 chunks=62 state=ok`
  - all script cases pass (script currently also runs legacy 30d/365d cases;
    all 23 cases `chunks=62 state=ok`; run under unmodified game-run scope).

## Hash-line exclusion fix (§13.2, tools/saveload only, no engine)
- Added `tools/state_dump.py`: validates each dump's raw `hash` line against
  FNV-1a of its own pre-hash bytes, parses simulation fields, and computes a
  canonical cross-engine simulation-state hash (excludes only documented
  driver-only `frame`/`irng`; normalizes oracle NUL company index vs Blood
  decimal index). The canonical `hash` is included in state diffs.
- `tools/game-run/main.blood`: emits trailing `hash <fnv1a64>` over Blood state
  body (buffered `OTTD-STATE` body + `engine.content_fnv1a64`).
- `tools/game-run/verify_save.py`: uses `tools/state_dump.parse_state` with raw
  hash validation; fails `V2 STATE HASH FAIL` on invalid/missing hash line;
  includes canonical `hash` in state diff. `tools/game-run/verify.py`,
  `tools/record-replay/verify.py`, `tools/bisect` use same parser and hash-last
  diff ordering. `tools/v2-audit.py` validates oracle raw hash line.
- Evidence: oracle 1-day raw hash `3d8ee8ac7095f256` validates; Blood emits
  `hash 9a58144de009bea5` and both canonical hashes are `9a58144de009bea5`;
  corrupt hash line and mutated rng rejected by validator; `python3 tools/bisect
  temperate 1` -> `BISECT OK save=temperate days=1 tick=1354`; `python3
  tools/game-run/verify.py` -> `GAME-RUN OK ...`; record-replay OK; verify_save
  all cases `/tmp/verify_save_hashfix.log` `V2 SAVE OK ... chunks=62 state=ok`.
- Coordinator note: exact diff is the 7 tool files above plus new
  `tools/state_dump.py`; no changes to `saveload/`, `engine/`, or
  `tools/game-run/verify_save.py` case list (still includes legacy 30d/365d
  cases besides 1-day temperate).

## M4 sync and vehicle 1-day V2 tools scope (2026-12-28)
- Merged `main` (`2fbe672` M4 lock) into `wip/sandbox2-savedump` at `d1e6443`;
  kept tools/saveload scope and hash-line canonical validation.
- `tools/game-run/verify_save.py`: extended 1-day V2 cases to all 11 corpus
  saves, adding vehicle saves rail/road/ship/aircraft. Isolated run evidence:
  `V2_BIN_DIR=/tmp/opencode/sb2_bin V2_TMP_DIR=/tmp/opencode/sb2_tmp
  V2_COVERAGE_DIR=/tmp/opencode/sb2_cov
  V2_RESULTS_PATH=/tmp/opencode/sb2_v2.jsonl python3 tools/game-run/verify_save.py`
  -> all 11 `V2 SAVE OK save=... days=1 chunks=62 state=ok` (including
  rail/road/ship/aircraft).
- `tools/bisect`: isolated per-run temp dir/game-run binary under
  `tempfile.mkdtemp("openttd-bisect-")` and cleanup via atexit; avoids
  cross-sandbox `/tmp/game_run` races (a concurrent default-path run briefly
  produced `V2 STATE HASH FAIL save=road ... missing hash line`; isolated rerun
  passed all saves).
- 1-day bisect vehicle status: `BISECT OK save=rail days=1 tick=1354`,
  `BISECT OK save=road days=1 tick=1354`,
  `BISECT OK save=ship days=1 tick=1354`,
  `BISECT OK save=aircraft days=1 tick=1354`. `docs/NEXT.md` current for
  aircraft 1-day none.

## M4 1-day/30-day/1-year V2 tooling (2026-12-28)
- `tools/game-run/verify_save.py`: default case set now covers all 11 corpus
  saves at 1 day, 30 days and 1 year (33 V2 runs); optional `[save [days]]`
  arguments filter a single case (e.g. `verify_save.py rail 365`) or one save
  across all three lengths. Isolated full run:
  `V2_BIN_DIR=/tmp/opencode/sb2_full_bin V2_TMP_DIR=/tmp/opencode/sb2_full_tmp
  V2_COVERAGE_DIR=/tmp/opencode/sb2_full_cov
  V2_RESULTS_PATH=/tmp/opencode/sb2_full_v2.jsonl python3 tools/game-run/verify_save.py`
  -> 33/33 `V2 SAVE OK save=... days=<1|30|365> chunks=62 state=ok`
  (including rail/road/ship/aircraft at all three lengths).
- `tools/record-replay/verify.py`: rewrites per-session oracle script output
  paths into a private `tempfile.mkdtemp("openttd-replay-")` directory, builds
  its own `game_run`, and cleans up on exit (parallel-safe):
  `RECORD REPLAY OK session=session_flat commands=7 map=ok state=ok`;
  `RECORD REPLAY OK session=session_rail commands=6 map=ok state=ok`.
- `tools/bisect`: M4 suspect/state mapping now covers vehicle/station/company
  state lines (`station ... field` diffs) and VEHS/STNN/ENGN/SUBS/IBLD chunks
  (VEHS `effect*` fields still map to `src/effectvehicle.cpp::EffectVehicle::Tick`,
  other vehicle fields to `src/vehicle.cpp::CallVehicleTicks`). Smoke:
  `V2_AUDIT_PERTURB=VEHS python3 tools/bisect rail 1` ->
  `first_divergence: tick 1354 chunk VEHS object 0 field effect[0].sprite_cache.sprite_seq.seq[0].sprite ...`,
  suspect `src/effectvehicle.cpp::EffectVehicle::Tick`; `docs/NEXT.md` restored.

## Exact next command
`python3 tools/record-replay/verify.py` (after parallel-safe isolation) or
`sh tools/check-all` with isolated V2_* dirs
