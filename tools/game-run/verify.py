#!/usr/bin/env python3
"""Run the Blood runtime 30-day non-vehicle save check against oracle state."""
import os, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]

def parse_state(text):
    out = {}
    for line in text.splitlines():
        if not line or line.startswith(("OTTD-STATE", "frame ", "irng ", "hash ")):
            continue
        p = line.split()
        if not p:
            continue
        if p[0] in ("town", "industry", "vehicle"):
            out[p[0] + " " + p[1]] = line
        elif p[0] == "company":
            # Oracle company id formatting includes a NUL byte; compare stable fields.
            out["company"] = " ".join(x for x in p[2:] if x != "money") + " money " + p[3]
        else:
            out[p[0]] = " ".join(p[1:])
    return out

def main():
    env = os.environ.copy()
    env["PATH"] = str(ROOT / "vendor/blood") + ":" + env.get("PATH", "")
    b = subprocess.run(["blood", "build", "game_run.main", "-o", "/tmp/game_run"],
                       cwd=ROOT, env=env, capture_output=True, text=True)
    if b.returncode != 0:
        print(b.stdout + b.stderr, file=sys.stderr)
        return 1
    r = subprocess.run(["/tmp/game_run", str(ROOT), "temperate", "30"], capture_output=True, text=True)
    if r.returncode != 0:
        print("GAME-RUN FAIL", r.returncode, r.stderr, r.stdout)
        return 1
    got = parse_state(r.stdout)
    want = parse_state((ROOT / "oracle/golden/temperate_30d.state").read_text(errors="ignore"))
    bad = [k for k in sorted(set(got) | set(want)) if got.get(k) != want.get(k)]
    if bad:
        for k in bad:
            print(f"GAME-RUN DIFF {k}: got={got.get(k)!r} want={want.get(k)!r}")
        return 1
    print(f"GAME-RUN OK save=temperate days=30 tick={got.get('tick')} rng={got.get('rng')} map_checksum={got.get('map_checksum')}")
    return 0

if __name__ == "__main__":
    sys.exit(main())
