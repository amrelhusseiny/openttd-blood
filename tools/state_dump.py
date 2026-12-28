#!/usr/bin/env python3
"""Canonical OTTD-STATE parsing and hash validation shared by V2 tools.

Both oracle dump-state and Blood game-run emit a trailing `hash <fnv64>` line.
The oracle hash covers its raw body, which also contains the driver-only
`frame`/`irng` lines and the oracle's NUL-byte company index; Blood emits its
own raw body hash in the same format. Raw hashes therefore cannot match across
engines, but each side's hash line is validated against its own bytes, and the
simulation-state canonical hash (excluding only the documented non-simulation
`frame`/`irng` lines, normalizing the company index formatting) is compared as
the `hash` state field.
"""
FNV_OFFSET = 1469598103934665603
FNV_PRIME = 1099511628211


def _as_bytes(text):
    if isinstance(text, (bytes, bytearray, memoryview)):
        return bytes(text)
    return text.encode("utf-8")


def fnv1a64(data):
    h = FNV_OFFSET
    for b in data:
        h ^= b
        h = (h * FNV_PRIME) & 0xFFFFFFFFFFFFFFFF
    return h


def validate_hash(text, source="state"):
    data = _as_bytes(text)
    lines = data.splitlines(keepends=True)
    idx = None
    for i in range(len(lines) - 1, -1, -1):
        if lines[i].startswith(b"hash "):
            idx = i
            break
    if idx is None:
        raise ValueError(f"{source}: missing hash line")
    if any(line.strip() for line in lines[idx + 1:]):
        raise ValueError(f"{source}: unexpected lines after hash line")
    stored = lines[idx][5:].strip().decode("ascii").lower()
    body = b"".join(lines[:idx])
    want = f"{fnv1a64(body):016x}"
    if stored != want:
        raise ValueError(f"{source}: hash line mismatch got={stored} want={want}")
    return stored


def canonical_lines(text):
    out = []
    for raw in _as_bytes(text).split(b"\n"):
        if raw.endswith(b"\r"):
            raw = raw[:-1]
        if not raw:
            continue
        if raw.startswith(b"hash "):
            continue
        if raw.startswith((b"frame ", b"irng ")):
            continue
        if raw.startswith(b"company "):
            p = raw.split(b" ")
            if len(p) >= 2 and len(p[1]) == 1 and p[1][0] < 32:
                p[1] = str(p[1][0]).encode("ascii")
            raw = b" ".join(p)
        out.append(raw)
    return out


def canonical_state_hash(text):
    body = b"\n".join(canonical_lines(text)) + b"\n"
    return f"{fnv1a64(body):016x}"


def parse_state(text, require_hash=True, source="state"):
    if require_hash:
        validate_hash(text, source)
    out = {}
    for raw in _as_bytes(text).split(b"\n"):
        if raw.endswith(b"\r"):
            raw = raw[:-1]
        if not raw:
            continue
        line = raw.decode("utf-8", errors="replace")
        if line.startswith(("OTTD-STATE", "frame ", "irng ")):
            continue
        if line.startswith("hash "):
            # Already validated against the raw bytes above; the cross-engine
            # comparable hash is the canonical simulation-state hash below.
            continue
        p = line.split()
        if not p:
            continue
        if p[0] in ("town", "industry", "vehicle"):
            out[p[0] + " " + p[1]] = line
        elif p[0] == "company":
            out["company"] = " ".join(x for x in p[2:] if x != "money") + " money " + (p[3] if len(p) > 3 else "")
        else:
            out[p[0]] = " ".join(p[1:])
    out["hash"] = canonical_state_hash(text)
    return out
