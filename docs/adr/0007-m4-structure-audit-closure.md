# ADR 0007: M4 structure audit closure

- Status: accepted
- Date: 2026-12-27
- Milestone: M4

## Context
TARGET M4 requires all 11 saves identical at 30 days and 1 year, recorded
sessions replaying identically, and no invented structures (`docs/AUDIT.md`
clean). The M1 audit table still listed a stale `cargo_payment_*` row and
unimplemented station/linkgraph features as "remaining stand-ins".

## Decision
- `CargoPayment` is already a real arena referenced by `Vehicle.cargo_payment`
  (`engine/vehicle.blood`, `CommandState.cargo_payments`); remove the stale row.
- Vehicle derived-class fields (train/road/ship/aircraft) are real OpenTTD
  fields with the same names and widths, flattened onto `Vehicle` only because
  Blood has no C++ class inheritance. They are not simplified scalar stand-ins
  and are verified by the 30-day/1-year V2 runs and vehicle goldens.
- Station `FlowStat`/linkgraph data and full CargoList action caches are
  unported features (absent rather than stand-in replacements). They remain
  listed in `docs/PORT_GAPS.md` and are owned by C11 (stations/cargo/linkgraph)
  and M6 (linkgraph/AI).

## Evidence (real command output)
```
$ python3 tools/record-replay/verify.py
RECORD REPLAY OK session=session_flat commands=7 map=ok state=ok
RECORD REPLAY OK session=session_rail commands=6 map=ok state=ok
```
`sh tools/check-all` includes all 11 saves at 30 days and 365 days plus both
recorded sessions.

## Consequences
- No invented stand-ins remain for implemented systems; `docs/AUDIT.md` is
  clean for M4. Unported features stay tracked as gaps with owning checkpoints.
