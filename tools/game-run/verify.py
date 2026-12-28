#!/usr/bin/env python3
"""Run the Blood runtime 30-day non-vehicle save check against oracle state."""
import os, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]

sys.path.insert(0, str(ROOT / "tools"))
from state_dump import parse_state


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
    try:
        got = parse_state(r.stdout, source="blood temperate 30")
        want = parse_state((ROOT / "oracle/golden/temperate_30d.state").read_bytes(), source="golden temperate 30")
    except ValueError as e:
        print(f"GAME-RUN HASH FAIL: {e}")
        return 1
    bad = [k for k in sorted(set(got) | set(want), key=lambda k: (k == "hash", k)) if got.get(k) != want.get(k)]
    if bad:
        for k in bad:
            print(f"GAME-RUN DIFF {k}: got={got.get(k)!r} want={want.get(k)!r}")
        return 1
    print(f"GAME-RUN OK save=temperate days=30 tick={got.get('tick')} rng={got.get('rng')} map_checksum={got.get('map_checksum')}")
    return 0

if __name__ == "__main__":
    sys.exit(main())
