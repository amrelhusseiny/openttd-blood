#!/usr/bin/env python3
"""Rewrite all corpus OTTX saves with the Blood writer and verify that the
oracle can load each OTTN result with a byte-identical map dump."""
import os, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
SAVES = ["temperate", "arctic", "tropic", "toyland", "steep", "town_industry",
         "flat", "rail", "road", "ship", "aircraft"]

def main():
    env = os.environ.copy()
    env["PATH"] = str(ROOT / "vendor/blood") + ":" + env.get("PATH", "")
    b = subprocess.run(["blood", "build", "save_rewrite.main", "-o", "/tmp/save_rewrite"],
                       cwd=ROOT, env=env, capture_output=True, text=True)
    if b.returncode != 0:
        print(b.stdout + b.stderr, file=sys.stderr); return 1
    ok = 0
    for name in SAVES:
        src = ROOT / "oracle/saves" / f"{name}.sav"
        dst = Path(f"/tmp/{name}_ottn.sav")
        r = subprocess.run(["/tmp/save_rewrite", str(src), str(dst)], capture_output=True, text=True)
        if r.returncode != 0:
            print(f"FAIL rewrite {name}: {r.stdout}{r.stderr}"); continue
        script = Path(f"/tmp/{name}_ottn.script")
        mapout = Path(f"/tmp/{name}_ottn.map")
        script.write_text(f"load-raw {dst}\ndump-map {mapout}\nquit\n")
        oenv = os.environ.copy()
        oenv.update({"OTTD_ORACLE": "1", "OTTD_ORACLE_SCRIPT": str(script),
                     "OTTD_ORACLE_RES": "640x480", "HOME": str(ROOT / "oracle/home")})
        o = subprocess.run([str(ROOT / "oracle/build/openttd"), "-v", "oracle", "-s", "null",
                            "-m", "null", "-b", "8bpp-simple", "-I", "OpenGFX", "-g", str(src)],
                           cwd=ROOT, env=oenv, capture_output=True, text=True)
        want = (ROOT / "oracle/saves" / f"{name}.map").read_bytes()
        got = mapout.read_bytes() if mapout.exists() else b""
        if o.returncode == 0 and got == want:
            ok += 1
            print(f"OTTN MAP OK {name} {dst.stat().st_size} {r.stdout.strip()}")
        else:
            print(f"OTTN MAP FAIL {name} rc={o.returncode} {len(got)}/{len(want)}")
    print(f"save-rewrite verified: {ok}/{len(SAVES)}")
    return 0 if ok == len(SAVES) else 1

if __name__ == "__main__":
    sys.exit(main())
