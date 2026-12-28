# ADR 0006: C6 (industries) closed with deferred items owned by later checkpoints

- Status: accepted
- Date: 2026-12-28
- Milestone: M3d

## Context
C6 industry loading, runtime state, production/closure, commands, construction,
map generation, cargo base path, effect/animated-tile runtime and 1-day V2
parity on all 7 non-vehicle corpus saves are verified by tools/check-all and
passing V2 runs. Remaining C6 work depends on stations/cargo (C11),
news/subsidies/other commands (C12), audio and UI (M5), NewGRF, or non-corpus
settings.

## Decision
Close C6 as PASS under docs/DEFINITION_OF_DONE.md. Deferred items and owners:

- Non-empty `stations_near`, station waiting/ratings/cargo packets, cargo
  delivery/acceptance, `MoveGoodsToStation` non-empty path and cargo-distributed
  animation triggers: owned by C11.
- Station/news/subsidy/cargo destructor side effects, `PopulateStationsNearby`,
  station population on build, news and builder news/window invalidations:
  owned by C11 (stations) and C12 (news/subsidies/finance).
- General language-pack string lookup / full `FormatString` control codes and
  NewGRF/game-script strings: owned by C12 (news/string integration).
- Construction-stage/animation NewGRF callbacks, NewGRF industry translation/
  layouts and object clearing tracking: owned by C11 (NewGRF/content
  integration).
- Lumber-mill sound-state timers: owned by M5 (audio).
- Remaining industry actions/commands and UI hooks: owned by C12 and M5.
- Effect vehicles/smoke/bubble, live animated-tile list and
  `AnimateAnimatedTiles` were closed in M3b (`engine/effect.blood`,
  `engine/industry_tile.blood`, ANIT save writer) and are covered by the V2
  corpus runs.

## Evidence (real command output)
From `sh tools/check-all`:
```
C6 INDUSTRIES OK saves=11 industries=121 accepted=81 produced=115 tiles=1421
C6 INDUSTRY RUNTIME OK saves=4 ticks=10000 months=84
C6 INDUSTRY CLOSURE OK saves=1 months=360 checkpoints=16
C6 INDUSTRY COMMANDS OK record=30 states=4
C6 INDUSTRY DAILY OK saves=1 days=5000 checkpoints=5
C6 INDUSTRY BUILD OK record=8 states=3
C6 INDUSTRY BUILDER OK saves=1 months=550 days=100000 checkpoints=5
C6 INDUSTRY TEXT OK record=10 states=4
C6 INDUSTRY CARGO OK ticks=10000 loops=7 snapshots=7
C6 INDUSTRY PROSPECT OK record=3 states=4
C6 INDUSTRY NONDEITY OK record=7 states=8 money_ok
C6 INDUSTRY LUMBER OK record=1 loops=64 ticks=1024 states=4
C6 INDUSTRY WORLDGEN OK record=1 loops=6 states=3
C6 INDUSTRY FARM OK record=1 states=2
C6 INDUSTRY GENERATE OK states=2 industries=22 builder_ok
C6 INDUSTRY CUSTOMGEN OK states=2 industries=21 builder_ok
C6 INDUSTRY FARMDEL OK record=2 states=3
```
V2 passing runs: all 7 non-vehicle corpus saves at 1 day
(`V2 SAVE OK save=<save> days=1 chunks=62 state=ok` for temperate, arctic,
flat, steep, town_industry, toyland, tropic; 7/7 runs), and
`docs/COVERAGE.md` lists the unexecuted C6 functions keeping files at PORTED
(these are the documented gaps owned by later checkpoints in
`docs/PORT_GAPS.md`).

## Consequences
- C6 is PASS; deferred work is tracked in docs/PORT_GAPS.md with the owning
  checkpoints above.
- Later checkpoints cannot pass while their deferred C6 items remain open.
