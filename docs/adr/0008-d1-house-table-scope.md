# ADR 0008: D1 house draw table scope and viewport sorter fixes

- Status: accepted
- Date: 2026-12-28
- Milestone: M5

## Context
`DrawTile_Town` selects its ground/building sprites from the 1,760-row
`_town_draw_tile_data` table. The verifier previously hand-coded only HouseID
3, 6 and stadium 20..23. `flat.sav` contains 18 legacy HouseIDs (3, 6, 9, 11,
12, 14, 15, 16, 20..27, 29, 39), and zoomed-out town views also expose
`ViewportSortParentSprites` and tree-combine ordering.

## Decision
- Generate `tools/d1-verify/town_land.blood` mechanically from
  `vendor/openttd/src/table/town_land.h` (`tools/d1-verify/gen_town_land.py`)
  for the 18 HouseIDs present in `flat.sav`, with all 4 variants x 4 stages
  per HouseID (288 rows). Deferred HouseIDs from other corpus saves
  (arctic/tropic/toyland/temperate, e.g. 10, 31, 37, 44..49, 78..109) remain
  owned by D1 (M5) and are added when those save render slices are verified.
- Render houses through the ported table (`DrawTile_Town`): `GetHouseBuildingStage`
  (`IsHouseCompleted` ? 3 : GB(m5,3,2)), `TileHash2Bit` variant, ground sprite
  with `GetNonSprite` recolour data (`+1` remap byte), and `AddSortableSpriteToDraw`
  with layout origin/extent bounds.
- Trees use `StartSpriteCombine`/`EndSpriteCombine` with the exact
  swap-with-last draw order from `DrawTile_Trees`.
- Fix `sort_parents` to match `ViewportSortParentSprites` exactly: list sorted
  ascending by `(xmin+ymin, pointer/index)`, iterator-equivalent `prev` and
  `preceding_prev` updates across erasures, and descending `order` sort for
  preceding sprites.

## Evidence (real command output)
```
$ python3 tools/d1-verify/verify.py > /tmp/d1_verify_house.log && echo OK
OK
$ grep -c 'VIEW OK' /tmp/d1_verify_house.log
91
$ grep -E 'zoom=(4|5) ' /tmp/d1_verify_house.log | tail -15
D1 HOUSE4 VIEW OK view=16x16@57,18 zoom=4 pixels=256
D1 ROAD4 VIEW OK view=16x16@16,57 zoom=4 pixels=256
D1 TOWN4 VIEW OK view=16x16@58,37 zoom=4 pixels=256
D1 HOUSE5 VIEW OK view=16x16@57,18 zoom=5 pixels=256
D1 TOWN5 VIEW OK view=16x16@59,37 zoom=5 pixels=256
D1 TOWN5B VIEW OK view=16x16@57,40 zoom=5 pixels=256
D1 ROAD5 VIEW OK view=16x16@58,37 zoom=5 pixels=256
```

## Consequences
- All `flat.sav` house IDs render table-driven at zoom 0-5 in supported views.
- Other save landscapes and remaining D1 scenery (coasts, road details, rail,
  industries, foundations, snow/desert) stay tracked under D1 (M5).
