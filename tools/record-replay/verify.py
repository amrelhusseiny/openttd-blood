#!/usr/bin/env python3
"""C14 recorded session replay verifier: oracle recording vs Blood replay."""
import atexit, os, shutil, subprocess, sys, tempfile
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
SESSIONS = ["session_flat", "session_rail"]
TMP = Path(tempfile.mkdtemp(prefix="openttd-replay-"))
atexit.register(shutil.rmtree, TMP, True)

sys.path.insert(0, str(ROOT / "tools"))
from state_dump import parse_state


def main():
    env = os.environ.copy()
    env["PATH"] = str(ROOT / "vendor/blood") + ":" + env.get("PATH", "")
    game_run = TMP / "game_run"
    b = subprocess.run(["blood", "build", "game_run.main", "-o", str(game_run)],
                       cwd=ROOT, env=env, capture_output=True, text=True)
    if b.returncode != 0:
        print(b.stdout + b.stderr, file=sys.stderr); return 1
    oenv = os.environ.copy()
    oenv.update({"OTTD_ORACLE": "1", "OTTD_ORACLE_RES": "640x480", "HOME": str(ROOT / "oracle/home")})
    for name in SESSIONS:
        script = ROOT / "oracle/recordings" / f"{name}.script"
        committed = ROOT / "oracle/recordings" / f"{name}.record"
        # Rewrite the script's hardcoded /tmp/c14_* paths into the per-run dir.
        run_script = TMP / f"{name}.script"
        run_script.write_text(script.read_text().replace("/tmp/c14_", str(TMP / "c14_")))
        oenv["OTTD_ORACLE_SCRIPT"] = str(run_script)
        o = subprocess.run([str(ROOT / "oracle/build/openttd"), "-v", "oracle", "-s", "null", "-m", "null",
                            "-b", "8bpp-simple", "-I", "OpenGFX", "-g", str(ROOT / "oracle/saves/flat.sav")],
                           cwd=ROOT, env=oenv, capture_output=True, text=True)
        if o.returncode != 0:
            print(f"RECORD REPLAY FAIL oracle {name}"); return 1
        regen = (TMP / f"c14_{name}.record").read_text()
        if regen != committed.read_text():
            print(f"RECORD REPLAY FAIL regenerated record differs {name}"); return 1
        cmds = [l for l in regen.splitlines() if l.startswith("cmd ")]
        bmap = TMP / f"c14_{name}_b.map"
        br = subprocess.run([str(game_run), str(ROOT), "flat", "0", "0", str(bmap), "", str(committed)],
                            capture_output=True, text=True)
        if br.returncode != 0:
            print(f"RECORD REPLAY FAIL blood {name}: {br.stdout} {br.stderr}"); return 1
        try:
            a = parse_state((TMP / f"c14_{name}_o.state").read_bytes(), source=f"oracle {name}")
            c = parse_state(br.stdout, source=f"blood {name}")
        except ValueError as e:
            print(f"RECORD REPLAY HASH FAIL {name}: {e}"); return 1
        bad = [k for k in sorted(set(a) | set(c), key=lambda k: (k == "hash", k)) if a.get(k) != c.get(k)]
        if bad:
            print(f"RECORD REPLAY STATE DIFF {name}: " + ", ".join(bad[:8])); return 1
        if (TMP / f"c14_{name}_o.map").read_bytes() != bmap.read_bytes():
            print(f"RECORD REPLAY MAP DIFF {name}"); return 1
        print(f"RECORD REPLAY OK session={name} commands={len(cmds)} map=ok state=ok")
    return 0

if __name__ == "__main__":
    sys.exit(main())
