#!/usr/bin/env python3
"""D1 landscape viewport pixel parity verifier (clear ground/fields, slopes, roads, water, trees, houses)."""
import os, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]

def main():
    env = os.environ.copy()
    env["PATH"] = str(ROOT / "vendor/blood") + ":" + env.get("PATH", "")
    b = subprocess.run(["blood", "build", "d1_verify.main", "-o", "/tmp/d1_verify"],
                       cwd=ROOT, env=env, capture_output=True, text=True)
    if b.returncode != 0:
        print(b.stdout + b.stderr, file=sys.stderr); return 1
    for tag, tx, ty in [("CLEAR", 84, 12), ("SLOPE", 51, 12), ("WATER", 5, 5), ("TREE", 105, 33), ("TREE4", 46, 16), ("FOREST", 69, 25), ("HOUSE", 110, 45), ("HOUSE2", 56, 43), ("GENHOUSE", 34, 106), ("ROAD", 53, 14), ("ROAD2", 58, 37), ("FIELD", 47, 67), ("FENCE1", 43, 65), ("FENCE2", 42, 67), ("FENCE3", 46, 65), ("FENCE4", 39, 64), ("FIELDSLOPE", 49, 80)]:
        script = Path("/tmp/d1_verify.script")
        script.write_text(f"load-raw oracle/saves/flat.sav\n"
                          f"render-viewport /tmp/d1_oracle.idx 16 16 {tx} {ty} 2 0\nquit\n")
        oenv = os.environ.copy()
        oenv.update({"OTTD_ORACLE": "1", "OTTD_ORACLE_SCRIPT": str(script),
                     "OTTD_ORACLE_RES": "640x480", "HOME": str(ROOT / "oracle/home")})
        o = subprocess.run([str(ROOT / "oracle/build/openttd"), "-v", "oracle", "-s", "null", "-m", "null",
                            "-b", "8bpp-simple", "-I", "OpenGFX", "-g", str(ROOT / "oracle/saves/flat.sav")],
                           cwd=ROOT, env=oenv, capture_output=True, text=True)
        if o.returncode != 0:
            print(f"D1 {tag} VIEW FAIL oracle"); return 1
        br = subprocess.run(["/tmp/d1_verify", "/tmp/d1_blood.idx", str(tx), str(ty)], capture_output=True, text=True)
        if br.returncode != 0:
            print(f"D1 {tag} VIEW FAIL blood rc={br.returncode}"); return 1
        a = Path("/tmp/d1_oracle.idx").read_bytes(); c = Path("/tmp/d1_blood.idx").read_bytes()
        if a != c:
            print(f"D1 {tag} VIEW PIXEL DIFF"); return 1
        print(f"D1 {tag} VIEW OK view=16x16@{tx},{ty} zoom=2 pixels=256")
    return 0

if __name__ == "__main__":
    sys.exit(main())
