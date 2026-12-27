# ADR 0003: V2 savegame parity audit

- Status: proposed (to be completed by the agent)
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
<fill in after evidence>
