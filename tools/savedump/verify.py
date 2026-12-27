#!/usr/bin/env python3
"""Compare Blood savedump output with oracle OTTD-STATE lines for all corpus saves."""
import os, re, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
SAVES = ["temperate", "arctic", "tropic", "toyland", "steep", "town_industry",
         "flat", "rail", "road", "ship", "aircraft"]
KEYS = ["tick", "date", "date_fract", "year", "month", "calendar_date",
        "calendar_date_fract", "calendar_year", "calendar_month", "rng", "companies",
        "stations", "cargo_packets", "vehicles", "towns", "industries", "map_checksum"]
CO_RE = re.compile(r"^company .* money (-?\d+) inaugurated (-?\d+) ai (\d+)$")


def _gamma(raw, pos):
    b0 = raw[pos]; pos += 1; i = b0 & 0x7f
    if not (b0 & 0x80): return i, pos
    if i & 0x40:
        i &= 0x3f
        if i & 0x20:
            i &= 0x1f
            if i & 0x10:
                i &= 0xf
                if i & 0x8: raise ValueError("bad gamma")
                i = raw[pos]; pos += 1
            i = (i << 8) | raw[pos]; pos += 1
        i = (i << 8) | raw[pos]; pos += 1
    i = (i << 8) | raw[pos]; pos += 1
    return i, pos

def _field_size(low):
    if low in (1, 2): return 1
    if low in (3, 4, 9): return 2
    if low in (5, 6): return 4
    if low in (7, 8): return 8
    return 0

def _parse_header(raw, start):
    hlen, p = _gamma(raw, start); hend = p + hlen - 1
    groups = []; pending = [(-1, "root")]
    while pending:
        par, name = pending.pop(); fields = []
        while True:
            if p >= hend: raise ValueError("header end")
            st = raw[p]; p += 1
            if st == 0: break
            kl, p2 = _gamma(raw, p); key = raw[p2:p2 + kl].decode("latin1"); p = p2 + kl
            fields.append((st, key))
        gi = len(groups); groups.append((par, name, fields))
        for st, key in reversed(fields):
            if (st & 0xf) == 11: pending.append((gi, key))
    return hend, groups

def _find_group(groups, par, name):
    for i, (p, n, f) in enumerate(groups):
        if p == par and n == name: return i
    return None

def _walk_group(raw, groups, gi, pos, end):
    p = pos; scalar = 0
    for st, key in groups[gi][2]:
        low = st & 0xf; has_len = (st & 0x10) != 0
        if low == 10:
            sl, p = _gamma(raw, p); p += sl
            if p > end: raise ValueError("str end")
            scalar += 1
        elif low == 11:
            cnt, p = _gamma(raw, p); ci = _find_group(groups, gi, key)
            if ci is None: raise ValueError("missing group")
            for _ in range(cnt):
                p, sc = _walk_group(raw, groups, ci, p, end); scalar += sc
        elif has_len:
            cl, p = _gamma(raw, p); sz = _field_size(low)
            if sz == 0: raise ValueError("size")
            p += cl * sz
            if p > end: raise ValueError("array end")
            scalar += cl + 1
        else:
            sz = _field_size(low)
            if sz == 0: raise ValueError("size")
            p += sz
            if p > end: raise ValueError("field end")
            scalar += 1
    return p, scalar

def _fnv(raw, start, finish):
    h = 1469598103934665603
    for b in raw[start:finish]:
        h ^= b
        h = (h * 1099511628211) & 0xffffffffffffffff
    return f"{h:016x}"

def expected_chunks(path):
    import lzma
    b = Path(path).read_bytes(); raw = lzma.decompress(b[8:])
    out = []; pos = 0
    while pos + 4 <= len(raw):
        if raw[pos:pos+4] == b"\0\0\0\0": break
        tag = raw[pos:pos+4].decode("latin1"); pos += 4
        m = raw[pos]; pos += 1; typ = m & 0xf
        if typ == 0:
            b1 = raw[pos]; high = m >> 4
            ln = (b1 << 16) | (high << 24) | (raw[pos+1] << 8) | raw[pos+2]
            pos += 3
            out.append(f"chunk {tag} type 0 bytes {ln} groups 0 records {1 if ln else 0} fields 0 hash {_fnv(raw, pos, pos + ln)}")
            pos += ln
        elif typ in (3, 4):
            start = pos; hend, groups = _parse_header(raw, pos); p = hend; recs = fields = 0
            while True:
                ol, p = _gamma(raw, p)
                if ol == 0: break
                os = p; oe = os + ol - 1; body = os
                if typ == 4:
                    _, body = _gamma(raw, body)
                st, sc = _walk_group(raw, groups, 0, body, oe)
                if st > oe: raise ValueError("body overrun")
                fields += sc + (oe - st); recs += 1; p = oe
            finish = p
            out.append(f"chunk {tag} type {typ} bytes {finish-start} groups {len(groups)} records {recs} fields {fields} hash {_fnv(raw, start, finish)}")
            pos = finish
        else:
            start = pos; recs = 0
            while True:
                ln, pos = _gamma(raw, pos)
                if ln == 0: break
                pos += ln - 1; recs += 1
            finish = pos
            out.append(f"chunk {tag} type {typ} bytes {finish-start} groups 0 records {recs} fields 0 hash {_fnv(raw, start, finish)}")
        if tag == "SRND": break
    return out

def parse_state(text):
    out = {}
    comps = []
    stations = []
    vehicles = []
    industries = []
    for line in text.splitlines():
        if not line or line.startswith("OTTD-STATE"): continue
        m = CO_RE.match(line)
        if m:
            comps.append(m.group(1) + " " + m.group(2) + " " + m.group(3))
            continue
        if line.startswith("station "):
            stations.append(line)
            continue
        if line.startswith("vehicle "):
            vehicles.append(line)
            continue
        if line.startswith("industry "):
            industries.append(line)
            continue
        parts = line.split()
        if parts and parts[0] in KEYS:
            out[parts[0]] = " ".join(parts[1:])
    out["company_fields"] = ";".join(comps)
    out["station_fields"] = ";".join(stations)
    out["vehicle_fields"] = ";".join(vehicles)
    out["industry_fields"] = ";".join(industries)
    return out

def main():
    env = os.environ.copy()
    env["PATH"] = str(ROOT / "vendor/blood") + ":" + env.get("PATH", "")
    b = subprocess.run(["blood", "build", "savedump.main", "-o", "/tmp/savedump"], cwd=ROOT, env=env, capture_output=True, text=True)
    if b.returncode != 0:
        print(b.stdout + b.stderr, file=sys.stderr); return 1
    chunk_ok = 0
    chunk_total = 0
    for name in SAVES + ["orders"]:
        r = subprocess.run(["/tmp/savedump", str(ROOT / "oracle/saves" / f"{name}.sav")], capture_output=True, text=True)
        if r.returncode != 0:
            print(f"SAVEDUMP CHUNK FAIL {name}: rc={r.returncode}"); continue
        got_chunks = [l for l in r.stdout.splitlines() if l.startswith("chunk ")]
        want_chunks = expected_chunks(ROOT / "oracle/saves" / f"{name}.sav")
        chunk_total += len(want_chunks)
        if got_chunks == want_chunks:
            chunk_ok += len(want_chunks)
        else:
            for i in range(max(len(got_chunks), len(want_chunks))):
                g = got_chunks[i] if i < len(got_chunks) else "<missing>"
                w = want_chunks[i] if i < len(want_chunks) else "<missing>"
                if g != w:
                    print(f"SAVEDUMP CHUNK FAIL {name} line {i}: got {g} want {w}"); break
    print(f"SAVEDUMP CHUNKS OK {chunk_ok}/{chunk_total} (all 62 chunks x {len(SAVES) + 1} saves)")
    if chunk_ok != chunk_total: return 1
    ok = 0
    for name in SAVES:
        r = subprocess.run(["/tmp/savedump", str(ROOT / "oracle/saves" / f"{name}.sav")], capture_output=True, text=True)
        if r.returncode != 0:
            print(f"SAVEDUMP FAIL {name}: rc={r.returncode} {r.stderr}"); continue
        got = parse_state(r.stdout)
        want = parse_state((ROOT / "oracle/saves" / f"{name}.state").read_text())
        check_keys = KEYS + ["company_fields", "station_fields", "vehicle_fields", "industry_fields"]
        bad = [k for k in check_keys if got.get(k) != want.get(k)]
        if bad:
            print(f"SAVEDUMP FAIL {name}: " + ", ".join(f"{k} got={got.get(k)} want={want.get(k)}" for k in bad))
        else:
            ok += 1
            print(f"SAVEDUMP OK {name} fields={len(check_keys)}")
    print(f"savedump verified: {ok}/{len(SAVES)}")
    # DEPT chunk check (corpus transport saves have one depot each).
    depot_expect = {"rail": (2599, 712223), "road": (2599, 712223), "ship": (129, 712223)}
    depot_ok = 0
    for name in SAVES:
        r = subprocess.run(["/tmp/savedump", str(ROOT / "oracle/saves" / f"{name}.sav")], capture_output=True, text=True)
        depots = [l for l in r.stdout.splitlines() if l.startswith("depot ")]
        if name in depot_expect:
            xy, date = depot_expect[name]
            want = [f"depot 0 xy {xy} date {date}"]
            if depots == want: depot_ok += 1
            else: print(f"SAVEDUMP DEPOT FAIL {name}: got {depots} want {want}")
        else:
            if depots == []: depot_ok += 1
            else: print(f"SAVEDUMP DEPOT FAIL {name}: unexpected {depots}")
    print(f"SAVEDUMP DEPOTS OK {depot_ok}/{len(SAVES)}")
    # Non-empty ORDL order list check against the oracle dump-order-state golden.
    r = subprocess.run(["/tmp/savedump", str(ROOT / "oracle/saves/orders.sav")], capture_output=True, text=True)
    if r.returncode != 0:
        print(f"SAVEDUMP ORDERS FAIL rc={r.returncode} {r.stderr}"); return 1
    vorders = {}
    for line in r.stdout.splitlines():
        if line.startswith("vorders "):
            parts = line.split()
            vorders[int(parts[1])] = int(parts[2])
    got_orders = []
    cur_list = None
    for line in r.stdout.splitlines():
        if line.startswith("orderlist "):
            cur_list = int(line.split()[1])
        elif line.startswith("order "):
            parts = line.split()
            idx, oi = int(parts[1]), int(parts[2])
            vid = next((v for v, ref in vorders.items() if ref == idx + 1), idx)
            vals = {}
            for k in range(3, len(parts), 2):
                vals[parts[k]] = int(parts[k + 1])
            typ, flags, dest, refit = vals["type"], vals["flags"], vals["dest"], vals["refit"]
            got_orders.append(f"order {vid} {oi} type {typ & 0x0f} nonstop {(typ >> 6) & 3} stoploc {(typ >> 4) & 3} load {(flags >> 4) & 7} unload {flags & 7} dest {dest} refit {refit}")
    want_orders = [l for l in (ROOT / "oracle/golden/m2_orders.orders").read_text().splitlines() if l.startswith("order ")]
    if got_orders != want_orders:
        print("SAVEDUMP ORDERS FAIL")
        for i in range(max(len(got_orders), len(want_orders))):
            g = got_orders[i] if i < len(got_orders) else "<missing>"
            w = want_orders[i] if i < len(want_orders) else "<missing>"
            if g != w: print(f"  line {i}: got {g} want {w}")
        return 1
    print(f"SAVEDUMP ORDERS OK count={len(got_orders)}")
    return 0 if ok == len(SAVES) else 1

if __name__ == "__main__":
    sys.exit(main())
