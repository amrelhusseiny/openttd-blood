#!/usr/bin/env python3
"""V1 function differential runner. Builds a C++ harness linked against the
oracle object files and the Blood counterpart, compares outputs byte-for-byte."""
import json, os, shlex, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools/cpp-ast"))
import extract

def flags_for(src_suffix):
    cc = json.load(open(ROOT / "oracle/build/compile_commands.json"))
    e = next(e for e in cc if e["file"].endswith(src_suffix))
    flags, src = extract.clang_flags(e)
    flags = [f for f in flags if not f.startswith("-W") and f not in (
        "-fno-strict-enums", "-fno-strict-overflow", "-finput-charset=utf-8", "-D_FORTIFY_SOURCE=2")]
    return flags, e

def run(cmd, **kw):
    return subprocess.run(cmd, cwd=kw.pop("cwd", ROOT), capture_output=True, text=True, **kw)

def main():
    env = os.environ.copy()
    env["PATH"] = str(ROOT / "vendor/blood") + ":" + env.get("PATH", "")
    b = run(["blood", "build", "fndiff.main", "-o", "/tmp/fndiff_blood"], env=env)
    if b.returncode != 0:
        print(b.stdout + b.stderr, file=sys.stderr); return 1
    flags, entry = flags_for("/core/random_func.cpp")
    obj = ROOT / "oracle/build/CMakeFiles/openttd_lib.dir/src/core/random_func.cpp.o"
    c = run(["clang++", "-std=c++20", "-O2", f"-I{ROOT}/oracle/openttd/src"] + flags +
            [str(ROOT / "tools/fndiff/rng.cpp"), str(obj), "-lfmt", "-o", "/tmp/fndiff_rng"],
            cwd=entry["directory"])
    if c.returncode != 0:
        print(c.stdout + c.stderr, file=sys.stderr); return 1
    cpp_out = run(["/tmp/fndiff_rng"]).stdout
    blood_out = run(["/tmp/fndiff_blood", "rng"]).stdout
    if cpp_out != blood_out:
        print("FNDIFF FAIL rng")
        print("C++:\n" + cpp_out)
        print("Blood:\n" + blood_out)
        return 1
    print(f"FNDIFF OK case=rng lines={len(cpp_out.splitlines())}")
    return 0

if __name__ == "__main__":
    sys.exit(main())
