#!/usr/bin/env python3
"""Build an instrumented game-run binary that records executed `// port of:` Blood functions.

Blood emits LLVM IR shards; this script injects a call to the C function
`blood_cov_hit(id)` at the entry of every Blood function whose `blood map`
outline carries a `port of:` doc comment. The C destructor writes
`<count> <blood_file>::<function>` lines to `$BLOOD_COVERAGE_PATH`.
"""
import json, os, re, shutil, subprocess, sys, tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BLOOD = str(ROOT / "vendor/blood/blood")

def blood_env():
    env = os.environ.copy()
    env["PATH"] = str(ROOT / "vendor/blood") + ":" + env.get("PATH", "")
    return env

def ported_functions(root=ROOT):
    root = Path(root)
    files = sorted(str(p.relative_to(root)) for p in (root / "engine").glob("*.blood"))
    files += sorted(str(p.relative_to(root)) for p in (root / "saveload").glob("*.blood"))
    r = subprocess.run([BLOOD, "map"] + files + ["--json"], cwd=root, env=blood_env(),
                       capture_output=True, text=True)
    if r.returncode != 0:
        raise RuntimeError(r.stdout + r.stderr)
    data = json.loads(r.stdout)
    out = []
    seen = set()
    for d in data:
        if d.get("kind") != "fn":
            continue
        doc = d.get("doc", "")
        if "port of:" not in doc:
            continue
        name = d["name"]
        key = (d["file"], name)
        if key in seen:
            continue
        seen.add(key)
        out.append({"file": d["file"], "name": name, "doc": doc})
    out.sort(key=lambda x: (x["file"], x["name"]))
    for i, x in enumerate(out):
        x["id"] = i
    return out

def _insert_after_allocas(lines, idx, call_line):
    j = idx + 1
    last = idx
    while j < len(lines):
        s = lines[j]
        if s.rstrip().endswith(":") or " = alloca " in s or " = alloca(" in s or s.startswith("  alloca "):
            last = j
            j += 1
            continue
        break
    lines.insert(last + 1, call_line)

def build(out_path, root=ROOT):
    root = Path(root)
    out_path = Path(out_path)
    ir_dir = Path(tempfile.mkdtemp(prefix="openttd-blood-coverage-ir-"))
    r = subprocess.run([BLOOD, "build", "game_run.main", "-o", str(ir_dir), "--emit", "ir"],
                       cwd=root, env=blood_env(), capture_output=True, text=True)
    if r.returncode != 0:
        print(r.stdout + r.stderr, file=sys.stderr)
        return 1
    funcs = ported_functions(root)
    # map IR symbol prefix -> function entry
    by_prefix = {}
    for f in funcs:
        pkg = f["name"].split(".", 1)[0]
        short = f["name"][len(pkg) + 1:]
        prefix = f"@blood${pkg}_{pkg}.{short}$"
        by_prefix[prefix] = f
    insertions = {}
    matched = set()
    for ll in sorted(ir_dir.glob("*.ll")):
        lines = ll.read_text().splitlines(keepends=True)
        changed = False
        # find define lines; apply bottom-up
        hits = []
        for i, line in enumerate(lines):
            if not line.startswith("define "):
                continue
            for prefix, f in by_prefix.items():
                if prefix in line:
                    hits.append((i, f))
                    matched.add((f["file"], f["name"]))
                    break
        for i, f in sorted(hits, key=lambda x: -x[0]):
            call = f"  call void @blood_cov_hit(i32 {f['id']})\n"
            _insert_after_allocas(lines, i, call)
            changed = True
        if changed:
            di = next((k for k, l in enumerate(lines) if l.startswith("define ")), 0)
            lines.insert(di, "declare void @blood_cov_hit(i32)\n")
            ll.write_text("".join(lines))
            insertions[ll.name] = len(hits)
    # generate C runtime with names table
    cov_c = ir_dir / "coverage.c"
    names = [f'{f["file"]}::{f["name"].split(".",1)[1]}' for f in funcs]
    def cstr(s):
        return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'
    arr = ",\n    ".join(cstr(n) for n in names) if names else '""'
    cov_c.write_text(f'''#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#define BLOOD_COV_N {len(names) if names else 1}
static uint64_t blood_cov_counts[BLOOD_COV_N];
static const char *const blood_cov_names[BLOOD_COV_N] = {{
    {arr}
}};
void blood_cov_hit(uint32_t id) {{
    if (id < BLOOD_COV_N) blood_cov_counts[id]++;
}}
__attribute__((destructor)) static void blood_cov_dump(void) {{
    const char *p = getenv("BLOOD_COVERAGE_PATH");
    if (!p || !*p) return;
    FILE *f = fopen(p, "w");
    if (!f) return;
    for (uint32_t i = 0; i < BLOOD_COV_N; i++) {{
        if (blood_cov_counts[i] != 0) fprintf(f, "%llu %s\\n", (unsigned long long)blood_cov_counts[i], blood_cov_names[i]);
    }}
    fclose(f);
}}
''')
    manifest = ir_dir / "MANIFEST.txt"
    with manifest.open("a") as f:
        f.write(f"native-cflags: -O2 -std=c11\n")
        f.write(f"native-src: {cov_c} 1\n")
    env = blood_env()
    env.setdefault("JOBS", str(os.cpu_count() or 4))
    r = subprocess.run(["sh", str(ir_dir / "bootstrap.sh")], cwd=ir_dir, env=env,
                       capture_output=True, text=True)
    if r.returncode != 0:
        print(r.stdout + r.stderr, file=sys.stderr)
        return 1
    out_path.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(ir_dir / "blood0", out_path)
    out_path.chmod(0o755)
    shutil.rmtree(ir_dir, ignore_errors=True)
    print(f"COVERAGE BUILD functions={len(funcs)} matched={len(matched)} shards={len(insertions)} out={out_path}")
    return 0

if __name__ == "__main__":
    sys.exit(build(sys.argv[1] if len(sys.argv) > 1 else "/tmp/game_run"))
