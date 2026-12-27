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
    # Non-empty ORDL order list check against the oracle dump-order-state golden.
    r = subprocess.run(["/tmp/savedump", str(ROOT / "oracle/saves/orders.sav")], capture_output=True, text=True)
    if r.returncode != 0:
        print(f"SAVEDUMP ORDERS FAIL rc={r.returncode} {r.stderr}"); return 1
    got_orders = []
    cur_list = None
    for line in r.stdout.splitlines():
        if line.startswith("orderlist "):
            cur_list = int(line.split()[1])
        elif line.startswith("order "):
            parts = line.split()
            idx, oi = int(parts[1]), int(parts[2])
            vals = {}
            for k in range(3, len(parts), 2):
                vals[parts[k]] = int(parts[k + 1])
            typ, flags, dest, refit = vals["type"], vals["flags"], vals["dest"], vals["refit"]
            got_orders.append(f"{oi} type {typ & 0x0f} nonstop {(typ >> 6) & 3} stoploc {(typ >> 4) & 3} load {(flags >> 4) & 7} unload {flags & 7} dest {dest} refit {refit}")
    want_orders = []
    for l in (ROOT / "oracle/golden/m2_orders.orders").read_text().splitlines():
        if l.startswith("order "):
            parts = l.split()
            want_orders.append(" ".join([parts[2]] + parts[3:]))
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
