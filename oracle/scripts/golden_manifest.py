#!/usr/bin/env python3
"""Generate or verify oracle/golden/MANIFEST.sha256 (ADR 0004).

Usage:
  python3 oracle/scripts/golden_manifest.py --write
  python3 oracle/scripts/golden_manifest.py
"""
import hashlib, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
GOLD = ROOT / "oracle/golden"
MANIFEST = GOLD / "MANIFEST.sha256"

def sha256(path):
    h = hashlib.sha256()
    with path.open("rb") as f:
        while True:
            b = f.read(1 << 20)
            if not b:
                break
            h.update(b)
    return h.hexdigest()

def current_entries():
    out = []
    for p in sorted(GOLD.rglob("*")):
        if p.is_file() and p != MANIFEST:
            rel = p.relative_to(GOLD).as_posix()
            out.append((sha256(p), rel))
    return out

def main():
    write = "--write" in sys.argv[1:]
    if write:
        entries = current_entries()
        MANIFEST.write_text("".join(f"{h}  {rel}\n" for h, rel in entries))
        print(f"GOLDEN MANIFEST wrote {len(entries)} entries")
        return 0
    if not MANIFEST.exists():
        print("GOLDEN MANIFEST FAIL: oracle/golden/MANIFEST.sha256 missing")
        return 1
    want = {}
    for line in MANIFEST.read_text().splitlines():
        if not line.strip():
            continue
        h, rel = line.split("  ", 1)
        want[rel] = h
    got = dict((rel, h) for h, rel in current_entries())
    missing = sorted(set(want) - set(got))
    extra = sorted(set(got) - set(want))
    bad = sorted(rel for rel in set(want) & set(got) if want[rel] != got[rel])
    if missing or extra or bad:
        print(f"GOLDEN MANIFEST FAIL missing={len(missing)} extra={len(extra)} mismatched={len(bad)}")
        for rel in (missing[:5] + extra[:5] + bad[:5]):
            print("  " + rel)
        return 1
    print(f"GOLDEN MANIFEST OK files={len(want)}")
    return 0

if __name__ == "__main__":
    sys.exit(main())
