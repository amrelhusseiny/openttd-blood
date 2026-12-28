#!/usr/bin/env python3
"""C14 recorded session replay verifier: oracle recording vs Blood replay."""
import os, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
SESSIONS = ["session_flat", "session_rail"]

sys.path.insert(0, str(ROOT / "tools"))
from state_dump import parse_state


def main():
    env = os.environ.copy()
    env["PATH"] = str(ROOT / "vendor/blood") + ":" + env.get("PATH", "")
    b = subprocess.run(["blood", "build", "game_run.main", "-o", "/tmp/game_run"],
                       cwd=ROOT, env=env, capture_output=True, text=True)
    if b.returncode != 0:
        print(b.stdout + b.stderr, file=sys.stderr); return 1
    oenv = os.environ.copy()
    oenv.update({"OTTD_ORACLE": "1", "OTTD_ORACLE_RES": "640x480", "HOME": str(ROOT / "oracle/home")})
    for name in SESSIONS:
        script = ROOT / "oracle/recordings" / f"{name}.script"
        committed = ROOT / "oracle/recordings" / f"{name}.record"
        oenv["OTTD_ORACLE_SCRIPT"] = str(script)
        o = subprocess.run([str(ROOT / "oracle/build/openttd"), "-v", "oracle", "-s", "null", "-m", "null",
                            "-b", "8bpp-simple", "-I", "OpenGFX", "-g", str(ROOT / "oracle/saves/flat.sav")],
                           cwd=ROOT, env=oenv, capture_output=True, text=True)
        if o.returncode != 0:
            print(f"RECORD REPLAY FAIL oracle {name}"); return 1
        regen = Path(f"/tmp/c14_{name}.record").read_text()
        if regen != committed.read_text():
            print(f"RECORD REPLAY FAIL regenerated record differs {name}"); return 1
        cmds = [l for l in regen.splitlines() if l.startswith("cmd ")]
        bmap = f"/tmp/c14_{name}_b.map"
        if os.path.exists(bmap): os.unlink(bmap)
        br = subprocess.run(["/tmp/game_run", str(ROOT), "flat", "0", "0", bmap, "", str(committed)],
                            capture_output=True, text=True)
        if br.returncode != 0:
            print(f"RECORD REPLAY FAIL blood {name}: {br.stdout} {br.stderr}"); return 1
        try:
            a = parse_state(Path(f"/tmp/c14_{name}_o.state").read_bytes(), source=f"oracle {name}")
            c = parse_state(br.stdout, source=f"blood {name}")
        except ValueError as e:
            print(f"RECORD REPLAY HASH FAIL {name}: {e}"); return 1
        bad = [k for k in sorted(set(a) | set(c), key=lambda k: (k == "hash", k)) if a.get(k) != c.get(k)]
        if bad:
            print(f"RECORD REPLAY STATE DIFF {name}: " + ", ".join(bad[:8])); return 1
        if Path(f"/tmp/c14_{name}_o.map").read_bytes() != Path(bmap).read_bytes():
            print(f"RECORD REPLAY MAP DIFF {name}"); return 1
        print(f"RECORD REPLAY OK session={name} commands={len(cmds)} map=ok state=ok")
    return 0

if __name__ == "__main__":
    sys.exit(main())
