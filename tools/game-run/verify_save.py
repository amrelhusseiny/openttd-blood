#!/usr/bin/env python3
"""V2 full-state savegame diff: oracle vs Blood runtime canonical chunks."""
import json, os, subprocess, sys, tempfile
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
RESULTS = Path(os.environ.get("V2_RESULTS_PATH", "/tmp/v2_results.jsonl"))
COVERAGE_DIR = Path(os.environ.get("V2_COVERAGE_DIR", "/tmp"))
TMP_DIR = Path(os.environ.get("V2_TMP_DIR", "/tmp"))
BIN_DIR = Path(os.environ.get("V2_BIN_DIR", "/tmp"))

def record(save, days, status, coverage, chunks=0, detail=""):
    with RESULTS.open("a") as f:
        f.write(json.dumps({"save": save, "days": days, "status": status,
                            "coverage": coverage, "chunks": chunks, "detail": detail}) + "\n")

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
    RESULTS.write_text("")
    COVERAGE_DIR.mkdir(parents=True, exist_ok=True)
    TMP_DIR.mkdir(parents=True, exist_ok=True)
    BIN_DIR.mkdir(parents=True, exist_ok=True)
    game_run = str(BIN_DIR / "game_run")
    savedump = str(BIN_DIR / "savedump")
    b = subprocess.run(["python3", str(ROOT / "tools/coverage_build.py"), game_run],
                       cwd=ROOT, env=env, capture_output=True, text=True)
    if b.returncode != 0:
        print(b.stdout + b.stderr, file=sys.stderr); return 1
    b = subprocess.run(["blood", "build", "savedump.main", "-o", savedump],
                       cwd=ROOT, env=env, capture_output=True, text=True)
    if b.returncode != 0:
        print(b.stdout + b.stderr, file=sys.stderr); return 1
    oracle = ROOT / "oracle/build/openttd"
    oenv = os.environ.copy()
    oenv.update({"OTTD_ORACLE": "1", "OTTD_ORACLE_RES": "640x480", "HOME": str(ROOT / "oracle/home")})
    cases = [("temperate", 1), ("temperate", 30),
             ("arctic", 30), ("flat", 30), ("steep", 30),
             ("town_industry", 30), ("toyland", 30), ("tropic", 30),
             ("rail", 30), ("road", 30), ("ship", 30), ("aircraft", 30)]
    for save in ["temperate", "arctic", "flat", "steep", "town_industry",
                 "toyland", "tropic", "rail", "road", "ship", "aircraft"]:
        cases.append((save, 365))
    for save, days in cases:
        ost = str(TMP_DIR / f"oracle_save_{save}_{days}.state")
        osav = str(TMP_DIR / f"oracle_save_{save}_{days}.sav")
        script = str(TMP_DIR / f"oracle_save_{save}_{days}.txt")
        Path(script).write_text(f"run-days {days}\ndump-state {ost}\nsave {osav}\nquit\n")
        oenv["OTTD_ORACLE_SCRIPT"] = script
        o = subprocess.run([str(oracle), "-v", "oracle", "-s", "null", "-m", "null", "-b", "8bpp-simple",
                            "-I", "OpenGFX", "-g", str(ROOT / "oracle/saves" / f"{save}.sav")],
                           cwd=ROOT, env=oenv, capture_output=True, text=True)
        if o.returncode != 0:
            print(f"V2 oracle failure save={save} days={days}"); return 1
        bsave = str(TMP_DIR / f"blood_save_{save}_{days}.sav")
        cov_path = str(COVERAGE_DIR / f"coverage_{save}_{days}.txt")
        if os.path.exists(cov_path): os.unlink(cov_path)
        benv = os.environ.copy(); benv["BLOOD_COVERAGE_PATH"] = cov_path
        br = subprocess.run([game_run, str(ROOT), save, str(days), "0", "", bsave],
                            env=benv, capture_output=True, text=True)
        if br.returncode != 0:
            msg = f"V2 blood failure save={save} days={days}: {br.stdout} {br.stderr}"
            record(save, days, "fail", cov_path, 0, msg)
            print(msg); return 1
        a = parse_state(Path(ost).read_text(errors="ignore")); b = parse_state(br.stdout)
        bad = [k for k in sorted(set(a) | set(b)) if a.get(k) != b.get(k)]
        if bad:
            msg = f"V2 STATE DIFF save={save} days={days}: " + ", ".join(bad[:8])
            record(save, days, "fail", cov_path, 0, msg)
            print(msg); return 1
        od = subprocess.run([savedump, osav], capture_output=True, text=True)
        bd = subprocess.run([savedump, bsave], capture_output=True, text=True)
        if od.returncode != 0 or bd.returncode != 0:
            msg = f"V2 savedump failure save={save} days={days}"
            record(save, days, "fail", cov_path, 0, msg)
            print(msg); return 1
        oc = chunk_lines(od.stdout); bc = chunk_lines(bd.stdout)
        if oc != bc:
            msg = f"V2 CHUNK DIFF save={save} days={days}"
            for i in range(max(len(oc), len(bc))):
                x = oc[i] if i < len(oc) else "<missing>"; y = bc[i] if i < len(bc) else "<missing>"
                if x != y:
                    msg = f"V2 CHUNK DIFF save={save} days={days} line {i}: got={y} want={x}"; break
            record(save, days, "fail", cov_path, 0, msg)
            print(msg); return 1
        record(save, days, "pass", cov_path, len(oc))
        print(f"V2 SAVE OK save={save} days={days} chunks={len(oc)} state=ok")
    return 0

if __name__ == "__main__":
    sys.exit(main())
