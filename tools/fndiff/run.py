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
    # Date/calendar case: link timer_game_common.cpp.o (header templates).
    dflags, dentry = flags_for("/timer/timer_game_common.cpp")
    dobj = ROOT / "oracle/build/CMakeFiles/openttd_lib.dir/src/timer/timer_game_common.cpp.o"
    dobj2 = ROOT / "oracle/build/CMakeFiles/openttd_lib.dir/src/timer/timer_game_calendar.cpp.o"
    c2 = run(["clang++", "-std=c++20", "-O2", "-ffunction-sections", "-fdata-sections", "-Wl,--gc-sections", f"-I{ROOT}/oracle/openttd/src"] + dflags +
             [str(ROOT / "tools/fndiff/date.cpp"), str(dobj), str(dobj2), "-lfmt", "-o", "/tmp/fndiff_date"],
             cwd=dentry["directory"])
    if c2.returncode != 0:
        print(c2.stdout + c2.stderr, file=sys.stderr); return 1
    cpp_d = run(["/tmp/fndiff_date"]).stdout
    blood_d = run(["/tmp/fndiff_blood", "date"]).stdout
    if cpp_d != blood_d:
        print("FNDIFF FAIL date")
        a = cpp_d.splitlines(); b = blood_d.splitlines()
        for i in range(min(len(a), len(b))):
            if a[i] != b[i]:
                print(f"line {i}: C++ {a[i]} Blood {b[i]}"); break
        return 1
    print(f"FNDIFF OK case=date lines={len(cpp_d.splitlines())}")
    mflags, mentry = flags_for("/core/math_func.cpp")
    mobj = ROOT / "oracle/build/CMakeFiles/openttd_lib.dir/src/core/math_func.cpp.o"
    c3 = run(["clang++", "-std=c++20", "-O2", f"-I{ROOT}/oracle/openttd/src"] + mflags +
             [str(ROOT / "tools/fndiff/math.cpp"), str(mobj), "-lfmt", "-o", "/tmp/fndiff_math"],
             cwd=mentry["directory"])
    if c3.returncode != 0:
        print(c3.stdout + c3.stderr, file=sys.stderr); return 1
    cpp_m = run(["/tmp/fndiff_math"]).stdout
    blood_m = run(["/tmp/fndiff_blood", "math"]).stdout
    if cpp_m != blood_m:
        print("FNDIFF FAIL math")
        a = cpp_m.splitlines(); b = blood_m.splitlines()
        for i in range(min(len(a), len(b))):
            if a[i] != b[i]:
                print(f"line {i}: C++ {a[i]} Blood {b[i]}"); break
        return 1
    print(f"FNDIFF OK case=math lines={len(cpp_m.splitlines())}")
    gflags, gentry = flags_for("/core/geometry_func.cpp")
    gobj = ROOT / "oracle/build/CMakeFiles/openttd_lib.dir/src/core/geometry_func.cpp.o"
    c4 = run(["clang++", "-std=c++20", "-O2", f"-I{ROOT}/oracle/openttd/src"] + gflags +
             [str(ROOT / "tools/fndiff/geometry.cpp"), str(gobj), "-lfmt", "-o", "/tmp/fndiff_geometry"],
             cwd=gentry["directory"])
    if c4.returncode != 0:
        print(c4.stdout + c4.stderr, file=sys.stderr); return 1
    cpp_g = run(["/tmp/fndiff_geometry"]).stdout
    blood_g = run(["/tmp/fndiff_blood", "geometry"]).stdout
    if cpp_g != blood_g:
        print("FNDIFF FAIL geometry")
        a = cpp_g.splitlines(); b = blood_g.splitlines()
        for i in range(min(len(a), len(b))):
            if a[i] != b[i]:
                print(f"line {i}: C++ {a[i]} Blood {b[i]}"); break
        return 1
    print(f"FNDIFF OK case=geometry lines={len(cpp_g.splitlines())}")
    uflags, uentry = flags_for("/core/utf8.cpp")
    uobj = ROOT / "oracle/build/CMakeFiles/openttd_lib.dir/src/core/utf8.cpp.o"
    c5 = run(["clang++", "-std=c++20", "-O2", f"-I{ROOT}/oracle/openttd/src"] + uflags +
             [str(ROOT / "tools/fndiff/utf8.cpp"), str(uobj), "-lfmt", "-o", "/tmp/fndiff_utf8"],
             cwd=uentry["directory"])
    if c5.returncode != 0:
        print(c5.stdout + c5.stderr, file=sys.stderr); return 1
    cpp_u = run(["/tmp/fndiff_utf8"]).stdout
    blood_u = run(["/tmp/fndiff_blood", "utf8"]).stdout
    if cpp_u != blood_u:
        print("FNDIFF FAIL utf8")
        a = cpp_u.splitlines(); b = blood_u.splitlines()
        for i in range(min(len(a), len(b))):
            if a[i] != b[i]:
                print(f"line {i}: C++ {a[i]} Blood {b[i]}"); break
        return 1
    print(f"FNDIFF OK case=utf8 lines={len(cpp_u.splitlines())}")
    hflags, hentry = flags_for("/misc/history.cpp")
    hobj = ROOT / "oracle/build/CMakeFiles/openttd_lib.dir/src/misc/history.cpp.o"
    c6 = run(["clang++", "-std=c++20", "-O2", f"-I{ROOT}/oracle/openttd/src"] + hflags +
             [str(ROOT / "tools/fndiff/history.cpp"), str(hobj), "-lfmt", "-o", "/tmp/fndiff_history"],
             cwd=hentry["directory"])
    if c6.returncode != 0:
        print(c6.stdout + c6.stderr, file=sys.stderr); return 1
    cpp_h = run(["/tmp/fndiff_history"]).stdout
    blood_h = run(["/tmp/fndiff_blood", "history"]).stdout
    if cpp_h != blood_h:
        print("FNDIFF FAIL history")
        a = cpp_h.splitlines(); b = blood_h.splitlines()
        for i in range(min(len(a), len(b))):
            if a[i] != b[i]:
                print(f"line {i}: C++ {a[i]} Blood {b[i]}"); break
        return 1
    print(f"FNDIFF OK case=history lines={len(cpp_h.splitlines())}")
    oflags, oentry = flags_for("/command.cpp")
    c7 = run(["clang++", "-std=c++20", "-O2", f"-I{ROOT}/oracle/openttd/src"] + oflags +
             [str(ROOT / "tools/fndiff/overflowsafe.cpp"), "-o", "/tmp/fndiff_overflowsafe"],
             cwd=oentry["directory"])
    if c7.returncode != 0:
        print(c7.stdout + c7.stderr, file=sys.stderr); return 1
    cpp_o = run(["/tmp/fndiff_overflowsafe"]).stdout
    blood_o = run(["/tmp/fndiff_blood", "overflowsafe"]).stdout
    if cpp_o != blood_o:
        print("FNDIFF FAIL overflowsafe")
        a = cpp_o.splitlines(); b = blood_o.splitlines()
        for i in range(min(len(a), len(b))):
            if a[i] != b[i]:
                print(f"line {i}: C++ {a[i]} Blood {b[i]}"); break
        return 1
    print(f"FNDIFF OK case=overflowsafe lines={len(cpp_o.splitlines())}")
    sflags, sentry = flags_for("/core/string_consumer.cpp")
    sobj = ROOT / "oracle/build/CMakeFiles/openttd_lib.dir/src/core/string_consumer.cpp.o"
    c8 = run(["clang++", "-std=c++20", "-O2", f"-I{ROOT}/oracle/openttd/src"] + sflags +
             [str(ROOT / "tools/fndiff/string_consumer.cpp"), str(sobj), str(uobj), "-lfmt", "-o", "/tmp/fndiff_string_consumer"],
             cwd=sentry["directory"])
    if c8.returncode != 0:
        print(c8.stdout + c8.stderr, file=sys.stderr); return 1
    cpp_s = run(["/tmp/fndiff_string_consumer"]).stdout
    blood_s = run(["/tmp/fndiff_blood", "string_consumer"]).stdout
    if cpp_s != blood_s:
        print("FNDIFF FAIL string_consumer")
        a = cpp_s.splitlines(); b = blood_s.splitlines()
        for i in range(max(len(a), len(b))):
            x = a[i] if i < len(a) else "<missing>"
            y = b[i] if i < len(b) else "<missing>"
            if x != y:
                print(f"line {i}: C++ {x} Blood {y}"); break
        return 1
    print(f"FNDIFF OK case=string_consumer lines={len(cpp_s.splitlines())}")
    return 0

if __name__ == "__main__":
    sys.exit(main())
