#!/usr/bin/env python3
"""V2 savegame parity audit (docs/adr/0003).

For every non-vehicle corpus save at 1 day:
  1. Lists the chunks the oracle changes between the input save and its 1-day save.
  2. Lists every changed field path and checks it is covered by a runtime
     serialization path in tools/game-run/main.blood + saveload/writer_sl.blood.
  3. Runs a negative perturbation test per changed chunk (V2_AUDIT_PERTURB=<tag>)
     and requires tools/game-run/verify_save.py to FAIL.
Also validates the oracle raw hash line and reports driver-only frame/irng lines.
"""
import os, re, shutil, subprocess, sys, tempfile, lzma
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools/savedump"))
sys.path.insert(0, str(ROOT / "tools"))
import verify as V
import state_dump

SAVES = ["temperate", "arctic", "flat", "steep", "town_industry", "toyland", "tropic"]
MAP_TAGS = ["MAPT", "MAPH", "MAPO", "MAP2", "M3LO", "M3HI", "MAP5", "MAPE", "MAP7", "MAP8"]

# Fields patched in saveload/writer_sl.blood::patch_table_chunk call sites in
# tools/game-run/main.blood::write_blood_save. Any changed field must match.
DATE_FIELDS = {
    "date", "date_fract", "tick_counter", "economy_date", "economy_date_fract",
    "days_since_last_month", "cur_tileloop_tile", "next_disaster_start",
    "random_state[0]", "random_state[1]", "company_tick_counter",
    "competitors_interval_elapsed", "trees_tick_counter",
}

def allowed_field(tag, path):
    if tag == "DATE":
        return path in DATE_FIELDS
    if tag == "ECMY":
        return path == "industry_daily_change_counter"
    if tag == "INDY":
        return (path == "counter" or
                re.fullmatch(r"produced\[\d+\]\.waiting", path) or
                re.fullmatch(r"produced\[\d+\]\.history\[0\]\.(production|transported)", path))
    if tag == "CITY":
        return bool(re.fullmatch(r"supplied\[\d+\]\.history\[0\]\.production", path))
    if tag == "ANIT":
        return path == "tiles"
    return False

def raw_chunks(path):
    b = Path(path).read_bytes()
    raw = b[8:] if b[:4] == b"OTTN" else lzma.decompress(b[8:])
    pos = 0
    out = {}
    while pos + 4 <= len(raw):
        if raw[pos:pos + 4] == b"\0\0\0\0":
            break
        tag = raw[pos:pos + 4].decode("latin1")
        start = pos
        pos += 4
        m = raw[pos]
        pos += 1
        typ = m & 0xf
        if typ == 0:
            ln = (raw[pos] << 16) | ((m >> 4) << 24) | (raw[pos + 1] << 8) | raw[pos + 2]
            pos += 3
            out[tag] = (typ, raw[start:pos + ln])
            pos += ln
        elif typ in (3, 4):
            hend, _groups = V._parse_header(raw, pos)
            p = hend
            while True:
                ol, p = V._gamma(raw, p)
                if ol == 0:
                    break
                p += ol - 1
            out[tag] = (typ, raw[start:p])
            pos = p
        else:
            p = pos
            while True:
                ln, p = V._gamma(raw, p)
                if ln == 0:
                    break
                p += ln - 1
            out[tag] = (typ, raw[start:p])
            pos = p
        if tag == "SRND":
            break
    return out

def chunk_fields(chunk):
    typ, data = chunk
    if typ not in (3, 4):
        return None
    hend, groups = V._parse_header(data, 5)
    p = hend
    recs = []
    seq = 0
    while True:
        ol, p = V._gamma(data, p)
        if ol == 0:
            break
        oe = p + ol - 1
        body = p
        idx = seq
        if typ == 4:
            idx, p = V._gamma(data, p)
            body = p
        vals = {}
        def walk(gi, pos, prefix):
            q = pos
            for st, key in groups[gi][2]:
                low = st & 0xf
                has_len = (st & 0x10) != 0
                path = prefix + key
                if low == 10:
                    sl, q = V._gamma(data, q)
                    vals[path] = data[q:q + sl]
                    q += sl
                elif low == 11:
                    cnt, q = V._gamma(data, q)
                    ci = V._find_group(groups, gi, key)
                    for k in range(cnt):
                        q = walk(ci, q, path + f"[{k}].")
                elif has_len:
                    cl, q = V._gamma(data, q)
                    sz = V._field_size(low)
                    vals[path] = data[q:q + cl * sz]
                    q += cl * sz
                else:
                    sz = V._field_size(low)
                    vals[path] = data[q:q + sz]
                    q += sz
            return q
        walk(0, body, "")
        recs.append((idx, vals))
        p = oe
        seq += 1
    return recs

def run_oracle(save):
    oracle = ROOT / "oracle/build/openttd"
    oenv = os.environ.copy()
    oenv.update({"OTTD_ORACLE": "1", "OTTD_ORACLE_RES": "640x480",
                 "HOME": str(ROOT / "oracle/home")})
    osav = f"/tmp/v2audit_oracle_{save}_1.sav"
    ost = f"/tmp/v2audit_oracle_{save}_1.state"
    script = f"/tmp/v2audit_oracle_{save}_1.txt"
    Path(script).write_text(f"run-days 1\ndump-state {ost}\nsave {osav}\nquit\n")
    oenv["OTTD_ORACLE_SCRIPT"] = script
    r = subprocess.run([str(oracle), "-v", "oracle", "-s", "null", "-m", "null",
                        "-b", "8bpp-simple", "-I", "OpenGFX", "-g",
                        str(ROOT / "oracle/saves" / f"{save}.sav")],
                       cwd=ROOT, env=oenv, capture_output=True, text=True)
    if r.returncode != 0:
        raise RuntimeError(f"oracle failure save={save}")
    return osav, ost

def audit_save(save):
    osav, ost = run_oracle(save)
    cin = raw_chunks(ROOT / "oracle/saves" / f"{save}.sav")
    cout = raw_chunks(osav)
    changed = []
    for tag in cin:
        if tag not in cout:
            raise RuntimeError(f"{save}: chunk {tag} removed")
        if cin[tag][1] != cout[tag][1]:
            changed.append(tag)
    for tag in cout:
        if tag not in cin:
            raise RuntimeError(f"{save}: chunk {tag} added")
    for tag in changed:
        if tag in MAP_TAGS or tag in ("PLYR", "GLOG", "VEHS"):
            continue
        if tag not in ("DATE", "ECMY", "INDY", "CITY", "ANIT"):
            raise RuntimeError(f"{save}: changed chunk {tag} has no runtime writer")
        fin = chunk_fields(cin[tag])
        fout = chunk_fields(cout[tag])
        if len(fin) != len(fout):
            if tag == "GLOG":
                continue
            raise RuntimeError(f"{save}: {tag} record count changed {len(fin)}->{len(fout)}")
        for (i1, a), (i2, b) in zip(fin, fout):
            for path in sorted(set(a) | set(b)):
                if a.get(path) != b.get(path):
                    if not allowed_field(tag, path):
                        raise RuntimeError(f"{save}: {tag} changed unpatched field {path}")
    # GLOG existing records must be preserved; only appended records are allowed.
    if "GLOG" in changed:
        fin = chunk_fields(cin["GLOG"])
        fout = chunk_fields(cout["GLOG"])
        if fout[:len(fin)] != fin:
            raise RuntimeError(f"{save}: GLOG existing records changed")
    # PLYR writer rebuilds company records from runtime Company state.
    if "PLYR" in changed:
        fin = chunk_fields(cin["PLYR"])
        fout = chunk_fields(cout["PLYR"])
        if fin != fout[:len(fin)]:
            raise RuntimeError(f"{save}: PLYR existing records changed")
    # Validate the oracle raw hash line and report driver-only lines.
    st_bytes = Path(ost).read_bytes()
    try:
        lines = {"hash": state_dump.validate_hash(st_bytes, source=f"oracle {save}")}
    except ValueError as e:
        raise RuntimeError(f"{save}: invalid oracle state hash: {e}")
    st = st_bytes.decode("utf-8", errors="replace")
    for ln in st.splitlines():
        p = ln.split()
        if p and p[0] in ("frame", "irng"):
            lines[p[0]] = " ".join(p[1:])
    ir = lines.get("irng", "").split()
    if len(ir) == 2 and ir[0] != ir[1]:
        raise RuntimeError(f"{save}: oracle irng state differs from itself")
    return changed, lines

def main():
    changed_union = set()
    report = []
    skipped = []
    for save in SAVES:
        changed, lines = audit_save(save)
        changed_union.update(changed)
        report.append(f"AUDIT {save} changed={len(changed)}: {','.join(changed)}")
        skipped.append(f"AUDIT-LINES {save} frame={lines.get('frame')} irng={lines.get('irng')} hash={lines.get('hash')} (validated)")
    for line in report:
        print(line)
    print(f"AUDIT changed chunk union: {','.join(sorted(changed_union))}")
    print(f"AUDIT changed chunks per save verified runtime-serialized saves={len(SAVES)} union={len(changed_union)}")
    for line in skipped:
        print(line)
    env = os.environ.copy()
    env["PATH"] = str(ROOT / "vendor/blood") + ":" + env.get("PATH", "")
    audit_tmp = Path(tempfile.mkdtemp(prefix="v2_audit_"))
    try:
        for tag in sorted(changed_union):
            e = env.copy()
            e["V2_AUDIT_PERTURB"] = tag
            e["V2_RESULTS_PATH"] = str(audit_tmp / f"results_{tag}.jsonl")
            e["V2_COVERAGE_DIR"] = str(audit_tmp / "coverage")
            e["V2_TMP_DIR"] = str(audit_tmp / "run")
            e["V2_BIN_DIR"] = str(audit_tmp / "bin")
            r = subprocess.run(["python3", str(ROOT / "tools/game-run/verify_save.py")],
                               cwd=ROOT, env=e, capture_output=True, text=True)
            out = (r.stdout + r.stderr).strip().splitlines()
            first = out[0] if out else "<no output>"
            if r.returncode == 0 or not first.startswith("V2 "):
                print(f"AUDIT PERTURB FAIL tag={tag} rc={r.returncode} out={first}")
                return 1
            print(f"AUDIT PERTURB {tag} -> verify_save FAILS: {first}")
    finally:
        shutil.rmtree(audit_tmp, ignore_errors=True)
    print(f"V2 AUDIT OK saves={len(SAVES)} changed_chunks={len(changed_union)} perturb_failures={len(changed_union)}/{len(changed_union)}")
    return 0

if __name__ == "__main__":
    sys.exit(main())
