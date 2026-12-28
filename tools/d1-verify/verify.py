#!/usr/bin/env python3
"""D1/D3 landscape viewport pixel parity verifier (clear ground/fields, slopes, roads, water, trees, houses; zoom levels 0-5)."""
import os, shutil, subprocess, sys, tempfile
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
TMP_DIR = Path(tempfile.mkdtemp(prefix="d1_verify_"))

BASE_CASES = [
    ("CLEAR", 84, 12), ("SLOPE", 51, 12), ("WATER", 5, 5), ("TREE", 105, 33),
    ("TREE4", 46, 16), ("FOREST", 69, 25), ("HOUSE", 110, 45), ("HOUSE2", 56, 43),
    ("GENHOUSE", 34, 106), ("ROAD", 53, 14), ("ROAD2", 58, 37), ("FIELD", 47, 67),
    ("FENCE1", 43, 65), ("FENCE2", 42, 67), ("FENCE3", 46, 65), ("FENCE4", 39, 64),
    ("FIELDSLOPE", 49, 80), ("ROAD_LIGHTS", 17, 51),
]
# Views whose visible tile footprint contains only supported tile variants at each zoom.
ZOOM3_CASES = [
    ("CLEAR", 84, 12), ("SLOPE", 51, 12), ("WATER", 5, 5), ("TREE", 105, 33),
    ("TREE4", 46, 16), ("FOREST", 69, 25), ("HOUSE", 110, 45), ("HOUSE2", 56, 43),
    ("GENHOUSE", 34, 106), ("ROAD3", 58, 37), ("ROAD2", 58, 37), ("FIELD", 47, 67),
    ("FENCE1", 43, 65), ("FENCE2", 42, 67), ("FENCE3", 46, 65), ("FENCE4", 39, 64),
    ("FIELDSLOPE", 49, 80), ("ROAD_LIGHTS", 17, 51),
]
ZOOM4_CASES = [
    ("CLEAR4", 79, 16), ("SLOPE4", 71, 19), ("WATER4", 8, 8), ("TREE4Z", 75, 17),
    ("ROUGH4", 25, 19), ("ROCK4", 73, 23), ("FIELD4", 32, 62), ("FENCE4Z", 31, 61),
    ("HOUSE4", 57, 18), ("ROAD4", 16, 57), ("TOWN4", 58, 37),
]
CLIMATE_CASES = [
    ("ARCTIC_SNOW0", "arctic", 2, 28), ("ARCTIC_SNOW1", "arctic", 1, 30),
    ("TROPIC_DESERT1", "tropic", 24, 20), ("TROPIC_DESERT3", "tropic", 75, 19),
    ("TOYLAND_GRASS", "toyland", 77, 11), ("TOYLAND_COAST", "toyland", 88, 10),
    ("ARCTIC_TREE0", "arctic", 85, 13), ("ARCTIC_TREE1", "arctic", 77, 14),
    ("ARCTIC_TREE2", "arctic", 49, 16), ("TROPIC_TREE", "tropic", 89, 11),
    ("TOYLAND_TREE", "toyland", 89, 12),
]
ZOOM5_CASES = [
    ("CLEAR5", 96, 17), ("SLOPE5", 72, 21), ("WATER5", 8, 8), ("TREE5", 100, 17),
    ("ROUGH5", 18, 23), ("ROCK5", 73, 23), ("FIELD5", 32, 62), ("FENCE5", 31, 61),
    ("HOUSE5", 57, 18), ("TOWN5", 59, 37), ("TOWN5B", 57, 40), ("ROAD5", 58, 37),
]

def run_case(exe, tag, tx, ty, zoom, save="flat"):
    script = TMP_DIR / "d1_verify.script"
    oracle_idx = TMP_DIR / "d1_oracle.idx"
    blood_idx = TMP_DIR / "d1_blood.idx"
    script.write_text(f"load-raw oracle/saves/{save}.sav\n"
                      f"render-viewport {oracle_idx} 16 16 {tx} {ty} {zoom} 0\nquit\n")
    oenv = os.environ.copy()
    oenv.update({"OTTD_ORACLE": "1", "OTTD_ORACLE_SCRIPT": str(script),
                 "OTTD_ORACLE_RES": "640x480", "HOME": str(ROOT / "oracle/home")})
    o = subprocess.run([str(ROOT / "oracle/build/openttd"), "-v", "oracle", "-s", "null", "-m", "null",
                        "-b", "8bpp-simple", "-I", "OpenGFX", "-g", str(ROOT / f"oracle/saves/{save}.sav")],
                       cwd=ROOT, env=oenv, capture_output=True, text=True)
    if o.returncode != 0:
        print(f"D1 {tag} VIEW FAIL oracle"); return False
    br = subprocess.run([exe, str(blood_idx), str(tx), str(ty), str(zoom), "16", "16", save], capture_output=True, text=True)
    if br.returncode != 0:
        print(f"D1 {tag} VIEW FAIL blood rc={br.returncode}"); return False
    a = oracle_idx.read_bytes(); c = blood_idx.read_bytes()
    if a != c:
        print(f"D1 {tag} VIEW PIXEL DIFF zoom={zoom}"); return False
    print(f"D1 {tag} VIEW OK save={save} view=16x16@{tx},{ty} zoom={zoom} pixels=256")
    return True

def main():
    env = os.environ.copy()
    env["PATH"] = str(ROOT / "vendor/blood") + ":" + env.get("PATH", "")
    exe = str(TMP_DIR / "d1_verify")
    try:
        b = subprocess.run(["blood", "build", "d1_verify.main", "-o", exe],
                           cwd=ROOT, env=env, capture_output=True, text=True)
        if b.returncode != 0:
            print(b.stdout + b.stderr, file=sys.stderr); return 1
        groups = []
        for z in (0, 1, 2):
            groups.append((z, BASE_CASES))
        groups.append((3, ZOOM3_CASES))
        groups.append((4, ZOOM4_CASES))
        groups.append((5, ZOOM5_CASES))
        for z, cases in groups:
            for tag, tx, ty in cases:
                if not run_case(exe, tag, tx, ty, z):
                    return 1
        for tag, save, tx, ty in CLIMATE_CASES:
            if not run_case(exe, tag, tx, ty, 2, save):
                return 1
        return 0
    finally:
        shutil.rmtree(TMP_DIR, ignore_errors=True)

if __name__ == "__main__":
    sys.exit(main())
