# ADR 0005: C5 (towns) closed with deferred items owned by later checkpoints

- Status: accepted
- Date: 2026-12-28
- Milestone: M3d

## Context
C5 town loading, state, commands, growth, house placement/clearing and 1-day
V2 runtime parity on all 7 non-vehicle corpus saves are verified by
tools/check-all and the passing V2 runs. Remaining C5 work depends on later
subsystems (stations/cargo, rail/road/water/tunnelbridge transport, NewGRF, UI,
finance) or on non-corpus settings.

## Decision
Close C5 as PASS under docs/DEFINITION_OF_DONE.md. Deferred items and owners:

- Town growth bridges/tunnels for rail/water/aqueducts, bridge replacement/
  removal, other road types/tram/older roads, crossings/depots/station road
  branches, non-default layouts: owned by C7 (rail/road/tunnelbridge) and C11
  (stations).
- Active station counting, received cargo histories, nested CITY cargo arrays,
  station/radius/kd-tree caches, town-rating station interactions: owned by C11.
- NewGRF house callbacks/HIDS/overrides/autoslope, class-mapping counts and
  NewGRF house construction timing: owned by C11 (NewGRF/content integration).
- Other town actions, cheat/permissive settings and town-authority finance
  side effects: owned by C12.
- Town text/window/UI display hooks: owned by M5.

## Evidence (real command output)
From `sh tools/check-all`:
```
C5 HOUSE OK record=4 map_tiles=16384 towns=8 rng=109102511,3162215359 money=98033
C5 TOWNCMD OK record=9 map_tiles=16384 towns=8 rng=532884953,1895541926
C5 TOWNRATING OK record=6 map_tiles=16384 towns=8 rating0=300
C5 TOWNTICK OK ticks=1 map_tiles=16384 towns=8 ctr1=1 rng=109102511,3162215359
C5 ROAD OK record=5 map_tiles=16384 rng=109102511,3162215359 money=99701
C5 TOWNGROW OK ticks=1 map_tiles=16384 towns=8 rng=321376746,3753424838
C5 TOWNGROW_HOUSE OK ticks=10000 map_tiles=16384 towns=8 rng=2360196983,2310446376
C5 LOAD OK saves=11 towns=64
```
V2 passing runs: all 7 non-vehicle corpus saves at 1 day
(`V2 SAVE OK save=<save> days=1 chunks=62 state=ok` for temperate, arctic,
flat, steep, town_industry, toyland, tropic; 7/7 runs), and
`docs/COVERAGE.md` lists the unexecuted C5 functions keeping files at PORTED
(these are the documented gaps owned by later checkpoints in
`docs/PORT_GAPS.md`).

## Consequences
- C5 is PASS; deferred work is tracked in docs/PORT_GAPS.md with the owning
  checkpoints above.
- Later checkpoints cannot pass while their deferred C5 items remain open.
