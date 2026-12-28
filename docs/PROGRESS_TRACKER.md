# OpenTTD-Blood Progress Tracker

**Purpose:** Single glance tracker for conversion progress (code + milestones).  
**Last updated:** 2026-12-28 (manual update)  
**Repo:** `/workspace/openttd-blood`  
**HEAD at update:** `937b809 [WIP] C9/M5 WIP freeze` (clean after freeze)

> **Source of truth for goal/order:** `/workspace/TARGET.md` (v3, PRIORITY RULE / §3 / §12 / §13).  
> **Source of truth for computed progress:** `tools/progress` + `docs/PORT_MAP.md`.  
> Percentages below are **approx/manual** unless marked "computed".

---

## 0) Where we are now (active focus)

- **TARGET v3.1 active milestone:** M4 (MILESTONE_LOCK=M4 on main, commit `2fbe672`).
  1. ✅ M3a temperate_default 1 day identical V2.
  2. ✅ M3b all non-vehicle corpus saves 1 day identical V2 (agent1 `97baba9`).
  3. ✅ M3d C3-C6 closed PASS, MILESTONE_LOCK set to M4 (agent1 `2fbe672`).
  4. ⏳ M4 in progress: vehicle-save V2 loop (rail/road/ship/aircraft) 1 day then 1 year on all 11 saves; C9 unfrozen, C10 allowed when reached.
- **Policy:** 1-day tests enough (no 30-day). No timer/poll loops. Agents must continue on completion and notify orchestrator on blocker/§13 step completion.
- **Agent2:** on branch `wip/sandbox2-savedump`, tools/saveload scope; latest `1bec09a` hash-line audit/fix.

---

## 1) Computed progress (do not hand-edit)

From `tools/progress`:
- `PORT_MAP files=482  STATE-VERIFIED=0 (0.0%)  FUNCTION-VERIFIED=6  PORTED=68  SKELETON=408`
- `COVERAGE passing_runs=0 failed_runs=0 functions=904 executed=0`

**Computed STATE-VERIFIED:** 0.0% (0/482)  
**Computed FUNCTION-VERIFIED:** 1.2% (6/482)  
**Computed PORTED:** 14.1% (68/482)  
**Computed SKELETON:** 84.6% (408/482)

---

## 2) Milestone/checkpoint view (approx, legacy-aware)

> TARGET v3 note: C3–C11/scenario goldens are legacy drafts; they do NOT count as progress until STATE-VERIFIED.

| Area | Checkpoints | Status | Approx % | Notes |
|---|---|---|---:|---|
| A Setup/oracle/corpus | A1-A4 | PASS | 100% | Baseline kept green |
| B Assets/load/content | B1-B3 | PASS | 100% | Baseline kept green |
| C1 RNG | C1 | PASS | 100% |  |
| C2 Date/timers | C2 | PASS | 100% |  |
| C3 Commands | C3 | PASS (legacy) | 80% | Not STATE-VERIFIED |
| C4 Terrain/trees/water | C4 | PASS (legacy) | 70% | Not STATE-VERIFIED |
| C5 Towns | C5 | PASS (legacy) | 60% | Not STATE-VERIFIED |
| C6 Industries | C6 | PASS (legacy) | 75% | Not STATE-VERIFIED |
| C7 Rail/signals/trains/YAPF | C7 | IN PROGRESS | 45% | Frozen by §3 until M3 passes |
| C8 Road vehicles | C8 | IN PROGRESS | 35% | Frozen by §3 until M3 passes |
| C9 Ships | C9 | IN PROGRESS | 20% | Frozen by §3 until M3 passes |
| C10 Aircraft | C10 | NOT STARTED | 0% | Must not start until M4 |
| C11 Stations/cargo/loading/linkgraph | C11 | IN PROGRESS | 15% | Frozen by §3 until M3 passes |
| C12 Companies/finance/news/disasters | C12 | NOT STARTED | 0% |  |
| C13 1-year state hashes | C13 | PASS (legacy) | 50% | Needs v2 STATE-VERIFIED proof |
| C14 Replay | C14 | PASS (legacy) | 30% | Needs v2 STATE-VERIFIED proof |
| D1 Viewports | D1 | IN PROGRESS | 40% | M5 work exists; off-target now |
| D2 Vehicle/effect anim | D2 | NOT STARTED | 0% |  |
| D3 Zoom levels | D3 | IN PROGRESS | 35% | M5 work exists; off-target now |
| E1-E4 UI/audio | E1-E4 | NOT STARTED | 0% |  |
| F1-F5 Playable/signoff | F1-F5 | NOT STARTED | 0% |  |
| G1-G5 Mod platform | G1-G5 | NOT STARTED | 0% | Post-M7 |

**Overall (approx, legacy checkpoint view):** ~31% (15 PASS / 6 IN PROGRESS / 17 NOT STARTED out of 38).  
**Overall (TARGET v3 computed):** STATE-VERIFIED 0.0% (this is the strict metric).

---

## 3) Component/file tree (what exists, where to look)

Legend: `[PASS]` legacy/pass evidence, `[WIP]` partial, `[TODO]` missing, `[FROZEN]` do not touch until M3 passes.

```text
/workspace/openttd-blood/
├── TARGET.md                         [source of truth v3]
├── SOURCES.md
├── PROGRESS.md                       [hand/legacy checkpoint log]
├── PROGRESS_TRACKER.md               [this file]
├── docs/
│   ├── CURRENT_TASK.md               [MUST be rewritten to M3a only]  [!]
│   ├── PORT_MAP.md                   [computed/status map, 482 files]
│   ├── JOURNAL.md
│   ├── PORT_GAPS.md
│   ├── ARCHITECTURE.md
│   ├── ast/                          [AST extracts]
│   ├── port-notes/                   [per-subsystem notes]
│   └── evidence/                     [checkpoint evidence]
├── engine/                           [core sim + rendering helpers]
│   ├── calendar.blood                [PASS/WIP] C2
│   ├── command.blood                 [WIP/FROZEN] C3
│   ├── content.blood                 [PASS/WIP] B3
│   ├── content_tables.blood          [PASS/WIP] B3
│   ├── depot.blood                   [WIP/FROZEN]
│   ├── economy.blood                 [WIP/FROZEN] C4/C6/C12
│   ├── effect.blood                  [WIP/FROZEN]
│   ├── engines.blood                 [WIP]
│   ├── geometry.blood                [WIP]
│   ├── history.blood                 [WIP]
│   ├── industry*.blood               [WIP/FROZEN] C6
│   ├── map.blood                     [WIP] core
│   ├── math.blood                    [FUNCTION-VERIFIED path] M3 support
│   ├── rail.blood                    [WIP/FROZEN] C7
│   ├── rng.blood                     [PASS] C1
│   ├── road.blood                    [WIP/FROZEN] C4/C8
│   ├── road_veh_data.blood           [WIP/FROZEN] C8
│   ├── ship.blood                    [WIP/FROZEN] C9
│   ├── station.blood                 [WIP/FROZEN] C11
│   ├── string_consumer.blood         [FUNCTION-VERIFIED] core
│   ├── strings.blood                 [WIP]
│   ├── subsidy.blood                 [WIP/FROZEN] C12
│   ├── terrain.blood                 [WIP/FROZEN] C4
│   ├── tilearea.blood                [WIP]
│   ├── tileloop.blood                [WIP/FROZEN] C4
│   ├── timers.blood                  [PASS/WIP] C2
│   ├── town.blood / town_growth.blood[WIP/FROZEN] C5
│   ├── train.blood                   [WIP/FROZEN] C7
│   ├── tree.blood                    [WIP/FROZEN] C4
│   ├── utf8.blood                    [PORTED] core
│   ├── vehicle.blood                 [WIP/FROZEN] C7/C8/C9/C10
│   └── water.blood                   [WIP/FROZEN] C4/C9
├── saveload/                         [B2/M2 support]
│   ├── savegame.blood                [PASS/WIP] B2
│   ├── all_chunks_sl.blood           [WIP] M2 chunk parity
│   ├── *_sl.blood                    [WIP] chunk decoders
│   └── writer_sl.blood               [WIP]
├── grf/                              [B1/M5 visuals support]
│   ├── grf.blood                     [PASS/WIP] B1
│   ├── newgrf.blood / newgrf_runtime.blood [WIP]
│   ├── palette.blood                 [PASS/WIP]
│   └── landscape.blood               [WIP]
├── tools/                            [verification/tooling]
│   ├── progress                      [computed metric]
│   ├── port-map                      [PORT_MAP generator]
│   ├── check-all                     [gate]
│   ├── bisect                        [M3a helper]
│   ├── savedump / save-rewrite       [M2]
│   ├── fndiff                        [V1]
│   ├── diffstate / diffimage         [V2/V3 support]
│   ├── c4/c5/c6/c7/calendar/command/content-verify [legacy checks]
│   ├── d1-verify                     [M5/D1-D3 visual checks]
│   └── game-run / record-replay      [C13/C14 support]
├── tests/                            [smoke/unit]
├── render/ ui/ audio/ net/ script/ mods/ web/ server/  [TODO / mostly empty for parity targets]
└── oracle/                           [reference + goldens/patches/scripts]
```

---

## 4) What "done" means (TARGET v3)

- **PORTED:** Blood code exists for C++ file/function.
- **FUNCTION-VERIFIED:** V1 fndiff passes.
- **STATE-VERIFIED:** V2 full-state corpus run identical (this is the real progress metric).
- **PASS checkpoint (legacy):** evidence exists, but may not satisfy v2 STATE-VERIFIED.

---

## 5) Immediate next actions (must match §13)

- [x] §13.1 Freeze uncommitted work locally (`937b809`).
- [ ] §13.2 Rewrite `docs/CURRENT_TASK.md` to M3a only.
- [ ] §13.3 Run M3a V2 loop: `temperate_default` 1 day identical full-state dump (then M3b 30 days, M3c, M3d).
- [ ] Keep `tools/check-all` green before status-changing commits.
- [ ] Do not start/resume C9/C10/M5 until M3 passes.

---

## 6) Update checklist (when updating this tracker)

1. Run `./tools/progress` and copy computed line.
2. Update HEAD / dirty status.
3. Update §13 step checkboxes.
4. Only mark % changes with evidence (commit hash / command output / evidence file).
5. If PORT_MAP status changed, regenerate/commit PORT_MAP via tools (not by hand).
