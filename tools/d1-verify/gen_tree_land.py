#!/usr/bin/env python3
"""Regenerate tools/d1-verify/tree_land.blood from vendor/openttd/src/table/tree_land.h."""
from pathlib import Path
import re
ROOT = Path(__file__).resolve().parents[2]


def balanced_rows(body):
    rows = []
    i = 0
    depth = 0
    start = None
    while i < len(body):
        ch = body[i]
        if ch == '{':
            if depth == 0:
                start = i
            depth += 1
        elif ch == '}':
            depth -= 1
            if depth == 0:
                rows.append(body[start:i + 1])
        i += 1
    return rows


def main():
    src = (ROOT / "vendor/openttd/src/table/tree_land.h").read_text()
    start = src.index("_tree_layout_sprite")
    start = src.index("{", start)
    depth = 0
    for i in range(start, len(src)):
        if src[i] == "{":
            depth += 1
        elif src[i] == "}":
            depth -= 1
            if depth == 0:
                end = i + 1
                break
    rows = balanced_rows(src[start + 1:end - 1])
    sprites_h = (ROOT / "vendor/openttd/src/table/sprites.h").read_text()
    consts = {}
    for m in re.finditer(r"static const (?:SpriteID|PaletteID)\s+(\w+)\s*=\s*([^;]+);", sprites_h):
        try:
            consts[m.group(1)] = int(m.group(2).strip(), 0)
        except ValueError:
            pass
    consts["PAL_NONE"] = 0
    def val(tok):
        tok = tok.strip()
        return consts[tok] if tok in consts else int(tok, 0)

    sprite_vals = []
    pal_vals = []
    for row in rows:
        sprs = re.findall(r"\{\s*(0x[0-9A-Fa-f]+|\d+)\s*,\s*([A-Z_][A-Z0-9_]*)\s*\}", row)
        if len(sprs) != 4:
            raise SystemExit(f"bad tree row: {row}")
        for a, b in sprs:
            sprite_vals.append(val(a))
            pal_vals.append(val(b))

    out = [
        "// Generated from vendor/openttd/src/table/tree_land.h _tree_layout_sprite.",
        "// port of: src/table/tree_land.h::_tree_layout_sprite",
        "namespace tree_land",
        "",
        "pub struct TreeSprite {",
        "    sprite: u64,",
        "    pal: u64,",
        "}",
        "",
        "pub fn tree_sprite(index: u64, slot: u64) -> TreeSprite {",
        "    let sprites: Vec<u64> = [" + ", ".join(f"{v}u64" for v in sprite_vals) + "]",
        "    let pals: Vec<u64> = [" + ", ".join(f"{v}u64" for v in pal_vals) + "]",
        "    let idx = index * 4u64 + slot",
        "    return TreeSprite { sprite: sprites[idx], pal: pals[idx] }",
        "}",
    ]
    (ROOT / "tools/d1-verify/tree_land.blood").write_text("\n".join(out) + "\n")


if __name__ == "__main__":
    main()
