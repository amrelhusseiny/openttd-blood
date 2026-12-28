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

## Exact next command
`python3 tools/v2-audit.py`
