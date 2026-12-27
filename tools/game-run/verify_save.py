#!/usr/bin/env python3
"""V2 full-state savegame diff: oracle vs Blood runtime canonical chunks."""
import os, subprocess, sys, tempfile
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]

def parse_state(text):
    out = {}
    for line in text.splitlines():
        if not line or line.startswith(("OTTD-STATE", "frame ", "irng ", "hash ")):
            continue
        p = line.split()
        if not p: continue
        if p[0] in ("town", "industry", "vehicle"):
            out[p[0] + " " + p[1]] = line
        elif p[0] == "company":
            out["company"] = " ".join(x for x in p[2:] if x != "money") + " money " + (p[3] if len(p) > 3 else "")
        else:
            out[p[0]] = " ".join(p[1:])
    return out

def chunk_lines(dump):
    return [l for l in dump.splitlines() if l.startswith("chunk ")]

def main():
    env = os.environ.copy()
    env["PATH"] = str(ROOT / "vendor/blood") + ":" + env.get("PATH", "")
    for entry, out in [("game_run.main", "/tmp/game_run"), ("savedump.main", "/tmp/savedump")]:
        b = subprocess.run(["blood", "build", entry, "-o", out], cwd=ROOT, env=env, capture_output=True, text=True)
        if b.returncode != 0:
            print(b.stdout + b.stderr, file=sys.stderr); return 1
    oracle = ROOT / "oracle/build/openttd"
    oenv = os.environ.copy()
    oenv.update({"OTTD_ORACLE": "1", "OTTD_ORACLE_RES": "640x480", "HOME": str(ROOT / "oracle/home")})
    for days in (1, 30):
        ost = f"/tmp/oracle_save_{days}.state"; osav = f"/tmp/oracle_save_{days}.sav"
        script = f"/tmp/oracle_save_{days}.txt"
        Path(script).write_text(f"run-days {days}\ndump-state {ost}\nsave {osav}\nquit\n")
        oenv["OTTD_ORACLE_SCRIPT"] = script
        o = subprocess.run([str(oracle), "-v", "oracle", "-s", "null", "-m", "null", "-b", "8bpp-simple",
                            "-I", "OpenGFX", "-g", str(ROOT / "oracle/saves/temperate.sav")],
                           cwd=ROOT, env=oenv, capture_output=True, text=True)
        if o.returncode != 0:
            print(f"V2 oracle failure days={days}"); return 1
        bsave = f"/tmp/blood_save_{days}.sav"
        br = subprocess.run(["/tmp/game_run", str(ROOT), "temperate", str(days), "0", "", bsave],
                            capture_output=True, text=True)
        if br.returncode != 0:
            print(f"V2 blood failure days={days}: {br.stdout} {br.stderr}"); return 1
        a = parse_state(Path(ost).read_text(errors="ignore")); b = parse_state(br.stdout)
        bad = [k for k in sorted(set(a) | set(b)) if a.get(k) != b.get(k)]
        if bad:
            print(f"V2 STATE DIFF days={days}: " + ", ".join(bad[:8])); return 1
        od = subprocess.run(["/tmp/savedump", osav], capture_output=True, text=True)
        bd = subprocess.run(["/tmp/savedump", bsave], capture_output=True, text=True)
        if od.returncode != 0 or bd.returncode != 0:
            print(f"V2 savedump failure days={days}"); return 1
        oc = chunk_lines(od.stdout); bc = chunk_lines(bd.stdout)
        if oc != bc:
            for i in range(max(len(oc), len(bc))):
                x = oc[i] if i < len(oc) else "<missing>"; y = bc[i] if i < len(bc) else "<missing>"
                if x != y:
                    print(f"V2 CHUNK DIFF days={days} line {i}: got={y} want={x}"); break
            return 1
        print(f"V2 SAVE OK save=temperate days={days} chunks={len(oc)} state=ok")
    return 0

if __name__ == "__main__":
    sys.exit(main())
