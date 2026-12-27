#!/usr/bin/env python3
"""Extract OpenTTD 16.0 road vehicle drive data into a Blood source table."""
import re
from pathlib import Path
root = Path(__file__).resolve().parent.parent
src = (root / 'vendor/openttd/src/table/roadveh_movement.h').read_text()
arrays = {}
for name, body in re.findall(r'static const RoadDriveEntry (_roadveh_drive_data_\d+|_rv_station_[a-z0-9_]+)\[\] = \{(.*?)\};', src, re.S):
    entries = []
    for x, y in re.findall(r'\{\s*([^,{}]+?)\s*,\s*([^,{}]+?)\s*\}', body):
        def ev(v):
            v = v.strip()
            flags = 0
            if 'RDE_NEXT_TILE' in v: flags |= 0x80
            if 'RDE_TURNED' in v: flags |= 0x40
            m = re.search(r'DiagDirection::(NW|NE|SE|SW)', v)
            if m:
                d = {'NE': 0, 'SE': 1, 'SW': 2, 'NW': 3}[m.group(1)]
                return flags | d
            if flags:
                return flags
            return int(v, 0)
        entries.extend([ev(x), ev(y)])
    arrays[name] = entries
ptr = {}
for name, body in re.findall(r'static const RoadDriveEntry \* const (_road_\w+_drive_data)\[\] = \{(.*?)\};', src, re.S):
    ptr[name] = re.findall(r'_roadveh_drive_data_\d+|_rv_station_[a-z0-9_]+|nullptr', body)
out = ['// Generated from src/table/roadveh_movement.h by tools/extract-roadveh-movement.py.',
       '// port of: src/table/roadveh_movement.h::_road_drive_data',
       'namespace engine', '']
out.append('pub fn road_drive_entry(tram: bool, idx: u8, frame: u8) -> (u8, u8) {')
out.append('    let key = if tram { "tram" } else { "road" }')
out.append('    let _ = key')
out.append('    let mut_x = 0u8')
out.append('    let mut_y = 0u8')
for kind, pname in [('road', '_road_road_drive_data'), ('tram', '_road_tram_drive_data')]:
    out.append(f'    if tram == {"true" if kind == "tram" else "false"} {{')
    for i, arrname in enumerate(ptr[pname]):
        if arrname == 'nullptr':
            continue
        data = arrays[arrname]
        out.append(f'        if idx == {i}u8 {{')
        vals = ', '.join(f'{v}u8' for v in data)
        out.append(f'            let data: Vec<u8> = [{vals}]')
        out.append('            let off = frame.to_u64() * 2u64')
        out.append('            if off + 1u64 < data.len() { mut_x = data[off]; mut_y = data[off + 1u64] }')
        out.append('        }')
    out.append('    }')
out.append('    return (mut_x, mut_y)')
out.append('}')
(root / 'engine/road_veh_data.blood').write_text('\n'.join(out) + '\n')
print('wrote engine/road_veh_data.blood entries', sum(len(v)//2 for v in arrays.values()))
