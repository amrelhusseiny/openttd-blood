#!/usr/bin/env python3
"""Regenerate tools/d1-verify/town_land.blood from vendor/openttd/src/table/town_land.h."""
from pathlib import Path
import re
ROOT = Path(__file__).resolve().parents[2]
IDS = [3, 6, 9, 11, 12, 14, 15, 16, 20, 21, 22, 23, 24, 25, 26, 27, 29, 39]

def main():
    lines = (ROOT / "vendor/openttd/src/table/town_land.h").read_text().splitlines()
    start = next(i for i, l in enumerate(lines) if "_town_draw_tile_data[]" in l)
    end = next(i for i in range(start + 1, len(lines)) if lines[i].startswith("};"))
    rows = [l.strip() for l in lines[start + 1:end] if l.strip().startswith("M(")]
    sprites = (ROOT / "vendor/openttd/src/table/sprites.h").read_text()
    consts = {}
    for m in re.finditer(r"(?:static const (?:SpriteID|PaletteID)|static constexpr SpriteID)\s+(\w+)\s*=\s*([^;]+);", sprites):
        try:
            consts[m.group(1)] = int(m.group(2).strip(), 0)
        except ValueError:
            pass
    consts["PAL_NONE"] = 0
    def val(tok):
        tok = tok.strip()
        return consts[tok] if tok in consts else int(tok, 0)
    out = [
        "// Generated from vendor/openttd/src/table/town_land.h _town_draw_tile_data.",
        "// port of: src/table/town_land.h::_town_draw_tile_data",
        "namespace town_land",
        "",
        "pub struct HouseDrawRow {",
        "    ground_sprite: u64,",
        "    ground_pal: u64,",
        "    building_sprite: u64,",
        "    building_pal: u64,",
        "    dx: i64,",
        "    dy: i64,",
        "    sx: i64,",
        "    sy: i64,",
        "    sz: i64,",
        "    draw_proc: u8,",
        "}",
        "",
        "pub fn house_draw_row(house_id: u64, variant: u64, stage: u64) -> HouseDrawRow {",
        "    let idx = house_id * 16u64 + variant * 4u64 + stage",
        "    match idx {",
    ]
    for hid in IDS:
        for variant in range(4):
            for stage in range(4):
                idx = hid * 16 + variant * 4 + stage
                parts = [x.strip() for x in rows[idx][len("M("):].rstrip("),").split(",")]
                s1, p1, s2, p2, dx, dy, sx, sy, sz, p = parts
                out.append(
                    f"        {idx}u64 => return HouseDrawRow {{ ground_sprite: {val(s1)}u64, ground_pal: {val(p1)}u64, "
                    f"building_sprite: {val(s2)}u64, building_pal: {val(p2)}u64, dx: {int(dx,0)}i64, dy: {int(dy,0)}i64, "
                    f"sx: {int(sx,0)}i64, sy: {int(sy,0)}i64, sz: {int(sz,0)}i64, draw_proc: {int(p,0)}u8 }},")
    out += [
        "        _ => return HouseDrawRow { ground_sprite: 0u64, ground_pal: 0u64, building_sprite: 0u64, building_pal: 0u64, dx: 0i64, dy: 0i64, sx: 0i64, sy: 0i64, sz: 0i64, draw_proc: 0u8 },",
        "    }",
        "}",
    ]
    (ROOT / "tools/d1-verify/town_land.blood").write_text("\n".join(out) + "\n")

if __name__ == "__main__":
    main()
