#!/usr/bin/env python3
"""Regenerate tools/d1-verify/industry_land.blood from vendor/openttd/src/table/industry_land.h and build_industry.h."""
from pathlib import Path
import re
ROOT = Path(__file__).resolve().parents[2]
MOD = 1 << 30  # PALETTE_MODIFIER_COLOUR

def parse_anim_state(src):
    start = src.index("_origin_industry_tile_specs[")
    body = src[start:src.index("};", start)]
    body = re.sub(r"/\*.*?\*/", "", body, flags=re.S)
    body = re.sub(r"//[^\n]*", "", body)
    arr = body[body.index("=") + 1:].lstrip()
    assert arr[0] == "{"
    arr = arr[1:]
    entries = []
    i = 0
    while i < len(arr):
        if arr[i] == "{":
            depth = 1
            j = i + 1
            while j < len(arr) and depth > 0:
                if arr[j] == "{": depth += 1
                elif arr[j] == "}": depth -= 1
                j += 1
            entries.append(arr[i + 1:j - 1])
            i = j
        else:
            i += 1
    return [parts[-1].strip() == "true" for e in entries
            for parts in [[p.strip() for p in e.split(",") if p.strip()]]]

def main():
    lines = (ROOT / "vendor/openttd/src/table/industry_land.h").read_text().splitlines()
    start = next(i for i, l in enumerate(lines) if "_industry_draw_tile_data[" in l)
    end = next(i for i in range(start + 1, len(lines)) if lines[i].startswith("};"))
    rows = [l.strip() for l in lines[start + 1:end] if l.strip().startswith("M(")]
    sprites = (ROOT / "vendor/openttd/src/table/sprites.h").read_text()
    consts = {"PAL_NONE": 0}
    for m in re.finditer(r"(?:static const (?:SpriteID|PaletteID)|static constexpr SpriteID)\s+(\w+)\s*=\s*([^;]+);", sprites):
        try:
            consts[m.group(1)] = int(m.group(2).strip(), 0)
        except ValueError:
            pass
    def sprite_val(tok):
        m = re.match(r"\s*(0x[0-9A-Fa-f]+|\d+)(.*)$", tok)
        if not m:
            raise SystemExit(f"bad sprite token: {tok}")
        v = int(m.group(1), 0)
        rest = m.group(2).strip()
        if rest:
            if "PALETTE_MODIFIER_COLOUR" not in rest:
                raise SystemExit(f"unknown modifier: {tok}")
            v |= MOD
        return v
    def pal_val(tok):
        tok = tok.strip()
        return consts[tok] if tok in consts else int(tok, 0)

    anim = parse_anim_state((ROOT / "vendor/openttd/src/table/build_industry.h").read_text())
    out = [
        "// Generated from vendor/openttd/src/table/industry_land.h _industry_draw_tile_data",
        "// and vendor/openttd/src/table/build_industry.h _origin_industry_tile_specs.",
        "// port of: src/table/industry_land.h::_industry_draw_tile_data",
        "// port of: src/table/build_industry.h::_origin_industry_tile_specs",
        "namespace industry_land",
        "",
        "pub struct IndustryDrawRow {",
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
        "pub fn industry_anim_state(gfx: u64) -> bool {",
        "    match gfx {",
    ]
    for idx, a in enumerate(anim):
        if a:
            out.append(f"        {idx}u64 => return true,")
    out += [
        "        _ => return false,",
        "    }",
        "}",
        "",
        "pub fn industry_draw_row(gfx: u64, stage: u64) -> IndustryDrawRow {",
        "    let idx = gfx * 4u64 + stage",
        "    match idx {",
    ]
    for idx, row in enumerate(rows):
        body = row[len("M("):]
        if body.endswith(","): body = body[:-1]
        assert body.endswith(")"), row
        parts = [x.strip() for x in body[:-1].split(",")]
        if len(parts) != 10:
            raise SystemExit(f"bad row {idx}: {row}")
        s1, p1, s2, p2, dx, dy, sx, sy, sz, p = parts
        out.append(
            f"        {idx}u64 => return IndustryDrawRow {{ ground_sprite: {sprite_val(s1)}u64, ground_pal: {pal_val(p1)}u64, "
            f"building_sprite: {sprite_val(s2)}u64, building_pal: {pal_val(p2)}u64, dx: {int(dx,0)}i64, dy: {int(dy,0)}i64, "
            f"sx: {int(sx,0)}i64, sy: {int(sy,0)}i64, sz: {int(sz,0)}i64, draw_proc: {int(p,0)}u8 }},")
    out += [
        "        _ => return IndustryDrawRow { ground_sprite: 0u64, ground_pal: 0u64, building_sprite: 0u64, building_pal: 0u64, dx: 0i64, dy: 0i64, sx: 0i64, sy: 0i64, sz: 0i64, draw_proc: 0u8 },",
        "    }",
        "}",
    ]
    (ROOT / "tools/d1-verify/industry_land.blood").write_text("\n".join(out) + "\n")

if __name__ == "__main__":
    main()
