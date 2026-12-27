#!/usr/bin/env python3
"""T1 AST extraction: clang JSON -> compact per-file docs/ast/src/<file>.json."""
import argparse, json, os, re, shlex, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CC_JSON = ROOT / "oracle/build/compile_commands.json"
SRC_ROOT = ROOT / "oracle/openttd/src"
OUT_ROOT = ROOT / "docs/ast"
PCH = Path("/tmp/openttd_clang.pch")

def build_pch(entry):
    flags = []
    cmd = shlex.split(entry["command"])
    i = 1
    while i < len(cmd):
        x = cmd[i]
        if x == "-o": i += 2; continue
        if x == "-c": i += 1; continue
        if x in ("-O3", "-Winvalid-pch", "-Werror"): i += 1; continue
        if x == "-include": i += 2; continue
        if x.startswith("-W"): i += 1; continue
        flags.append(x); i += 1
    if flags: flags.pop()
    pchsrc = Path("/tmp/openttd_pch.cxx")
    pchsrc.write_text('#include "%s"\n#include "%s"\n' % (ROOT / "oracle/openttd/src/stdafx.h", ROOT / "oracle/openttd/src/core/format.hpp"))
    subprocess.run(["clang", "-x", "c++-header"] + flags + ["-o", str(PCH), str(pchsrc)], cwd=entry["directory"], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

def clang_flags(entry):
    cmd = shlex.split(entry["command"])
    flags = []
    i = 1
    while i < len(cmd):
        x = cmd[i]
        if x == "-o": i += 2; continue
        if x == "-c": i += 1; continue
        if x in ("-O3", "-Winvalid-pch", "-Werror"): i += 1; continue
        if x == "-include": i += 2; continue
        if x.startswith("-W"): i += 1; continue
        flags.append(x); i += 1
    src = flags.pop() if flags else entry["file"]
    return flags, src

def walk_node(node, kind, out):
    if isinstance(node, dict):
        if node.get("kind") == kind:
            out.append(node)
        for v in node.values():
            walk_node(v, kind, out)
    elif isinstance(node, list):
        for v in node:
            walk_node(v, kind, out)

def collect_calls(node):
    refs = []
    walk_node(node, "DeclRefExpr", refs)
    calls = set()
    for r in refs:
        rd = r.get("referencedDecl")
        if isinstance(rd, dict):
            if rd.get("kind") not in ("FunctionDecl", "CXXMethodDecl", "FunctionTemplateDecl"):
                continue
            name = rd.get("name")
            if name:
                calls.add(name)
    return sorted(calls)

def collect_values(node):
    vals = []
    def rec(n):
        if isinstance(n, dict):
            k = n.get("kind")
            if k in ("ConstantExpr", "IntegerLiteral", "CharacterLiteral", "CXXBoolLiteralExpr", "FloatingLiteral"):
                if "value" in n:
                    vals.append(n["value"])
            for v in n.values(): rec(v)
        elif isinstance(n, list):
            for v in n: rec(v)
    rec(node)
    return vals

def summarize_node(n):
    k = n.get("kind")
    name = n.get("name", "")
    loc = n.get("loc") or {}
    item = {"kind": k, "name": name, "file": loc.get("file"), "line": loc.get("line")}
    if k in ("CXXRecordDecl", "RecordDecl"):
        if not n.get("completeDefinition") or not name: return None
        fields = []
        for f in n.get("inner", []):
            if f.get("kind") == "FieldDecl":
                fields.append({"name": f.get("name", ""), "type": (f.get("type") or {}).get("qualType", ""), "bits": f.get("isBitfield")})
        item["tag"] = n.get("tagUsed")
        item["fields"] = fields
        bases = [b.get("type", {}).get("qualType", "") for b in n.get("bases", [])]
        if bases: item["bases"] = bases
        methods = []
        for m in n.get("inner", []):
            if m.get("kind") == "CXXMethodDecl":
                methods.append({"name": m.get("name", ""), "type": (m.get("type") or {}).get("qualType", ""), "calls": collect_calls(m)})
        if methods: item["methods"] = methods
        return item
    if k == "EnumDecl":
        if not name: return None
        consts = []
        for c in n.get("inner", []):
            if c.get("kind") == "EnumConstantDecl":
                vals = collect_values(c)
                consts.append({"name": c.get("name", ""), "value": vals[-1] if vals else None})
        item["underlying"] = (n.get("fixedUnderlyingType") or {}).get("qualType")
        item["constants"] = consts
        return item
    if k == "FunctionDecl":
        if n.get("isImplicit") or not name: return None
        item["type"] = (n.get("type") or {}).get("qualType", "")
        item["storage"] = n.get("storageClass")
        item["calls"] = collect_calls(n)
        return item
    if k == "VarDecl":
        if n.get("isImplicit") or not name: return None
        item["type"] = (n.get("type") or {}).get("qualType", "")
        item["storage"] = n.get("storageClass")
        item["constexpr"] = bool(n.get("constexpr") or n.get("isConstexpr"))
        vals = collect_values(n)
        if vals: item["values"] = vals
        return item
    if k == "NamespaceDecl":
        if not name: return None
        item["inner"] = [x for x in (summarize_node(c) for c in n.get("inner", [])) if x]
        return item
    return None

TOOL_BIN = Path("/tmp/openttd_ast_extract")

def ensure_tool():
    src = Path(__file__).resolve().parent / "ast_extract.cpp"
    if not TOOL_BIN.exists() or TOOL_BIN.stat().st_mtime < src.stat().st_mtime:
        cmd = ["clang++", "-std=c++20", "-O2", "-I/usr/lib/llvm22/include", str(src),
               "-o", str(TOOL_BIN), "-L/usr/lib/llvm22/lib", "-lclang-cpp", "-lLLVM",
               "-Wl,-rpath,/usr/lib/llvm22/lib"]
        subprocess.run(cmd, check=True)

def extract_file(entry, target_abs, rel):
    ensure_tool()
    flags, src = clang_flags(entry)
    flags = flags + ["-Wno-c++11-narrowing"]
    out_path = Path("/tmp") / ("ast_" + str(os.getpid()) + "_" + re.sub(r"[^A-Za-z0-9_.]", "_", rel) + ".json")
    cmd = [str(TOOL_BIN), src, str(out_path), rel]
    if PCH.exists():
        cmd += ["-include-pch", str(PCH)]
    cmd += flags
    r = subprocess.run(cmd, cwd=entry["directory"], stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True)
    if r.returncode != 0 or not out_path.exists():
        raise RuntimeError(f"ast_extract failed for {rel}: rc={r.returncode} {r.stderr[:400]}")
    data = json.loads(out_path.read_text())
    out_path.unlink(missing_ok=True)
    return {
        "file": data.get("file", rel),
        "types": data.get("types", []),
        "enums": data.get("enums", []),
        "constants": data.get("constants", []),
        "functions": data.get("functions", []),
    }

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--all", action="store_true")
    ap.add_argument("--files", nargs="*", default=[])
    ap.add_argument("--jobs", type=int, default=4)
    ap.add_argument("--out", default=str(OUT_ROOT))
    ap.add_argument("--root-only", action="store_true")
    args = ap.parse_args()
    cc = json.load(open(CC_JSON))
    entries = []
    for e in cc:
        f = Path(e["file"])
        try: rel = f.resolve().relative_to(SRC_ROOT.resolve())
        except Exception: continue
        if f.suffix != ".cpp": continue
        rels = "src/" + str(rel)
        if args.root_only and "/" in str(rel):
            continue
        entries.append((e, f, rels))
    if not args.all:
        want = set(args.files)
        entries = [x for x in entries if any(str(x[1].name) == w or x[2] == w or str(x[1]).endswith("/" + w) for w in want)]
    if not entries:
        print("no files selected", file=sys.stderr); return 1
    outroot = Path(args.out)
    if not PCH.exists():
        print("building clang PCH...", file=sys.stderr)
        build_pch(entries[0][0])
    def work(x):
        e, f, rel = x
        t = time.time()
        data = extract_file(e, f, rel)
        p = outroot / (rel + ".json")
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(json.dumps(data, indent=2, sort_keys=True) + "\n")
        return rel, time.time() - t, len(data["types"]), len(data["enums"]), len(data["constants"]), len(data["functions"])
    print("extracting", len(entries), "files with", args.jobs, "jobs", file=sys.stderr)
    with ThreadPoolExecutor(max_workers=args.jobs) as ex:
        futs = [ex.submit(work, x) for x in entries]
        done = 0
        for fut in as_completed(futs):
            try:
                rel, dt, nt, ne, nc, nf = fut.result()
                done += 1
                if done % 10 == 0 or done == len(entries):
                    print(f"[{done}/{len(entries)}] {rel} {dt:.1f}s types={nt} enums={ne} consts={nc} fns={nf}", file=sys.stderr)
            except Exception as ex:
                print("ERROR", ex, file=sys.stderr)
    return 0

if __name__ == "__main__":
    sys.exit(main())
